import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../core/database/database.dart';
import '../core/services/active_database.dart';
import '../core/services/session_provider.dart';
import '../core/services/locale_provider.dart';
import '../core/services/theme_provider.dart';
import '../core/services/vault_service.dart';
import '../l10n/app_localizations.dart';
import 'router.dart';
import 'theme.dart';

class StoryLiteApp extends StatefulWidget {
  final AppDatabase database;

  const StoryLiteApp({super.key, required this.database});

  @override
  State<StoryLiteApp> createState() => _StoryLiteAppState();
}

class _StoryLiteAppState extends State<StoryLiteApp> {
  /// The router must be created exactly once. Creating it inside `build()`
  /// means every provider notification or FutureBuilder completion builds a
  /// brand-new GoRouter that resets to `initialLocation` (`/login`) — which
  /// swallows the login → onboarding redirect on a fresh (post-wipe) database
  /// and strands the user on a perpetual loading spinner.
  late final GoRouter _router = createRouter();

  /// The database holder the Data Vault's restore swaps (ADR-0014). The whole
  /// tree rebuilds on a swap so every screen re-reads the active database.
  late final ActiveDatabase _activeDatabase;

  @override
  void initState() {
    super.initState();
    _activeDatabase = ActiveDatabase(widget.database);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _activeDatabase,
      builder: (context, _) {
        final db = _activeDatabase.db;
        final localeProvider = LocaleProvider(db);
        final themeProvider = ThemeProvider(db);

        return FutureBuilder(
          future: Future.wait([
            localeProvider.loadSavedLocale(),
            themeProvider.loadSavedThemeMode(),
          ]),
          builder: (context, snapshot) {
            return MultiProvider(
              providers: [
                ChangeNotifierProvider<LocaleProvider>.value(
                    value: localeProvider),
                ChangeNotifierProvider<ThemeProvider>.value(
                    value: themeProvider),
              ],
              child: Consumer<LocaleProvider>(
                builder: (context, lp, _) {
                  return MultiProvider(
                    providers: [
                      ChangeNotifierProvider<ActiveDatabase>.value(
                          value: _activeDatabase),
                      Provider<AppDatabase>.value(value: db),
                      ChangeNotifierProvider(create: (_) => SessionProvider()),
                      ProxyProvider<AppDatabase, VaultService>(
                        update: (_, db, _) => VaultService(db),
                      ),
                    ],
                    child: Consumer<ThemeProvider>(
                      builder: (context, tp, _) {
                        return MaterialApp.router(
                          title: 'StoryLite',
                          theme: StoryLiteTheme.light,
                          darkTheme: StoryLiteTheme.dark,
                          themeMode: tp.themeMode,
                          routerConfig: _router,
                          debugShowCheckedModeBanner: false,
                          locale: lp.locale,
                          supportedLocales: AppLocalizations.supportedLocales,
                          localizationsDelegates: const [
                            AppLocalizations.delegate,
                            ...GlobalMaterialLocalizations.delegates,
                          ],
                        );
                      },
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}
