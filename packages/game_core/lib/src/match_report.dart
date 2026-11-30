part of 'career.dart';

/// What one player took out of a match. Transient: only the [MatchSummary] is
/// stored in the save; the rest is applied to the squads right away.
class PlayerMatch {
  const PlayerMatch({
    required this.fitness,
    this.yellows = 0,
    this.sentOff = false,
    this.goals = 0,
    this.assists = 0,
  });

  /// Condition at the final whistle, 0–100.
  final int fitness;
  final int yellows;
  final bool sentOff;
  final int goals;
  final int assists;

  /// Sent off without a second yellow.
  bool get straightRed => sentOff && yellows < 2;
}

/// Result plus the per-player aftermath of one match.
class MatchReport {
  MatchReport(this.summary, Map<PlayerId, PlayerMatch> players)
    : players = Map.unmodifiable(players);
  final MatchSummary summary;

  /// Everyone who took the pitch, both sides.
  final Map<PlayerId, PlayerMatch> players;
}

/// Reads the aftermath of a finished engine match. [events] must hold every
/// event of that match (`LiveEngineSource.events` or one final `drainEvents`).
MatchReport reportFromEngine(MatchEngine engine, Iterable<MatchEvent> events) {
  final result = engine.result;
  final appeared = <String>{
    for (final p in engine.setup.home.starters) p.id,
    for (final p in engine.setup.away.starters) p.id,
  };
  final yellows = <String, int>{},
      goals = <String, int>{},
      assists = <String, int>{};
  final sentOff = <String>{};
  for (final e in events) {
    final id = e.player;
    if (id == null) continue;
    if (e is SubstitutionMade) {
      appeared.add(id);
    } else if (e is YellowCard) {
      yellows[id] = (yellows[id] ?? 0) + 1;
    } else if (e is RedCard) {
      sentOff.add(id);
    } else if (e is Goal) {
      if (!e.ownGoal) goals[id] = (goals[id] ?? 0) + 1;
      final assist = e.assist;
      if (assist != null) assists[assist] = (assists[assist] ?? 0) + 1;
    }
  }
  return MatchReport(
    MatchSummary(homeGoals: result.home, awayGoals: result.away),
    {
      for (final id in appeared)
        PlayerId(value: id): PlayerMatch(
          fitness: (engine.fitness[id] ?? 0).round().clamp(0, 100),
          yellows: yellows[id] ?? 0,
          sentOff: sentOff.contains(id),
          goals: goals[id] ?? 0,
          assists: assists[id] ?? 0,
        ),
    },
  );
}

/// Aftermath for a match that was not played in the engine: every starter
/// tires by stamina and may pick up a card; goals go to likely scorers.
MatchReport simulatedReport(
  Club home,
  Club away,
  MatchSummary result,
  Rng rng,
) {
  final players = <PlayerId, PlayerMatch>{};
  for (final (club, scored) in [
    (home, result.homeGoals),
    (away, result.awayGoals),
  ]) {
    final starters = club.squad
        .where((p) => club.lineup?.starters.contains(p.id) ?? false)
        .toList();
    if (starters.isEmpty) continue;
    final weights = {
      for (final p in starters)
        p.id: BalanceConfig.scorerWeight(p.position) * p.attributes.shooting,
    };
    final goals = <PlayerId, int>{}, assists = <PlayerId, int>{};
    final assistRng = rng.fork('assists:${club.id.value}');
    for (var i = 0; i < scored; i++) {
      final scorer = rng.weightedPick(weights);
      goals[scorer] = (goals[scorer] ?? 0) + 1;
      if (starters.length > 1 &&
          assistRng.chance(BalanceConfig.simulatedAssistChance)) {
        final passer = assistRng.weightedPick({
          for (final p in starters)
            if (p.id != scorer) p.id: p.attributes.passing.toDouble(),
        });
        assists[passer] = (assists[passer] ?? 0) + 1;
      }
    }
    for (final p in starters) {
      final sentOff = rng.chance(BalanceConfig.simulatedRedChance);
      final booked =
          !sentOff && rng.chance(BalanceConfig.simulatedYellowChance);
      players[p.id] = PlayerMatch(
        fitness:
            (p.fitness -
                    BalanceConfig.simulatedFitnessCost -
                    (100 - p.attributes.stamina) *
                        BalanceConfig.staminaFitnessCost)
                .round()
                .clamp(0, 100),
        yellows: booked ? 1 : 0,
        sentOff: sentOff,
        goals: goals[p.id] ?? 0,
        assists: assists[p.id] ?? 0,
      );
    }
  }
  return MatchReport(result, players);
}

/// Applies one match to a club's squad: fatigue, morale, bans and knocks.
/// Players missing from [report] did not play; their bans still tick down.
Club applyMatch(
  Club club,
  MatchReport report,
  Rng rng, {
  required int moraleDelta,
}) => club.copyWith(
  squad: [
    for (final p in club.squad)
      _afterMatch(
        p,
        report.players[p.id],
        rng,
        club.facilities.medical,
        moraleDelta,
      ),
  ],
);

Player _afterMatch(
  Player p,
  PlayerMatch? line,
  Rng rng,
  int medical,
  int moraleDelta,
) {
  final available = p.injuryDays == 0 && p.suspensionMatches == 0;
  var ban = math.max(0, p.suspensionMatches - 1);
  var yellows = p.yellowCards, fitness = p.fitness, injury = p.injuryDays;
  if (line != null) {
    fitness = math.min(p.fitness, line.fitness);
    if (line.sentOff) {
      ban += line.straightRed
          ? BalanceConfig.straightRedBan
          : BalanceConfig.secondYellowBan;
    } else if (line.yellows > 0) {
      yellows += line.yellows;
      if (yellows >= BalanceConfig.yellowCardLimit) {
        yellows -= BalanceConfig.yellowCardLimit;
        ban++;
      }
    }
    final risk =
        BalanceConfig.matchInjuryBase +
        p.injuryProneness * BalanceConfig.matchInjuryProneness +
        (100 - fitness) * BalanceConfig.matchInjuryFatigue;
    if (injury == 0 && rng.chance(risk)) {
      injury = injuryLength(rng, medical);
    }
  }
  final benched = line == null && available && p.contract.role == Role.starter;
  return p.copyWith(
    fitness: fitness,
    morale: (p.morale + moraleDelta - (benched ? 1 : 0)).clamp(0, 100),
    suspensionMatches: ban,
    yellowCards: yellows,
    seasonGoals: p.seasonGoals + (line?.goals ?? 0),
    seasonAssists: p.seasonAssists + (line?.assists ?? 0),
    injuryDays: injury,
  );
}
