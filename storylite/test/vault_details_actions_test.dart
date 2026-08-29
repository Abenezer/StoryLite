import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:sqlite3/sqlite3.dart';

import 'package:storylite/core/database/database.dart';
import 'package:storylite/l10n/app_localizations.dart';
import 'package:storylite/core/services/active_database.dart';
import 'package:storylite/core/services/session_provider.dart';
import 'package:storylite/core/services/vault_service.dart';
import 'package:storylite/features/vault/presentation/backup_details_screen.dart';
import 'package:storylite/features/vault/presentation/vault_screen.dart';

void main() {
  late Directory tempDir;
  late Directory vaultDir;
  late File dbFile;
  late AppDatabase db;
  late VaultService vault;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('vault_details_test');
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

    vault = VaultService(db, vaultDir: vaultDir.path, databasePath: dbFile.path);
  });

  tearDown(() async {
    await db.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  Widget buildHarness({
    required VaultSnapshot snapshot,
    required GoRouter router,
  }) {
    return MultiProvider(
      providers: [
        Provider<AppDatabase>.value(value: db),
        Provider<VaultService>.value(value: vault),
      ],
      child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
    );
  }

  group('BackupDetailsScreen actions', () {
    testWidgets('delete removes the snapshot file and returns to history',
        (tester) async {
      final snapshot = await vault.capture(
          note: 'to be deleted', kind: vaultManualKind);
      expect(
        File('${vaultDir.path}/${snapshot.fileName}').existsSync(),
        isTrue,
      );

      final router = GoRouter(
        initialLocation: '/history',
        routes: [
          GoRoute(
            path: '/history',
            builder: (context, state) => Scaffold(
              body: Builder(
                builder: (context) => Center(
                  child: TextButton(
                    onPressed: () =>
                        context.push('/details', extra: snapshot),
                    child: const Text('open details'),
                  ),
                ),
              ),
            ),
          ),
          GoRoute(
            path: '/details',
            builder: (context, state) => Scaffold(
              body: BackupDetailsScreen(snapshot: state.extra as VaultSnapshot),
            ),
          ),
        ],
      );

      await tester.pumpWidget(buildHarness(snapshot: snapshot, router: router));
      await tester.pumpAndSettle();

      await tester.tap(find.text('open details'));
      await tester.pumpAndSettle();
      expect(find.text('Delete'), findsOneWidget);
      expect(find.text('Export'), findsOneWidget);

      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(find.text('Delete this snapshot?'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, 'Delete').last);
      await tester.pumpAndSettle();

      // Back on the history screen, the file is gone.
      expect(find.text('open details'), findsOneWidget);
      expect(
        File('${vaultDir.path}/${snapshot.fileName}').existsSync(),
        isFalse,
      );
      expect(find.text('Snapshot deleted'), findsOneWidget);
    });

    testWidgets('export without a file picker shows the unavailable message',
        (tester) async {
      final snapshot = await vault.capture(kind: vaultManualKind);

      final router = GoRouter(
        initialLocation: '/details',
        routes: [
          GoRoute(
            path: '/details',
            builder: (context, state) => Scaffold(
              body: BackupDetailsScreen(snapshot: snapshot),
            ),
          ),
        ],
      );

      await tester.pumpWidget(buildHarness(snapshot: snapshot, router: router));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Export'));
      await tester.pumpAndSettle();

      expect(find.text('Exporting is not available here'), findsOneWidget);
    });
  });

  group('VaultScreen import', () {
    testWidgets('import without a file picker shows the unavailable message',
        (tester) async {
      await vault.capture(kind: vaultManualKind);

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

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            Provider<AppDatabase>.value(value: db),
            Provider<VaultService>.value(value: vault),
            ChangeNotifierProvider<ActiveDatabase>.value(
                value: ActiveDatabase(db)),
            ChangeNotifierProvider<SessionProvider>.value(
                value: SessionProvider()..login('u1', 'owner', 'Dama')),
          ],
          child: MaterialApp.router(
            routerConfig: router,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Import Backup'));
      await tester.pumpAndSettle();

      expect(find.text('Importing is not available here'), findsOneWidget);
    });
  });
}
