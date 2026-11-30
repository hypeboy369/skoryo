import 'dart:io';
import 'package:game_core/game_core.dart';

void main(List<String> args) {
  final directory = args.length > 1
      ? Directory(args[1])
      : Directory.fromUri(
          Platform.script.resolve('../../app/assets/data/default_tr/'),
        );
  final loaded = DataPack.load({
    for (final key in DataPack.files)
      if (File('${directory.path}/$key.json').existsSync())
        key: File('${directory.path}/$key.json').readAsStringSync(),
  });
  if (loaded.pack == null) {
    stderr.writeln(loaded.errors.join('\n'));
    exitCode = 1;
    return;
  }
  final world = WorldGenerator(
    args.isEmpty ? 1 : int.parse(args.first),
    loaded.pack!,
  ).generate();
  void summary(String name, Iterable<Player> roster) {
    final players = roster.toList();
    final ages = [0, 0, 0];
    var wages = 0, rating = 0;
    for (final p in players) {
      final age =
          (world.date.calendarDate.year - p.birthDate.calendarDate.year) -
          (p.birthDate.calendarDate.month > world.date.calendarDate.month ||
                  (p.birthDate.calendarDate.month ==
                          world.date.calendarDate.month &&
                      p.birthDate.calendarDate.day >
                          world.date.calendarDate.day)
              ? 1
              : 0);
      ages[age < 24
          ? 0
          : age < 30
          ? 1
          : 2]++;
      wages += p.contract.wage.amount;
      rating += p.attributes.overall(p.position);
    }
    stdout.writeln(
      '$name | ${players.length} | ${(rating / players.length).toStringAsFixed(1)} | $wages | ${ages.join("/")}',
    );
  }

  stdout.writeln('Kulüp/lig | Kadro | OVR | Haftalık maaş | Yaş <24/24–29/30+');
  for (final c in world.clubs) {
    summary(c.name, c.squad);
  }
  for (final l in world.competitions.where(
    (l) => l.kind == CompetitionKind.league,
  )) {
    summary(
      l.name,
      world.clubs.where((c) => l.members.contains(c.id)).expand((c) => c.squad),
    );
  }
}
