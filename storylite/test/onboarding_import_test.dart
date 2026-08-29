import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:sqlite3/sqlite3.dart';

import 'package:storylite/core/database/database.dart';
import 'package:storylite/core/services/active_database.dart';
import 'package:storylite/core/services/session_provider.dart';
import 'package:storylite/core/services/vault_service.dart';
import 'package:storylite/features/onboarding/presentation/onboarding_screen.dart';
import 'package:storylite/l10n/app_localizations.dart';

void main() {
  late Directory tempDir;
  late Directory vaultDir;
  late File dbFile;
  late AppDatabase db;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('onboarding_import_test');
    vaultDir = Directory('${tempDir.path}/vault');
    dbFile = File('${tempDir.path}/storylite.sqlite');

    final raw = sqlite3.open(dbFile.path);
    db = AppDatabase.forTesting(NativeDatabase.opened(raw));
  });

  tearDown(() async {
    await db.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  Widget buildApp() {
    final router = GoRouter(
      initialLocation: '/onboarding',
      routes: [
        GoRoute(
          path: '/onboarding',
          builder: (context, state) => const Scaffold(body: OnboardingScreen()),
        ),
        GoRoute(
          path: '/login',
          builder: (context, state) => const Scaffold(body: Text('login-page')),
        ),
      ],
    );
    return MultiProvider(
      providers: [
        Provider<AppDatabase>.value(value: db),
        Provider<VaultService>.value(
          value: VaultService(db,
              vaultDir: vaultDir.path, databasePath: dbFile.path),
        ),
        ChangeNotifierProvider<ActiveDatabase>(
          create: (_) => ActiveDatabase(db),
        ),
        ChangeNotifierProvider(create: (_) => SessionProvider()),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
  }

  testWidgets('the onboarding screen offers the Open backup file door',
      (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(find.text('Open backup file'), findsOneWidget);
    // The wizard still stands beside it — the import path is a fork.
    expect(find.text('Welcome to StoryLite'), findsOneWidget);
    expect(find.text('Start'), findsOneWidget);
  });

  testWidgets('opening a file without a picker plugin fails gracefully and '
      'keeps the wizard', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open backup file'));
    await tester.pumpAndSettle();

    // FilePicker is unregistered in the test environment, so the flow reports
    // importing unavailable and leaves the wizard untouched (web/no-plugin).
    expect(find.text('Importing is not available here'), findsOneWidget);
    expect(find.text('Welcome to StoryLite'), findsOneWidget);
  });
}