import 'dart:io';

Future<void> main(List<String> arguments) async {
  if (arguments.any((argument) => argument != '--full')) {
    stderr.writeln('Usage: dart run tool/check.dart [--full]');
    exitCode = 64;
    return;
  }
  final root = File.fromUri(Platform.script).parent.parent.path;
  Future<void> run(
    String executable,
    List<String> args, [
    String dir = '.',
  ]) async {
    final process = await Process.start(
      executable,
      args,
      workingDirectory: '$root/$dir',
      mode: ProcessStartMode.inheritStdio,
      runInShell: Platform.isWindows,
    );
    final result = await process.exitCode;
    if (result != 0) exit(result);
  }

  await run('flutter', ['gen-l10n'], 'app');
  await run('dart', [
    'format',
    '--output=none',
    '--set-exit-if-changed',
    'tool',
    'tools/test',
    'tools/bin',
    'packages',
    'app/lib',
    'app/test',
  ]);
  await run('dart', ['analyze', '--fatal-infos']);
  for (final dir in ['packages/match_engine', 'packages/game_core', 'tools']) {
    await run('dart', [
      'test',
      if (dir == 'tools' && !arguments.contains('--full')) ...[
        '--exclude-tags',
        'slow',
      ],
    ], dir);
  }
  await run('flutter', ['test', '--no-pub'], 'app');
}
