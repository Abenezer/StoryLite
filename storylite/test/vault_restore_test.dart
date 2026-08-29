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

void main() {
  late Directory tempDir;
  late Directory vaultDir;
  late File dbFile;
  late AppDatabase db;
  late ActiveDatabase active;
  late SessionProvider session;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('vault_restore_test');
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
    await db.into(db.unit).insert(
          UnitCompanion.insert(id: 'u1', name: 'Piece', symbol: 'pcs'),
        );
    await db.into(db.item).insert(
          ItemCompanion.insert(
            id: 'i1',
            name: 'Milk',
            unitId: 'u1',
            costPrice: 4000,
            sellingPrice: 5000,
          ),
        );

    active = ActiveDatabase(db);
    session = SessionProvider();
    session.login('u1', 'owner', 'Dama');
  });

  tearDown(() async {
    // The restored database (if any) replaces `db` in the holder; the restore
    // already closed the old instance.
    await active.db.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  VaultService vault() => VaultService(
        db,
        vaultDir: vaultDir.path,
        databasePath: dbFile.path,
        createDatabase: () {
          final raw = sqlite3.open(dbFile.path);
          return AppDatabase.forTesting(NativeDatabase.opened(raw));
        },
      );

  Future<Widget> buildHarness(VaultSnapshot snapshot) async {
    final vaultService = vault();
    final router = GoRouter(
      initialLocation: '/details',
      routes: [
        GoRoute(
          path: '/details',
          builder: (context, state) => Scaffold(
            body: BackupDetailsScreen(snapshot: snapshot),
          ),
        ),
        GoRoute(
          path: '/login',
          builder: (context, state) => const Scaffold(
            body: Text('login-body'),
          ),
        ),
      ],
    );

    return MultiProvider(
      providers: [
        Provider<AppDatabase>.value(value: db),
        Provider<VaultService>.value(value: vaultService),
        ChangeNotifierProvider<ActiveDatabase>.value(value: active),
        ChangeNotifierProvider<SessionProvider>.value(value: session),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
  }

  testWidgets('restoring rolls data back, takes a safety snapshot, and forces '
      'a fresh login', (tester) async {
    final snap = await vault().capture(
      note: 'good state',
      kind: vaultManualKind,
    );

    // Drift the live data forward after the snapshot.
    await db.into(db.item).insert(
          ItemCompanion.insert(
            id: 'i2',
            name: 'Bread',
            unitId: 'u1',
            costPrice: 1000,
            sellingPrice: 1500,
          ),
        );

    await tester.pumpWidget(await buildHarness(snap));
    await tester.pumpAndSettle();

    // The note is shown as the card title and in the Note row.
    expect(find.text('good state'), findsNWidgets(2));
    expect(find.text('Business'), findsOneWidget);
    expect(find.text('Abebe Shop'), findsOneWidget);

    await tester.tap(find.text('Restore'));
    await tester.pumpAndSettle();

    // The confirm dialog explains the replacement and the safety snapshot.
    expect(find.text('Restore this backup?'), findsOneWidget);
    expect(find.textContaining('Current data will be replaced'),
        findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Restore').last);
    await tester.pumpAndSettle();

    // Forced fresh login after the swap.
    expect(find.text('login-body'), findsOneWidget);
    expect(session.isLoggedIn, isFalse);

    // The holder now serves the restored database: Bread is gone.
    final restoredDb = active.db;
    final items = await (restoredDb.select(restoredDb.item)).get();
    expect(items.map((i) => i.name), ['Milk']);

    // The safety snapshot was captured into the vault before the swap.
    final snapshots = await vault().listSnapshots();
    expect(
      snapshots.map((s) => s.note),
      contains('Auto Snapshot — Before Restore'),
    );
  });

  testWidgets('cancelling the restore confirm leaves everything untouched',
      (tester) async {
    final snap = await vault().capture(
      note: 'good state',
      kind: vaultManualKind,
    );
    await db.into(db.item).insert(
          ItemCompanion.insert(
            id: 'i2',
            name: 'Bread',
            unitId: 'u1',
            costPrice: 1000,
            sellingPrice: 1500,
          ),
        );

    await tester.pumpWidget(await buildHarness(snap));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Restore'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(find.text('Bread'), findsNothing); // still on details screen
    expect(session.isLoggedIn, isTrue);
    expect(active.db, same(db));

    final snapshots = await vault().listSnapshots();
    expect(snapshots, hasLength(1)); // no safety snapshot was taken
  });
}
