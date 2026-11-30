import 'dart:io';
import 'package:match_engine/match_engine.dart';

TeamSheet sampleTeam(
  String prefix, {
  int rating = 50,
  Map<String, String> tactics = const {},
  String formation = '4-4-2',
  int morale = 50,
  int condition = 100,
  double fit = 1,
  int familiarity = 100,
}) {
  const positions = [
    'gk',
    'dl',
    'dc',
    'dc',
    'dr',
    'ml',
    'mc',
    'mc',
    'mr',
    'st',
    'st',
  ];
  final players = List.generate(
    20,
    (i) => EnginePlayer(
      '$prefix$i',
      i + 1,
      positions[i % 11],
      attributes: {
        for (final k in [
          'pace',
          'stamina',
          'strength',
          'passing',
          'shooting',
          'dribbling',
          'tackling',
          'positioning',
          'composure',
          'reflexes',
          'handling',
          'gkPositioning',
        ])
          k: rating,
      },
      morale: morale,
      fitness: condition,
      positionFit: fit,
    ),
  );
  return TeamSheet(
    players.take(11).toList(),
    players.skip(11).toList(),
    formation: formation,
    tactic: tactics,
    familiarity: familiarity,
  );
}

void main(List<String> args) {
  final seed = int.parse(
    args.where((a) => !a.startsWith('--')).firstOrNull ?? '1',
  );
  final match = FootballMatch(
    MatchSetup(
      sampleTeam('H'),
      sampleTeam('A'),
      seed,
      config: const EngineConfig(offsideEnabled: true),
    ),
  );
  while (!match.engine.isFinished) {
    match.step();
    for (final event in match.engine.drainEvents()) {
      stdout.writeln(
        '${event.minute} ${event.runtimeType} ${event.player ?? ""}',
      );
    }
    if (args.contains('--trace') && match.ticks % 60 == 0) {
      stdout.writeln(
        match.engine.active.map(
          (id, p) => MapEntry(
            id,
            '${p.position.x.toStringAsFixed(1)},${p.position.y.toStringAsFixed(1)}',
          ),
        ),
      );
    }
  }
  for (final e in match.engine.stats.entries) {
    stdout.writeln(
      '${e.key.name}: ${e.value.shots} shots, ${e.value.passes} passes, ${e.value.controlTicks} possession ticks',
    );
  }
  stdout.writeln(match.engine.result);
}
