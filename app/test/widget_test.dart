import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skoryo/app/skoryo_app.dart';

void main() {
  for (final size in [const Size(360, 640), const Size(1280, 800)]) {
    testWidgets('switches both ways at $size', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(const ProviderScope(child: SkoryoApp()));
      await tester.pumpAndSettle();
      expect(find.text('Sürüm 1.0.0'), findsOneWidget);
      await tester.tap(find.text('İngilizceye geç'));
      await tester.pumpAndSettle();
      expect(find.text('Version 1.0.0'), findsOneWidget);
      await tester.tap(find.text('Switch to Turkish'));
      await tester.pumpAndSettle();
      expect(find.text('Sürüm 1.0.0'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
