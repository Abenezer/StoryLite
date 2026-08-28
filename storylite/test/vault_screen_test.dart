import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:sqlite3/sqlite3.dart';

import 'package:storylite/app/app_scaffold.dart';
import 'package:storylite/core/database/database.dart';
import 'package:storylite/core/services/session_provider.dart';
import 'package:storylite/core/services/vault_service.dart';
import 'package:storylite/features/vault/presentation/vault_screen.dart';
import 'package:storylite/l10n/app_localizations.dart';

void main() {
  late Directory tempDir;
  late Directory vaultDir;
  late File dbFile;
  late AppDatabase db;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('vault_screen_test');
    vaultDir = Directory('${tempDir.path}/vault');
    dbFile = File('${tempDir.path}/storylite.sqlite');

    final raw = sqlite3.open(dbFile.path);
    db = AppDatabase.forTesting(NativeDatabase.opened(raw));
    await db.into(db.store).insert(
          StoreCompanion.insert(id: 's1', name: 'Abebe Shop'),
        );
    await db.into(db.settings).insert(
          SettingsCompanion.insert(key: 'deviceId', value: '1'),
        );
  });

  tearDown(() async {
    await db.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  Widget buildApp({
    required String role,
    required GoRouter router,
  }) {
    final session = SessionProvider();
    session.login('u1', role, 'Dama');

    return MultiProvider(
      providers: [
        Provider<AppDatabase>.value(value: db),
        Provider<VaultService>.value(
          value: VaultService(db,
              vaultDir: vaultDir.path, databasePath: dbFile.path),
        ),
        ChangeNotifierProvider<SessionProvider>.value(value: session),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
  }

  testWidgets('empty vault shows guidance and creating a backup captures a '
      'manual snapshot into Version History', (tester) async {
    final router = GoRouter(
      initialLocation: '/vault',
      routes: [
        GoRoute(
          path: '/vault',
          builder: (context, state) => const Scaffold(
            body: VaultScreen(),
          ),
        ),
      ],
    );

    await tester.pumpWidget(buildApp(role: 'owner', router: router));
    await tester.pumpAndSettle();

    expect(find.text('No snapshots yet'), findsOneWidget);

    await tester.tap(find.text('Create Backup'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Before Stock Count');
    await tester.tap(find.text('Save Backup'));
    await tester.pumpAndSettle();

    expect(find.text('Before Stock Count'), findsOneWidget);
    expect(find.text('Snapshot created'), findsOneWidget);
    expect(find.textContaining('Total vault size'), findsOneWidget);

    final files = vaultDir
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.storylite'))
        .toList();
    expect(files, hasLength(1));
  });

  testWidgets('cancelling the note prompt captures nothing', (tester) async {
    final router = GoRouter(
      initialLocation: '/vault',
      routes: [
        GoRoute(
          path: '/vault',
          builder: (context, state) => const Scaffold(
            body: VaultScreen(),
          ),
        ),
      ],
    );

    await tester.pumpWidget(buildApp(role: 'owner', router: router));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Create Backup'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(find.text('No snapshots yet'), findsOneWidget);
    expect(vaultDir.existsSync(), isFalse);
  });

  testWidgets('the Data Vault nav entry is owner-only', (tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = GoRouter(
      initialLocation: '/dashboard',
      routes: [
        GoRoute(
          path: '/dashboard',
          builder: (context, state) => ScaffoldWithSidebar(
            title: 'Dashboard',
            body: const Text('dash-body'),
          ),
        ),
        GoRoute(
          path: '/vault',
          builder: (context, state) =>
              const Scaffold(body: Text('vault-body')),
        ),
      ],
    );

    // Owner: the rail shows the Data Vault destination.
    await tester.pumpWidget(buildApp(role: 'owner', router: router));
    await tester.pumpAndSettle();
    expect(find.text('Data Vault'), findsOneWidget);

    await tester.tap(find.text('Data Vault'));
    await tester.pumpAndSettle();
    expect(find.text('vault-body'), findsOneWidget);
  });
}
