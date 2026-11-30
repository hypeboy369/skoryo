import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'package:match_engine/match_engine.dart';
import 'sim_match.dart' show sampleTeam;

const presets = [
  ('4-4-2', <String, String>{}),
  ('4-3-3', {'passing': 'short', 'press': 'high'}),
  ('4-5-1', {'backLine': 'deep', 'passing': 'long'}),
  ('4-4-2', {'width': 'wide'}),
  ('4-2-3-1', {'press': 'high', 'tempo': 'fast'}),
  ('5-3-2', {'backLine': 'deep', 'mentality': 'defensive'}),
];
Map<String, num> runScenario(String name, int n) {
  final fields = name.split('_');
  final matrix = fields.first == 'pair';
  final h = matrix ? presets[int.parse(fields[1])] : presets.first,
      a = matrix ? presets[int.parse(fields[2])] : presets.first;
  if (n < 1) throw ArgumentError.value(n, 'matches');
  var spacing = 0.0, lineHeight = 0.0, remainingFitness = 0.0, distance = 0.0;
  var observations = 0,
      recoveries = 0,
      homePasses = 0,
      homeCompleted = 0,
      invalidCoordinates = 0;
  var wins = 0,
      draws = 0,
      goals = 0,
      shots = 0,
      homeTicks = 0,
      allTicks = 0,
      passes = 0,
      onTarget = 0,
      successful = 0,
      noShots = 0,
      forced = 0,
      totalTicks = 0;
  for (var seed = 0; seed < n; seed++) {
    final game = FootballMatch(
      MatchSetup(
        sampleTeam(
          'h',
          rating: 50 + (fields.first == 'gap' ? int.parse(fields.last) : 0),
          formation: h.$1,
          tactics: {
            ...h.$2,
            if (name == 'press') 'press': 'high',
            if (name == 'long') 'passing': 'long',
            if (name == 'short') 'passing': 'short',
            if (name == 'high_line') 'backLine': 'high',
            if (name == 'deep_line') 'backLine': 'deep',
          },
          condition: name == 'condition' ? 70 : 100,
          morale: name == 'morale' ? 85 : (name == 'talk' ? 54 : 50),
          fit: name == 'out_of_position' ? 0.75 : 1,
          familiarity: name == 'familiarity' ? 40 : 100,
        ),
        sampleTeam(
          'a',
          formation: a.$1,
          tactics: a.$2,
          morale: name == 'morale' ? 35 : 50,
        ),
        seed,
        config: EngineConfig(
          offsideEnabled: true,
          homeAdvantage: name == 'home_advantage',
        ),
      ),
    );
    while (!game.engine.isFinished) {
      game.step();
      if (game.ticks % 600 == 0 && game.engine.state.phase == Phase.inPlay) {
        final players = game.engine.active.entries
            .where((e) => e.key.startsWith('h'))
            .toList();
        for (final p in players) {
          final pos = p.value.position;
          if (!pos.x.isFinite || !pos.y.isFinite) invalidCoordinates++;
          var near = double.infinity;
          for (final q in players) {
            if (q.key != p.key) {
              near = math.min(near, (q.value.position - pos).length);
            }
          }
          spacing += near / players.length;
        }
        final defenders = players.where(
          (p) => ['h1', 'h2', 'h3', 'h4'].contains(p.key),
        );
        if (defenders.isNotEmpty) {
          lineHeight +=
              defenders
                  .map(
                    (e) =>
                        e.value.position.x *
                        game.engine.state.attackDirection(Team.home),
                  )
                  .reduce((a, b) => a + b) /
              defenders.length;
        }
        observations++;
      }
    }
    final s = game.engine.state;
    goals += s.homeGoals + s.awayGoals;
    if (s.homeGoals > s.awayGoals) wins++;
    if (s.homeGoals == s.awayGoals) draws++;
    final hs = game.engine.stats[Team.home]!,
        as = game.engine.stats[Team.away]!;
    remainingFitness +=
        game.fitness.entries
            .where(
              (e) =>
                  e.key.startsWith('h') && int.parse(e.key.substring(1)) < 11,
            )
            .fold(0.0, (s, e) => s + e.value) /
        11;
    distance += hs.passDistance;
    recoveries += hs.highRecoveries;
    homePasses += hs.passes;
    homeCompleted += hs.completedPasses;
    if (hs.shots == 0 || as.shots == 0) noShots++;
    homeTicks += hs.controlTicks;
    allTicks += hs.controlTicks + as.controlTicks;
    forced += s.forcedRestarts;
    totalTicks += game.ticks;
    for (final v in [hs, as]) {
      passes += v.passes;
      successful += v.completedPasses;
      shots += v.shots;
      onTarget += v.onTarget;
    }
  }
  return {
    'matches': n,
    'nearestTeammate': spacing / math.max(observations, 1),
    'invalidCoordinates': invalidCoordinates,
    'fitness': remainingFitness / n,
    'passDistance': distance / math.max(1, homePasses),
    'homePassAccuracy': homeCompleted / math.max(1, homePasses),
    'highRecoveries': recoveries / n,
    'lineHeight': lineHeight / math.max(1, observations),
    'goals': goals / n,
    'homeWin': wins / n,
    'draw': draws / n,
    'shotsPerTeam': shots / (2 * n),
    'shotAccuracy': onTarget / math.max(1, shots),
    'passAccuracy': successful / math.max(1, passes),
    'homePossession': homeTicks / math.max(1, allTicks),
    'liveFraction': n * 16200 / totalTicks,
    'noShots': noShots,
    'forced': forced,
  };
}

Future<void> main(List<String> args) async {
  final table = args.contains('--table');
  args = args.where((arg) => arg != '--table').toList();
  final n = int.parse(args.firstOrNull ?? '50');
  final scenarios = args.length > 1
      ? args.skip(1).toList()
      : [
          'equal',
          'home_advantage',
          'press',
          'long',
          'short',
          'high_line',
          'deep_line',
          'gap_5',
          'gap_10',
          'gap_20',
          'morale',
          'talk',
          'condition',
          'familiarity',
          'out_of_position',
          for (var i = 0; i < 6; i++)
            for (var j = 0; j < 6; j++)
              if (i != j) 'pair_${i}_$j',
        ];
  final results = <String, Map<String, num>>{};
  for (var i = 0; i < scenarios.length; i += 4) {
    final batch = scenarios.skip(i).take(4);
    final values = await Future.wait(
      batch.map((s) => Isolate.run(() => runScenario(s, n))),
    );
    for (var j = 0; j < values.length; j++) {
      results[scenarios[i + j]] = values[j];
      stderr.writeln(
        '${scenarios[i + j]}  ${values[j]["goals"]} goals  ${values[j]["homeWin"]} home wins',
      );
    }
  }
  if (table) {
    stdout.writeln('Scenario\tMatches\tGoals\tHome win %\tDraw %\tShots/team');
    for (final row in results.entries) {
      final r = row.value;
      stdout.writeln(
        [
          row.key,
          r['matches'],
          r['goals']!.toStringAsFixed(2),
          (100 * r['homeWin']!).toStringAsFixed(1),
          (100 * r['draw']!).toStringAsFixed(1),
          r['shotsPerTeam']!.toStringAsFixed(2),
        ].join('\t'),
      );
    }
  } else {
    stdout.writeln(const JsonEncoder.withIndent('  ').convert(results));
  }
}
