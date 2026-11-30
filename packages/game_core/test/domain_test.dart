import 'dart:convert';
import 'package:game_core/game_core.dart';
import 'package:test/test.dart';

void main() {
  final date = GameDate.calendar(2026, 7, 1);
  final id = PlayerId(value: 'p1');
  final home = ClubId(value: 'home'), away = ClubId(value: 'away');
  final league = CompetitionId(value: 'league');
  const money = Money(amount: 200);
  final contract = Contract(
    wage: money,
    end: date.advance(365),
    role: Role.rotation,
  );
  final attributes = PlayerAttributes(
    pace: 50,
    stamina: 50,
    strength: 50,
    passing: 90,
    shooting: 90,
    dribbling: 50,
    tackling: 50,
    positioning: 50,
    composure: 50,
    reflexes: 90,
    gkPositioning: 50,
    handling: 50,
  );
  final player = Player(
    id: id,
    name: 'Player A',
    birthDate: GameDate.calendar(2004, 2, 29),
    nationality: 'XX',
    position: Position.mc,
    secondaryPositions: [Position.dm],
    attributes: attributes,
    personality: Personality.calm,
    potential: 84,
    consistency: 70,
    injuryProneness: 25,
    fitness: 100,
    morale: 50,
    form: [7.5],
    injuryDays: 0,
    suspensionMatches: 0,
    contract: contract,
  );
  final facilities = Facilities(stadium: 1, training: 2, youth: 1, medical: 2);
  final club = Club(
    id: home,
    name: 'Home club',
    shortName: 'H',
    primaryColor: 1,
    secondaryColor: 2,
    reputation: 40,
    budget: money,
    facilities: facilities,
    fanSupport: 60,
    boardTrust: 50,
    tacticalFamiliarity: 50,
    squad: [player],
  );
  final manager = Manager(
    name: 'Coach',
    club: home,
    image: ManagerImage.confident,
  );
  final competition = Competition(
    id: league,
    name: 'Division',
    kind: CompetitionKind.league,
    members: [home, away],
  );
  final result = MatchSummary(homeGoals: 1, awayGoals: 0);
  final fixture = Fixture(
    competition: league,
    date: date,
    home: home,
    away: away,
    result: result,
  );
  const score = 1;
  final row = LeagueTableRow(
    club: home,
    wins: score,
    draws: 0,
    losses: 0,
    goalsFor: 1,
    goalsAgainst: 0,
  );
  final season = Season(startYear: 2026, fixtures: [fixture], standings: [row]);
  final world = World(
    seed: 12,
    date: date,
    clubs: [
      club,
      club.copyWith(id: away, name: 'Away club', shortName: 'A', squad: []),
    ],
    manager: manager,
    competitions: [competition],
    season: season,
  );
  final tactic = Tactic(
    formation: Formation.f433,
    mentality: Mentality.balanced,
    press: Press.medium,
    tempo: Tempo.normal,
    width: Width.normal,
    passing: Passing.mixed,
    backLine: BackLine.normal,
    captain: id,
    penaltyTaker: id,
    freeKickTaker: id,
    cornerTaker: id,
  );
  final lineup = Lineup(
    starters: List.generate(11, (i) => PlayerId(value: 's$i')),
    bench: List.generate(9, (i) => PlayerId(value: 'b$i')),
  );
  final program = IndividualProgram(
    player: id,
    group: AttributeGroup.technical,
  );
  final training = TrainingPlan(
    focus: Focus.attack,
    intensity: Intensity.normal,
    individuals: [program],
  );

  void roundTrip<T extends DomainValue>(T value, T Function(Json) decode) {
    test('$T JSON round trip', () {
      final copy = decode(jsonDecode(jsonEncode(value.toJson())) as Json);
      expect(copy, value);
      expect(copy.hashCode, value.hashCode);
    });
  }

  roundTrip(id, PlayerId.fromJson);
  roundTrip(home, ClubId.fromJson);
  roundTrip(league, CompetitionId.fromJson);
  roundTrip(date, GameDate.fromJson);
  roundTrip(money, Money.fromJson);
  roundTrip(attributes, PlayerAttributes.fromJson);
  roundTrip(player, Player.fromJson);
  roundTrip(contract, Contract.fromJson);
  roundTrip(tactic, Tactic.fromJson);
  roundTrip(lineup, Lineup.fromJson);
  roundTrip(program, IndividualProgram.fromJson);
  roundTrip(training, TrainingPlan.fromJson);
  roundTrip(facilities, Facilities.fromJson);
  roundTrip(club, Club.fromJson);
  roundTrip(manager, Manager.fromJson);
  roundTrip(competition, Competition.fromJson);
  roundTrip(result, MatchSummary.fromJson);
  roundTrip(fixture, Fixture.fromJson);
  roundTrip(row, LeagueTableRow.fromJson);
  roundTrip(season, Season.fromJson);
  roundTrip(
    SeasonRecord(
      startYear: 2026,
      club: home,
      competition: league,
      rank: 2,
      points: 61,
      target: 4,
      promoted: true,
    ),
    SeasonRecord.fromJson,
  );
  roundTrip(world, World.fromJson);
  roundTrip(
    SaveGame(saveVersion: 1, label: 'slot', world: world),
    SaveGame.fromJson,
  );

  test('compressed career preserves both clubs, metadata and fixture', () {
    final managedWorld = world.copyWith(
      clubs: [
        club.copyWith(
          tactic: () => tactic,
          lineup: () => lineup,
          trainingPlan: () => training,
        ),
        world.clubs.last,
      ],
    );
    final bytes = SaveCodec.encode(managedWorld, label: 'slot');
    expect(bytes.take(2), [0x1f, 0x8b]);
    final save = SaveCodec.decode(bytes);
    expect(save.label, 'slot');
    expect(save.world, managedWorld);
    expect(save.world.clubs.length, 2);
  });
  test('calendar crosses season boundary and handles leap days', () {
    expect(date.advance(-1).seasonYear, 2025);
    expect(date.seasonWeek, 1);
    expect(date.advance(7).seasonWeek, 2);
    expect(GameDate.calendar(2024, 2, 28).advance(1).calendarDate.day, 29);
    expect(() => GameDate.calendar(2023, 2, 29), throwsArgumentError);
  });
  test('lineup rejects duplicates and stores immutable copies', () {
    expect(
      () => lineup.copyWith(bench: lineup.starters.take(9).toList()),
      throwsArgumentError,
    );
    expect(() => lineup.bench.clear(), throwsUnsupportedError);
    expect(
      () => training.copyWith(individuals: [program, program]),
      throwsArgumentError,
    );
  });
  test('position weights determine overall rating', () {
    for (final item in {
      Position.gk: 66,
      Position.mc: 66,
      Position.st: 66,
      Position.dc: 50,
      Position.dl: 54,
    }.entries) {
      expect(attributes.overall(item.key), item.value, reason: item.key.name);
    }
  });
  test('effective attribute follows position and condition tables', () {
    for (final entry in {
      Position.mc: 1.0,
      Position.dm: .95,
      Position.mr: .88,
      Position.gk: .75,
    }.entries) {
      expect(
        effectiveAttribute(player, Attribute.pace, entry.key, familiarity: 100),
        closeTo(50 * entry.value, 1e-8),
      );
    }
    final tired = player.copyWith(fitness: 0, morale: 0);
    for (final entry in {
      Attribute.pace: 50 * .70,
      Attribute.passing: 90 * .90,
    }.entries) {
      expect(
        effectiveAttribute(
          tired,
          entry.key,
          Position.mc,
          familiarity: 0,
          homeSupport: 100,
          talkEffect: .5,
        ),
        closeTo(entry.value * .95 * .92 * 1.03 * 1.03, 1e-8),
      );
    }
  });
}
