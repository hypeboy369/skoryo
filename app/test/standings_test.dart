import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_core/game_core.dart';
import 'package:skoryo/features/career/career_screen.dart';
import 'package:skoryo/infrastructure/data_pack_loader.dart';
import 'package:skoryo/infrastructure/save_store.dart';
import 'package:skoryo/l10n/app_localizations.dart';

void main() {
  testWidgets(
    'opens the managed division, shows match data and switches leagues',
    (tester) async {
      tester.view.physicalSize = const Size(360, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final pack = (await tester.runAsync(loadDefaultDataPack))!;
      final initial = WorldGenerator(5, pack).generate();
      var w = startCareer(
        initial,
        'Metehan',
        initial.leagues.last.members.first,
      );
      while (w.date != w.nextMatch!.date) {
        w = w.advanceDay();
      }
      w = w.advanceDay(userResult: MatchSummary(homeGoals: 3, awayGoals: 1));
      final store = MemorySaveStore();
      await store.write(0, SaveCodec.encode(w));
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: CareerScreen(store: store),
        ),
      );
      await tester.pumpAndSettle();
      final open = find.text('Tüm puan durumu');
      await tester.ensureVisible(open);
      await tester.tap(open);
      await tester.pumpAndSettle();
      expect(find.text(w.division.name), findsOneWidget);
      final leader = w.table(w.division).first;
      final name = w.clubs.firstWhere((c) => c.id == leader.club).name;
      await tester.tap(find.text(name));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Atılan gol: ${leader.goalsFor} · Yenilen gol: ${leader.goalsAgainst}',
        ),
        findsOneWidget,
      );
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.tap(find.text(w.division.name));
      await tester.pumpAndSettle();
      final other = w.leagues.first;
      await tester.tap(find.text(other.name).last);
      await tester.pumpAndSettle();
      final otherLeader = w.table(other).first;
      expect(
        find.text(w.clubs.firstWhere((c) => c.id == otherLeader.club).name),
        findsOneWidget,
      );
      expect(find.text(name), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
