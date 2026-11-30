import 'dart:io';

import 'package:test/test.dart';

void main() {
  for (final name in ['match_engine', 'game_core']) {
    test('$name stays independent of Flutter and platform IO', () {
      final directory = Directory('../packages/$name/lib');
      final sources = directory
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'));
      expect(sources, isNotEmpty);
      for (final file in sources) {
        final source = file.readAsStringSync();
        expect(source, isNot(contains('dart:io')), reason: file.path);
        expect(source, isNot(contains('package:flutter/')), reason: file.path);
        if (name == 'match_engine') {
          expect(
            source,
            isNot(contains('package:game_core/')),
            reason: file.path,
          );
        }
      }
    });
  }
}
