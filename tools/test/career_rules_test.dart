import 'dart:io';
import 'package:game_core/game_core.dart';
import 'package:test/test.dart';

World newCareer() {
  final pack = DataPack.load({
    for (final key in DataPack.files)
      key: File('../app/assets/data/default_tr/$key.json').readAsStringSync(),
  }).pack!;
  final world = WorldGenerator(17, pack).generate();
  return startCareer(world, 'Test', world.clubs.first.id);
}

bool fit(Player p) => p.injuryDays == 0 && p.suspensionMatches == 0;

void main() {
  test('league awards include tied leaders only in the selected division', () {
    var w = newCareer();
    final league = w.division;
    expect(w.leagueLeaders(league, (p) => p.seasonGoals), isNull);
    final rivals = w.clubs
        .where((c) => league.members.contains(c.id))
        .take(2)
        .toList();
    final outside = w.clubs.firstWhere((c) => !league.members.contains(c.id));
    for (final c in [...rivals, outside]) {
      w = w.updateClub(
        c.copyWith(
          squad: [
            c.squad.first.copyWith(seasonGoals: c == outside ? 9 : 4),
            ...c.squad.skip(1),
          ],
        ),
      );
    }
    final winners = w.leagueLeaders(league, (p) => p.seasonGoals)!;
    expect(winners.total, 4);
    expect(
      winners.names,
      unorderedEquals([
        for (final c in rivals) '${c.squad.first.name} (${c.shortName})',
      ]),
    );
  });

  test(
    'sponsor deadline survives reload and only unresolved offers expire',
    () {
      var w = newCareer();
      final deadline = w.sponsorDeadline;
      while (w.date.daysSinceEpoch < deadline.daysSinceEpoch) {
        w = SaveCodec.decode(
          SaveCodec.encode(w.advanceDay(assistant: true)),
        ).world;
        expect(w.sponsorDeadline, deadline);
        expect(w.office['sponsor'], isNull);
      }
      final manual = w.selectSponsor(2).advanceDay(assistant: true);
      final auto = w.advanceDay(assistant: true);
      expect(manual.office['sponsor'], 2);
      expect(manual.office['sponsorByAssistant'], false);
      expect(auto.office['sponsor'], 0);
      expect(
        auto.managed.budget.amount - manual.managed.budget.amount,
        280000 - 160000,
      );
      final restored = SaveCodec.decode(SaveCodec.encode(auto)).world;
      expect(restored.office['sponsorByAssistant'], true);
      expect(() => restored.selectSponsor(1), throwsStateError);
      expect(restored.advanceDay(assistant: true).office['sponsor'], 0);
    },
  );

  test(
    'inbox lists only completed club fixtures and persists each read flag',
    () {
      var w = newCareer();
      expect(w.matchReports, isEmpty);
      while (w.matchReports.length < 2) {
        w = w.advanceDay(assistant: true);
      }
      final latest = w.matchReports.first;
      expect(
        latest.date.daysSinceEpoch,
        greaterThan(w.matchReports.last.date.daysSinceEpoch),
      );
      final other = w.season.fixtures.firstWhere(
        (f) =>
            f.result != null &&
            f.home != w.manager.club &&
            f.away != w.manager.club,
      );
      expect(w.markReportRead(other), same(w));
      final saved = SaveCodec.decode(
        SaveCodec.encode(w.markReportRead(latest)),
      ).world;
      expect(saved.matchReports.map((f) => f.reportRead), [true, false]);
      expect(saved.markReportRead(latest), same(saved));
      expect(
        Fixture.fromJson(latest.toJson()..remove('reportRead')).reportRead,
        isFalse,
      );
    },
  );

  test('match report turns cards and fatigue into squad state', () {
    final club = newCareer().managed;
    final ids = club.lineup!.starters, banned = club.lineup!.bench.last;
    final squad = [
      for (final p in club.squad)
        p.id == ids[4]
            ? p.copyWith(yellowCards: BalanceConfig.yellowCardLimit - 1)
            : p.id == banned
            ? p.copyWith(suspensionMatches: 2)
            : p,
    ];
    final report = MatchReport(MatchSummary(homeGoals: 1, awayGoals: 0), {
      ids[1]: const PlayerMatch(fitness: 70, yellows: 1, goals: 1, assists: 2),
      ids[2]: const PlayerMatch(fitness: 80, sentOff: true),
      ids[3]: const PlayerMatch(fitness: 80, yellows: 2, sentOff: true),
      ids[4]: const PlayerMatch(fitness: 80, yellows: 1),
    });
    final after = applyMatch(
      club.copyWith(squad: squad),
      report,
      Rng(1),
      moraleDelta: 2,
    );
    Player of(PlayerId id) => after.squad.firstWhere((p) => p.id == id);
    final scorer = Player.fromJson(of(ids[1]).toJson());
    expect(scorer.seasonGoals, of(ids[1]).seasonGoals);
    expect(scorer.seasonGoals, 1);
    expect(scorer.seasonAssists, 2);
    expect(of(ids[1]).fitness, 70);
    expect(of(ids[1]).yellowCards, 1);
    expect(of(ids[1]).suspensionMatches, 0);
    expect(
      of(ids[1]).morale,
      club.squad.firstWhere((p) => p.id == ids[1]).morale + 2,
    );
    expect(of(ids[2]).suspensionMatches, BalanceConfig.straightRedBan);
    expect(of(ids[3]).suspensionMatches, BalanceConfig.secondYellowBan);
    expect(of(ids[3]).yellowCards, 0);
    expect(of(ids[4]).suspensionMatches, 1);
    expect(of(ids[4]).yellowCards, 0);
    expect(of(banned).suspensionMatches, 1);
    expect(of(ids[0]).fitness, 100);
  });

  test('engine report covers everyone who played', () {
    final w = newCareer();
    final home = w.clubs[0], away = w.clubs[1];
    final report = FullEngineSimulator().report(home, away, 7);
    expect(
      report.players.keys,
      containsAll([...home.lineup!.starters, ...away.lineup!.starters]),
    );
    expect(
      report.players.values.every((p) => p.fitness >= 0 && p.fitness <= 100),
      isTrue,
    );
    expect(report.players.values.any((p) => p.fitness < 100), isTrue);
    expect(
      report.players.values.fold<int>(0, (n, p) => n + p.goals),
      lessThanOrEqualTo(report.summary.homeGoals + report.summary.awayGoals),
    );
  });

  test(
    'a depleted club is topped up from the academy and can field a side',
    () {
      final w = newCareer();
      final club = w.managed;
      var hurt = 0;
      final depleted = club.copyWith(
        squad: [
          for (final p in club.squad)
            p.position == Position.gk || hurt++ < 6
                ? p.copyWith(injuryDays: 30)
                : p,
        ],
      );
      expect(() => bestLineup(depleted), throwsStateError);
      final ready = ensureDepth(depleted, w.date, Rng(3));
      expect(ready.squad.where(fit).length, greaterThanOrEqualTo(20));
      expect(
        ready.squad.where(fit).any((p) => p.position == Position.gk),
        isTrue,
      );
      expect(ready.squad.map((p) => p.id).toSet().length, ready.squad.length);
      expect(ready.squad.map((p) => p.name).toSet().length, ready.squad.length);
      expect(
        validLineup(ready.copyWith(lineup: () => bestLineup(ready))),
        isTrue,
      );
      expect(ensureDepth(ready, w.date, Rng(3)), same(ready));
    },
  );

  test('a whole season plays out and rolls into the next', () {
    var w = newCareer();
    for (var day = 0; !w.seasonFinished && day < 400; day++) {
      w = w.advanceDay(assistant: true);
    }
    expect(w.seasonFinished, isTrue);
    for (final c in w.clubs) {
      expect(
        c.squad.where(fit).length,
        greaterThanOrEqualTo(20),
        reason: c.id.value,
      );
    }
    final top = w.leagues.firstWhere((l) => l.tier == 1),
        second = w.leagues.firstWhere((l) => l.tier == 2);
    final down = w.outcomeOf(top).relegated, up = w.outcomeOf(second).promoted;
    expect(down, hasLength(3));
    expect(up, hasLength(3));
    final rank = w.outcomeOf(w.division).rankOf(w.manager.club);

    final next = w.startNextSeason();
    expect(next.season.startYear, w.season.startYear + 1);
    expect(next.season.fixtures, hasLength(612));
    expect(next.season.fixtures.every((f) => f.result == null), isTrue);
    expect(next.season.standings.every((r) => r.played == 0), isTrue);
    expect(next.history.single.rank, rank);
    expect(
      next.history.single.scorers,
      w.leagueLeaders(w.division, (p) => p.seasonGoals),
    );
    expect(next.history.single.assisters!.total, greaterThan(0));
    final legacy = next.history.single.toJson()
      ..remove('scorers')
      ..remove('assisters');
    expect(SeasonRecord.fromJson(legacy).scorers, isNull);
    Competition league(CompetitionId id) =>
        next.competitions.firstWhere((c) => c.id == id);
    expect(league(top.id).members, hasLength(18));
    expect(league(second.id).members, hasLength(18));
    expect(league(second.id).members, containsAll(down));
    expect(league(top.id).members, containsAll(up));
    for (final c in next.clubs) {
      expect(validLineup(c), isTrue, reason: c.id.value);
      expect(c.squad.length, lessThanOrEqualTo(BalanceConfig.maxSquadSize));
      expect(
        c.squad.every(
          (p) =>
              p.suspensionMatches == 0 &&
              p.yellowCards == 0 &&
              p.seasonGoals == 0 &&
              p.seasonAssists == 0 &&
              p.contract.end.daysSinceEpoch >= next.date.daysSinceEpoch,
        ),
        isTrue,
        reason: c.id.value,
      );
    }
    expect(SaveCodec.decode(SaveCodec.encode(next)).world, next);

    var played = next;
    while (played.date != played.nextMatch!.date) {
      played = played.advanceDay();
    }
    played = played.advanceDay(assistant: true);
    expect(played.table(played.division).every((r) => r.played == 1), isTrue);
    expect(played.startNextSeason, throwsStateError);
  });

  test('saves written before the season update still load', () {
    final json = newCareer().toJson()..remove('history');
    for (final c in (json['competitions'] as List<Object?>).cast<Json>()) {
      for (final key in ['country', 'tier', 'promote', 'relegate']) {
        c.remove(key);
      }
    }
    for (final c in (json['clubs'] as List<Object?>).cast<Json>()) {
      for (final p in (c['squad'] as List<Object?>).cast<Json>()) {
        p.remove('yellowCards');
      }
    }
    final old = World.fromJson(json);
    expect(old.history, isEmpty);
    expect(old.clubs.first.squad.first.yellowCards, 0);
    expect(old.outcomeOf(old.division).relegated, isEmpty);
  });
}
