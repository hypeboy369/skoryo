import 'dart:math' as math;
import 'package:match_engine/match_engine.dart';
import 'domain.dart';
import 'ratings.dart';
import 'formation.dart';
export 'formation.dart';
import 'team_sheet.dart';
import 'world_generator.dart';
part 'management.dart';
part 'match_report.dart';
part 'season.dart';

Lineup bestLineup(Club club, {Formation? formation}) {
  final available = club.squad
      .where((p) => p.injuryDays == 0 && p.suspensionMatches == 0)
      .toList();
  if (available.length < 20 ||
      !available.any((p) => p.position == Position.gk)) {
    throw StateError('Insufficient eligible players');
  }
  final starters = <PlayerId>[];
  for (final slot in formationSlots(
    formation ?? club.tactic?.formation ?? Formation.f442,
  )) {
    double score(Player p) =>
        (p.position == slot ? 200 : 0) +
        (p.position == Position.gk && slot != Position.gk ? -500 : 0) +
        p.attributes.overall(slot) *
            positionFit(p, slot) *
            (p.fitness < 70 ? 0.65 : 1);
    var best = available.first;
    for (final p in available.skip(1)) {
      if (score(p) > score(best)) best = p;
    }
    starters.add(best.id);
    available.remove(best);
  }
  available.sort((a, b) => b.fitness.compareTo(a.fitness));
  return Lineup(
    starters: starters,
    bench: available.take(9).map((p) => p.id).toList(),
  );
}

bool validLineup(Club club) {
  final line = club.lineup;
  if (line == null) return false;
  final byId = {for (final p in club.squad) p.id: p};
  return byId[line.starters.first]?.position == Position.gk &&
      line.starters.where((id) => byId[id]?.position == Position.gk).length ==
          1 &&
      [...line.starters, ...line.bench].every(
        (id) => byId[id]?.injuryDays == 0 && byId[id]?.suspensionMatches == 0,
      );
}

Tactic defaultTactic(Club club) {
  final ids = (club.lineup ?? bestLineup(club)).starters;
  return Tactic(
    formation: Formation.f442,
    mentality: Mentality.balanced,
    press: Press.medium,
    tempo: Tempo.normal,
    width: Width.normal,
    passing: Passing.mixed,
    backLine: BackLine.normal,
    captain: ids[6],
    penaltyTaker: ids.last,
    freeKickTaker: ids[8],
    cornerTaker: ids[5],
  );
}

List<Fixture> leagueSchedule(Competition league, int year) {
  final rotation = <ClubId?>[...league.members];
  if (rotation.length.isOdd) rotation.add(null);
  final start = GameDate.calendar(year, 8, 1), rounds = rotation.length - 1;
  final fixtures = <Fixture>[];
  for (var round = 0; round < rounds; round++) {
    for (var i = 0; i < rotation.length ~/ 2; i++) {
      final a = rotation[i], b = rotation[rotation.length - 1 - i];
      if (a == null || b == null) continue;
      for (var leg = 0; leg < 2; leg++) {
        final swap = (round + leg).isOdd, week = leg * rounds + round;
        fixtures.add(
          Fixture(
            competition: league.id,
            date: start.advance(week * 7 + (week >= rounds ? 49 : 0)),
            home: swap ? b : a,
            away: swap ? a : b,
          ),
        );
      }
    }
    rotation.insert(1, rotation.removeLast());
  }
  return fixtures;
}

abstract interface class MatchSimulator {
  MatchSummary play(Club home, Club away, int seed);
}

class FullEngineSimulator implements MatchSimulator {
  FootballMatch create(Club h, Club a, int seed) => FootballMatch(
    MatchSetup(
      teamSheetFor(h),
      teamSheetFor(a),
      seed,
      config: const EngineConfig(offsideEnabled: true),
    ),
  );

  /// Plays the whole match and returns the result with its aftermath.
  MatchReport report(Club home, Club away, int seed) {
    final m = create(home, away, seed);
    while (!m.engine.isFinished) {
      m.step();
    }
    return reportFromEngine(m.engine, m.engine.drainEvents());
  }

  @override
  MatchSummary play(Club home, Club away, int seed) =>
      report(home, away, seed).summary;
}

class QuickSimulator implements MatchSimulator {
  static double strength(Club club) {
    final players = club.squad.where(
      (p) => club.lineup?.starters.contains(p.id) ?? false,
    );
    if (players.isEmpty) return club.reputation.toDouble();
    return players.fold(
          0.0,
          (s, p) =>
              s +
              p.attributes.overall(p.position) *
                  (.83 + .17 * p.fitness / 100) *
                  (.95 + .1 * p.morale / 100),
        ) /
        players.length;
  }

  @override
  MatchSummary play(Club home, Club away, int seed) {
    final rng = Rng(seed),
        edge = ((strength(home) - strength(away)) * .035).clamp(-1.3, 1.3);
    int goals(double mean) {
      final boundary = math.exp(-mean);
      var p = 1.0, n = 0;
      do {
        n++;
        p *= rng.nextDouble();
      } while (p > boundary);
      return n - 1;
    }

    return MatchSummary(
      homeGoals: goals(1.4 * math.exp(edge)),
      awayGoals: goals(1.16 * math.exp(-edge)),
    );
  }
}

World startCareer(World world, String manager, ClubId club, {int? avatar}) {
  if (manager.trim().isEmpty || !world.clubs.any((c) => c.id == club)) {
    throw ArgumentError('Invalid career');
  }
  return world.copyWith(
    manager: world.manager.copyWith(
      name: manager.trim(),
      club: club,
      avatar: avatar,
    ),
    season: openSeason(world, world.season.startYear),
  );
}

/// A season with every league fixture scheduled and an empty table.
Season openSeason(World world, int year) => Season(
  startYear: year,
  fixtures: [
    for (final l in world.competitions)
      if (l.kind == CompetitionKind.league) ...leagueSchedule(l, year),
  ]..sort((a, b) => a.date.daysSinceEpoch.compareTo(b.date.daysSinceEpoch)),
  standings: [
    for (final c in world.clubs)
      LeagueTableRow(
        club: c.id,
        wins: 0,
        draws: 0,
        losses: 0,
        goalsFor: 0,
        goalsAgainst: 0,
      ),
  ],
);

List<LeagueTableRow> _ranked(Iterable<LeagueTableRow> rows) =>
    rows.toList()..sort((a, b) {
      final p = b.points.compareTo(a.points);
      if (p != 0) return p;
      final gd = (b.goalsFor - b.goalsAgainst).compareTo(
        a.goalsFor - a.goalsAgainst,
      );
      return gd != 0 ? gd : b.goalsFor.compareTo(a.goalsFor);
    });

extension CareerWorld on World {
  Club get managed => clubs.firstWhere((c) => c.id == manager.club);
  Competition get division => competitions.firstWhere(
    (l) => l.kind == CompetitionKind.league && l.members.contains(manager.club),
  );
  Fixture? get nextMatch => season.fixtures
      .where(
        (f) =>
            f.result == null &&
            (f.home == manager.club || f.away == manager.club),
      )
      .firstOrNull;

  /// Played matches of the managed club in this season, newest first.
  List<Fixture> get matchReports =>
      season.fixtures
          .where(
            (f) =>
                f.result != null &&
                (f.home == manager.club || f.away == manager.club),
          )
          .toList()
        ..sort(
          (a, b) => b.date.daysSinceEpoch.compareTo(a.date.daysSinceEpoch),
        );

  World markReportRead(Fixture report) {
    if (report.result == null ||
        (report.home != manager.club && report.away != manager.club)) {
      return this;
    }
    final index = season.fixtures.indexWhere(
      (f) =>
          f.competition == report.competition &&
          f.date == report.date &&
          f.home == report.home &&
          f.away == report.away,
    );
    if (index < 0) return this;
    final current = season.fixtures[index];
    if (current.result == null || current.reportRead) return this;
    final fixtures = season.fixtures.toList();
    fixtures[index] = current.copyWith(reportRead: true);
    return copyWith(season: season.copyWith(fixtures: fixtures));
  }

  int seedFor(Fixture f) => Rng(seed)
      .fork('${f.date.daysSinceEpoch}:${f.home.value}:${f.away.value}')
      .nextInt(0x7fffffff);
  List<LeagueTableRow> table(Competition competition) => _ranked(
    season.standings.where((r) => competition.members.contains(r.club)),
  );

  World updateClub(Club club) =>
      copyWith(clubs: [for (final c in clubs) c.id == club.id ? club : c]);

  Club _academy(Club club, GameDate day) => ensureDepth(
    club,
    day,
    Rng(seed).fork('youth:${club.id.value}:${day.daysSinceEpoch}'),
  );

  /// The side [club] sends out today. Computer-run clubs always name their
  /// best eligible XI; the manager's club keeps the chosen lineup, unless the
  /// match is left to the [assistant] and that lineup cannot play.
  Club fielded(Club club, {bool assistant = false}) {
    final mine = club.id == manager.club;
    if (mine && !assistant) return club;
    final ready = _academy(club, date);
    return mine && validLineup(ready)
        ? ready
        : ready.copyWith(lineup: () => bestLineup(ready));
  }

  /// Names the best eligible XI for the manager's club, calling up academy
  /// players first when too few are fit to fill the match sheet.
  World autoLineup() {
    final ready = _academy(managed, date);
    return updateClub(ready.copyWith(lineup: () => bestLineup(ready)));
  }

  /// Advances one day. On the manager's match day pass the played match as
  /// [userReport] (or just the score as [userResult]), or set [assistant] to
  /// have it simulated; otherwise the day does not pass.
  World advanceDay({
    MatchSummary? userResult,
    MatchReport? userReport,
    bool assistant = false,
  }) {
    final played = userReport?.summary ?? userResult;
    if (!assistant && nextMatch?.date == date && played == null) {
      return this;
    }
    final indexed = {for (final c in clubs) c.id: c},
        rows = {for (final r in season.standings) r.club: r};
    final nextFixtures = <Fixture>[];
    final nextOffice = Map<String, Object?>.of(office);
    if (!office.containsKey('sponsor')) {
      nextOffice['sponsorDeadline'] = sponsorDeadline.daysSinceEpoch;
    }
    for (final f in season.fixtures) {
      if (f.result != null || f.date != date) {
        nextFixtures.add(f);
        continue;
      }
      final user = f.home == manager.club || f.away == manager.club;
      final delegated = assistant && played == null;
      final home = fielded(indexed[f.home]!, assistant: delegated),
          away = fielded(indexed[f.away]!, assistant: delegated);
      final report = user && userReport != null
          ? userReport
          : simulatedReport(
              home,
              away,
              user && played != null
                  ? played
                  : QuickSimulator().play(home, away, seedFor(f)),
              Rng(seedFor(f)).fork('report'),
            );
      final r = report.summary;
      nextFixtures.add(f.copyWith(result: () => r));
      for (final team in [home, away]) {
        final atHome = team.id == f.home,
            mine = team.id == manager.club,
            gf = atHome ? r.homeGoals : r.awayGoals,
            ga = atHome ? r.awayGoals : r.homeGoals;
        final old = rows[team.id]!;
        rows[team.id] = old.copyWith(
          wins: old.wins + (gf > ga ? 1 : 0),
          draws: old.draws + (gf == ga ? 1 : 0),
          losses: old.losses + (gf < ga ? 1 : 0),
          goalsFor: old.goalsFor + gf,
          goalsAgainst: old.goalsAgainst + ga,
        );
        final inc = atHome
            ? matchRevenue(team, away, mine ? ticketLevel : 1)
            : 0;
        final reward = mine && office['sponsor'] == 1 && gf > ga ? 40000 : 0;
        if (mine) {
          nextOffice['income'] =
              (nextOffice['income'] as int? ?? 0) + inc + reward;
        }
        final pressure = mine && office['pledge'] == true;
        indexed[team.id] = applyMatch(
          team.copyWith(
            budget: Money(amount: team.budget.amount + inc + reward),
            fanSupport:
                (team.fanSupport +
                        gf.compareTo(ga) -
                        (atHome && mine && ticketLevel == 2 ? 1 : 0))
                    .clamp(0, 100),
            tacticalFamiliarity: (team.tacticalFamiliarity + 1).clamp(0, 100),
          ),
          report,
          Rng(seedFor(f)).fork('knocks:${team.id.value}'),
          moraleDelta:
              gf.compareTo(ga) *
              (pressure ? BalanceConfig.pledgeMorale : BalanceConfig.winMorale),
        );
      }
      if (user) nextOffice.remove('pledge');
    }
    final next = date.advance(1),
        weekly = next.calendarDate.weekday == DateTime.monday;
    for (final c in indexed.values.toList()) {
      var updated = c.copyWith(
        squad: [
          for (final p in c.squad)
            p.copyWith(
              injuryDays: math.max(0, p.injuryDays - 1),
              fitness: p.injuryDays == 1
                  ? BalanceConfig.returnFitness
                  : math.min(100, p.fitness + 2),
              morale: weekly ? p.morale + (60 - p.morale).sign : p.morale,
            ),
        ],
      );
      if (weekly) {
        updated = trainWeek(
          updated,
          next,
          Rng(seed).fork('train:${c.id.value}:${next.daysSinceEpoch}'),
        );
        final wage = c.squad.fold(0, (v, p) => v + p.contract.wage.amount),
            broadcast = c.reputation * 700;
        updated = updated.copyWith(
          budget: Money(amount: updated.budget.amount - wage + broadcast),
        );
        if (c.id == manager.club) {
          final logs = [
            ...(office['weeks'] as List<Object?>? ?? []),
            {
              'income': (nextOffice['income'] as int? ?? 0) + broadcast,
              'wages': wage,
            },
          ];
          nextOffice['weeks'] = logs
              .skip(math.max(0, logs.length - 8))
              .toList();
          nextOffice['income'] = 0;
          final members = division.members;
          final rank =
              _ranked(
                rows.values.where((r) => members.contains(r.club)),
              ).indexWhere((r) => r.club == c.id) +
              1;
          final trust =
              (c.boardTrust +
                      (rows[c.id]!.played == 0 ? 0 : (targetRank - rank).sign) +
                      (updated.budget.amount < 0 ? -2 : 0))
                  .clamp(0, 100);
          updated = updated.copyWith(boardTrust: trust);
          nextOffice['lowTrustWeeks'] = trust < 20
              ? (office['lowTrustWeeks'] as int? ?? 0) + 1
              : 0;
        }
      }
      indexed[c.id] = _academy(updated, next);
    }
    final advanced = copyWith(
      date: next,
      clubs: indexed.values.toList(),
      season: season.copyWith(
        fixtures: nextFixtures,
        standings: rows.values.toList(),
      ),
      office: nextOffice,
    );
    if (!nextOffice.containsKey('sponsor') &&
        next.daysSinceEpoch > sponsorDeadline.daysSinceEpoch) {
      return advanced.selectSponsor(0, byAssistant: true);
    }
    return advanced;
  }
}
