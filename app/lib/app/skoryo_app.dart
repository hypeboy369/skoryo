import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter/foundation.dart';
import '../features/shell/presentation/gallery.dart';
import '../features/shell/presentation/shell.dart';
import '../shared/design.dart';
import '../l10n/app_localizations.dart';

class LocaleController extends Notifier<Locale> {
  @override
  Locale build() => const Locale('tr');

  void toggle() {
    state = state.languageCode == 'tr'
        ? const Locale('en')
        : const Locale('tr');
  }
}

final localeProvider = NotifierProvider<LocaleController, Locale>(
  LocaleController.new,
);

const _paths = ['/', '/squad', '/tactics', '/transfers', '/club'];
const _gallery = '/dev/gallery';

class SkoryoApp extends ConsumerStatefulWidget {
  const SkoryoApp({super.key});
  @override
  ConsumerState<SkoryoApp> createState() => _AppState();
}

class _AppState extends ConsumerState<SkoryoApp> {
  var mode = ThemeMode.dark;
  late final router = _ShellRouter(
    () => ref.read(localeProvider.notifier).toggle(),
    () => setState(
      () => mode = mode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark,
    ),
  );
  @override
  void dispose() {
    router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    locale: ref.watch(localeProvider),
    themeMode: mode,
    theme: Design.theme(Brightness.light),
    darkTheme: Design.theme(Brightness.dark),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    onGenerateTitle: (context) => AppLocalizations.of(context)!.appName,
    routeInformationParser: const _PathParser(),
    routerDelegate: router,
  );
}

class _PathParser extends RouteInformationParser<String> {
  const _PathParser();
  @override
  Future<String> parseRouteInformation(RouteInformation info) =>
      SynchronousFuture(info.uri.path);
  @override
  RouteInformation restoreRouteInformation(String configuration) =>
      RouteInformation(uri: Uri.parse(configuration));
}

class _ShellRouter extends RouterDelegate<String>
    with ChangeNotifier, PopNavigatorRouterDelegateMixin<String> {
  _ShellRouter(this.language, this.theme);
  final VoidCallback language, theme;
  @override
  final navigatorKey = GlobalKey<NavigatorState>();
  int index = 0;
  bool gallery = false;
  @override
  String get currentConfiguration => gallery ? _gallery : _paths[index];
  @override
  Future<void> setNewRoutePath(String configuration) async {
    gallery = kDebugMode && configuration == _gallery;
    if (!gallery) {
      final match = _paths.indexOf(configuration);
      index = match < 0 ? 0 : match;
    }
  }

  @override
  Widget build(BuildContext context) => Navigator(
    key: navigatorKey,
    pages: [
      MaterialPage<void>(
        key: const ValueKey('shell'),
        child: ClubShell(
          index: index,
          onSelect: (value) {
            Router.navigate(context, () {
              index = value;
              notifyListeners();
            });
          },
          onLanguage: language,
          onTheme: theme,
          onGallery: () {
            gallery = kDebugMode;
            notifyListeners();
          },
        ),
      ),
      if (gallery && kDebugMode)
        const MaterialPage<void>(key: ValueKey(_gallery), child: Gallery()),
    ],
    onDidRemovePage: (page) {
      if (page.key == const ValueKey(_gallery) && gallery) {
        gallery = false;
        notifyListeners();
      }
    },
  );
}
