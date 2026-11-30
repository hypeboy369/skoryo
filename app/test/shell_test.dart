import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skoryo/app/skoryo_app.dart';
import 'package:skoryo/shared/components.dart';

void main() {
  for (final width in [360.0, 600.0, 1280.0]) {
    for (final scale in [1.0, 1.3]) {
      testWidgets('shell and gallery at width $width, scale $scale', (
        tester,
      ) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, width >= 1024 ? 800 : 640);
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await tester.pumpWidget(const ProviderScope(child: SkoryoApp()));
        await tester.pumpAndSettle();
        expect(
          find.byType(width < 600 ? NavigationBar : NavigationRail),
          findsOneWidget,
        );
        expect(
          find.byType(StatTile),
          width >= 1024 ? findsOneWidget : findsNothing,
        );
        await tester.tap(find.text('Kadro').first);
        await tester.pumpAndSettle();
        expect(find.text('Kadroda henüz oyuncu yok.'), findsOneWidget);
        await tester.tap(find.text('Ana Sayfa').first);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Açık temaya geç'));
        await tester.pumpAndSettle();
        expect(find.text('Koyu temaya geç'), findsOneWidget);
        await tester.ensureVisible(find.text('Bileşen galerisi'));
        await tester.tap(find.text('Bileşen galerisi'));
        await tester.pumpAndSettle();
        expect(find.byType(PlayerRow), findsOneWidget);
        await tester.ensureVisible(find.text('Yüksek'));
        await tester.tap(find.text('Yüksek'));
        await tester.pumpAndSettle();
        expect(find.text('Top kazanma ve yorgunluk artar.'), findsOneWidget);
        await tester.ensureVisible(find.text('Yardımcıya bırak'));
        await tester.tap(find.text('Yardımcıya bırak'));
        await tester.pumpAndSettle();
        expect(find.byType(ConfirmDialog), findsOneWidget);
        await tester.tap(find.text('Vazgeç'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }
}
