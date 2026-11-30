import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_core/game_core.dart';
import 'package:skoryo/features/career/career_setup.dart';
import 'package:skoryo/infrastructure/data_pack_loader.dart';
import 'package:skoryo/l10n/app_localizations.dart';

void main() {
  testWidgets('chosen portrait, seed and second-division club survive saving', (
    tester,
  ) async {
    final data = (await tester.runAsync(loadDefaultDataPack))!;
    final initial = WorldGenerator(1, data).generate();
    World? career;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ListView(
            children: [
              CareerSetup(
                initial: initial,
                data: data,
                busy: false,
                onStart: (world) async {
                  career = SaveCodec.decode(SaveCodec.encode(world)).world;
                },
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kulüpleri gör'));
    await tester.pumpAndSettle();
    expect(find.text('Portre seç'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, '  Deniz  ');
    await tester.tap(find.bySemanticsLabel('Portre 3'));
    await tester.tap(find.text('Dünya ayarları'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).last, '42');
    await tester.tap(find.text('Kulüpleri gör'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(initial.leagues.first.name));
    await tester.pumpAndSettle();
    final league = initial.leagues.last;
    await tester.tap(find.text(league.name).last);
    await tester.pumpAndSettle();
    final club = initial.clubs.firstWhere((c) => c.id == league.members[1]);
    await tester.ensureVisible(find.text(club.name));
    await tester.tap(find.text(club.name));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byType(FilledButton));
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(career!.seed, 42);
    expect(career!.manager.avatar, 2);
    expect(career!.manager.name, 'Deniz');
    expect(career!.managed.id, club.id);
    expect(career!.division.id, league.id);
    final old = career!.manager.toJson()..remove('avatar');
    expect(Manager.fromJson(old).avatar, 0);
  });
}
