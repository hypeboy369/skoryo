import 'dart:isolate';

import 'package:test/test.dart';

void main() {
  test('resolves the public game_core library', () async {
    final uri = await Isolate.resolvePackageUri(
      Uri.parse('package:game_core/game_core.dart'),
    );
    expect(uri, isNotNull);
    expect(uri!.path, endsWith('/packages/game_core/lib/game_core.dart'));
  });
}
