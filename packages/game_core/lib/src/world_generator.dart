import 'data_pack.dart';
import 'domain.dart';
import 'ratings.dart';
import 'rng.dart';

class WorldGenerator {
  WorldGenerator(this.seed, this.pack);
  final int seed;
  final DataPack pack;
  static const positions = [
    Position.gk,
    Position.dl,
    Position.dc,
    Position.dc,
    Position.dr,
    Position.ml,
    Position.mc,
    Position.mc,
    Position.mr,
    Position.st,
    Position.st,
    Position.gk,
    Position.gk,
    Position.dl,
    Position.dc,
    Position.dc,
    Position.dr,
    Position.dm,
    Position.dm,
    Position.ml,
    Position.mr,
    Position.aml,
    Position.amr,
    Position.amc,
  ];
  World generate() {
    final date = GameDate.calendar(BalanceConfig.startingYear, 7, 1),
        root = Rng(seed);
    final clubs = <Club>[];
    for (final c in pack.clubs) {
      final id = c['id'] as String, rep = c['reputation'] as int;
      final rng = root.fork(id);
      final country =
          pack.competitions.firstWhere((l) => l['id'] == c['league'])['country']
              as String;
      final names = [...pack.names[country]!];
      final roster = [
        ...positions,
        if (BalanceConfig.generatedSquadSize(rep) > positions.length)
          Position.st,
      ];
      final squad = <Player>[];
      for (var i = 0; i < roster.length; i++) {
        final person = rng.fork('slot-$i'), pid = '$id-${i + 1}';
        final name = names.removeAt(rng.nextInt(names.length));
        final attributes = PlayerAttributes.fromJson({
          for (final a in Attribute.values)
            a.name: (rep + person.nextInt(23) - 11).clamp(1, 99),
        });
        final rating = attributes.overall(roster[i]);
        squad.add(
          Player(
            id: PlayerId(value: pid),
            name: pack.playerNames[pid] as String? ?? name,
            birthDate: GameDate.calendar(
              BalanceConfig.startingYear - 17 - person.nextInt(18),
              1 + person.nextInt(12),
              1 + person.nextInt(28),
            ),
            nationality: country,
            position: roster[i],
            secondaryPositions: [],
            attributes: attributes,
            personality: person.pick(Personality.values),
            potential: (rating + person.nextInt(20)).clamp(1, 99),
            consistency: 40 + person.nextInt(60),
            injuryProneness: person.nextInt(70),
            fitness: 100,
            morale: 65,
            form: [],
            injuryDays: 0,
            suspensionMatches: 0,
            marketValue: Money(amount: rating * rating * 100),
            contract: Contract(
              wage: Money(amount: rating * rating),
              end: GameDate.calendar(
                BalanceConfig.startingYear + 1 + person.nextInt(4),
                6,
                30,
              ),
              role: i < 11 ? Role.starter : Role.rotation,
            ),
          ),
        );
      }
      if (squad.map((p) => p.name).toSet().length != squad.length) {
        throw FormatException('Duplicate player name in $id');
      }
      final o = pack.clubNames[id] as Json?;
      int color(String key) =>
          0xff000000 | int.parse((c[key] as String).substring(1), radix: 16);
      clubs.add(
        Club(
          id: ClubId(value: id),
          name: (o ?? c)['name'] as String,
          shortName: (o ?? c)['shortName'] as String,
          primaryColor: color('primary'),
          secondaryColor: color('secondary'),
          reputation: rep,
          budget: Money(amount: c['budget'] as int),
          stadiumCapacity: c['capacity'] as int,
          facilities: Facilities(stadium: 1, training: 1, youth: 1, medical: 1),
          fanSupport: 50,
          boardTrust: 50,
          tacticalFamiliarity: 50,
          squad: squad,
          lineup: Lineup(
            starters: squad.take(11).map((p) => p.id).toList(),
            bench: squad.skip(11).take(9).map((p) => p.id).toList(),
          ),
        ),
      );
    }
    if (clubs.map((c) => c.name).toSet().length != clubs.length) {
      throw const FormatException('Duplicate club name after overrides');
    }
    final competitions = [
      for (final l in pack.competitions)
        Competition(
          id: CompetitionId(value: l['id'] as String),
          name: l['name'] as String,
          kind: CompetitionKind.values.byName(l['kind'] as String),
          country: l['country'] as String,
          tier: l['tier'] as int,
          promote: l['promote'] as int,
          relegate: l['relegate'] as int,
          members: [
            for (final c in pack.clubs)
              if (c['league'] == l['id'] ||
                  (l['kind'] == 'cup' &&
                      pack.competitions.any(
                        (league) =>
                            league['id'] == c['league'] &&
                            league['country'] == l['country'],
                      )))
                ClubId(value: c['id'] as String),
          ],
        ),
    ];
    return World(
      seed: seed,
      date: date,
      clubs: clubs,
      manager: Manager(
        name: '',
        club: clubs.first.id,
        image: ManagerImage.modest,
      ),
      competitions: competitions,
      season: Season(
        startYear: BalanceConfig.startingYear,
        fixtures: [],
        standings: [],
      ),
    );
  }
}
