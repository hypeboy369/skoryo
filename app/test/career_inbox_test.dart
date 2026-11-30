import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_core/game_core.dart';
import 'package:skoryo/features/career/career_screen.dart';
import 'package:skoryo/infrastructure/data_pack_loader.dart';
import 'package:skoryo/infrastructure/save_store.dart';
import 'package:skoryo/l10n/app_localizations.dart';

class DelayedStore extends MemorySaveStore {
  final pending = Completer<void>();
  int writes = 0;

  @override
  Future<void> write(int slot, Uint8List bytes) async {
    if (++writes > 1) await pending.future;
    await super.write(slot, bytes);
  }
}

void main() {
  testWidgets('backgrounding during an inbox save keeps the updated report', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 1600);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final pack = (await tester.runAsync(loadDefaultDataPack))!;
    final initial = WorldGenerator(1, pack).generate();
    var world = startCareer(initial, 'Deniz', initial.clubs.first.id);
    while (world.date != world.nextMatch!.date) {
      world = world.advanceDay();
    }
    world = world.advanceDay(
      userResult: MatchSummary(homeGoals: 2, awayGoals: 1),
    );
    final store = DelayedStore();
    await store.write(0, SaveCodec.encode(world));
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('tr'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: CareerScreen(store: store),
      ),
    );
    await tester.pumpAndSettle();
    final reports = find.text('Bu sezonun maç raporları');
    await tester.scrollUntilVisible(
      reports,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(reports);
    await tester.pumpAndSettle();
    final read = find.byTooltip('Okundu olarak işaretle');
    await tester.ensureVisible(read);
    await tester.tap(read);
    await tester.pump();
    expect(store.writes, 2);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    store.pending.complete();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(store.writes, 2);
    expect(
      SaveCodec.decode(
        (await store.read(0))!,
      ).world.matchReports.single.reportRead,
      isTrue,
    );
    expect(find.text('Okunmamış rapor: 0'), findsOneWidget);
  });
}
