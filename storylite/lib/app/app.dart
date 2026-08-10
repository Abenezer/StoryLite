import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import '../core/database/database.dart';
import '../core/services/session_provider.dart';
import '../core/services/locale_provider.dart';
import '../core/services/theme_provider.dart';
import '../l10n/app_localizations.dart';
import 'router.dart';
import 'theme.dart';

class StoryLiteApp extends StatelessWidget {
  final AppDatabase database;

  const StoryLiteApp({super.key, required this.database});

  @override
  Widget build(BuildContext context) {
    final localeProvider = LocaleProvider(database);
    final themeProvider = ThemeProvider(database);

    return FutureBuilder(
      future: Future.wait([
        localeProvider.loadSavedLocale(),
        themeProvider.loadSavedThemeMode(),
      ]),
      builder: (context, snapshot) {
        return MultiProvider(
          providers: [
            ChangeNotifierProvider<LocaleProvider>.value(value: localeProvider),
            ChangeNotifierProvider<ThemeProvider>.value(value: themeProvider),
          ],
          child: Consumer<LocaleProvider>(
            builder: (context, lp, _) {
              return MultiProvider(
                providers: [
                  Provider<AppDatabase>.value(value: database),
                  ChangeNotifierProvider(create: (_) => SessionProvider()),
                ],
                child: Consumer<ThemeProvider>(
                  builder: (context, tp, _) {
                    return MaterialApp.router(
                      title: 'StoryLite',
                      theme: StoryLiteTheme.light,
                      darkTheme: StoryLiteTheme.dark,
                      themeMode: tp.themeMode,
                      routerConfig: createRouter(),
                      debugShowCheckedModeBanner: false,
                      locale: lp.locale,
                      supportedLocales: AppLocalizations.supportedLocales,
                      localizationsDelegates: const [
                        AppLocalizations.delegate,
                        GlobalMaterialLocalizations.delegate,
                        GlobalWidgetsLocalizations.delegate,
                        GlobalCupertinoLocalizations.delegate,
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
  }
}
