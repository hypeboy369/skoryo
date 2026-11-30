import 'dart:isolate';

import 'package:test/test.dart';

void main() {
  test('resolves the public match_engine library', () async {
    final uri = await Isolate.resolvePackageUri(
      Uri.parse('package:match_engine/match_engine.dart'),
    );
    expect(uri, isNotNull);
    expect(uri!.path, endsWith('/packages/match_engine/lib/match_engine.dart'));
  });
}
