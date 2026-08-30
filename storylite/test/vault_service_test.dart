import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:sqlite3/sqlite3.dart';

import 'package:storylite/core/database/database.dart';
import 'package:storylite/core/services/vault_service.dart';
import 'package:storylite/core/utils/ref_no.dart';

void main() {
  late Directory tempDir;
  late Directory vaultDir;
  late File dbFile;
  late AppDatabase db;
  late VaultService vault;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('vault_test');
    vaultDir = Directory('${tempDir.path}/vault');
    dbFile = File('${tempDir.path}/storylite.sqlite');

    final raw = sqlite3.open(dbFile.path);
    db = AppDatabase.forTesting(NativeDatabase.opened(raw));

    await db.into(db.store).insert(
          StoreCompanion.insert(id: 's1', name: 'Abebe Shop'),
        );
    await db.into(db.settings).insert(
          SettingsCompanion.insert(key: 'deviceId', value: '3'),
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

    vault = VaultService(db, vaultDir: vaultDir.path, databasePath: dbFile.path,
        createDatabase: () {
      final raw = sqlite3.open(dbFile.path);
      return AppDatabase.forTesting(NativeDatabase.opened(raw));
    });
  });

  tearDown(() async {
    await db.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('capture', () {
    test('stamps the copy and names it after the store', () async {
      final at = DateTime(2026, 8, 28, 9, 30, 15);
      final snapshot = await VaultService(db,
              vaultDir: vaultDir.path, databasePath: dbFile.path, clock: () => at)
          .capture(note: 'Before Stock Count', kind: vaultManualKind);

      expect(snapshot.fileName, 'abebe-shop-20260828-093015.storylite');
      expect(snapshot.storeName, 'Abebe Shop');
      expect(snapshot.deviceId, '3');
      expect(snapshot.appVersion, '0.0.1');
      expect(snapshot.schemaVersion, 11);
      expect(snapshot.kind, vaultManualKind);
      expect(snapshot.capturedAt, at);
      expect(snapshot.note, 'Before Stock Count');
      expect(await File('${vaultDir.path}/${snapshot.fileName}').exists(),
          isTrue);
    });

    test('the captured file is a complete copy of the database', () async {
      final snapshot = await vault.capture(kind: vaultManualKind);

      final copy = sqlite3.open('${vaultDir.path}/${snapshot.fileName}',
          mode: OpenMode.readOnly);
      final count =
          copy.select('SELECT COUNT(*) AS c FROM item').first['c'] as int;
      final storeName =
          copy.select('SELECT name FROM store LIMIT 1').first['name'] as String;
      copy.dispose();

      expect(count, 1);
      expect(storeName, 'Abebe Shop');
    });

    test('stamp collision suffix keeps files unique', () {
      final at = DateTime(2026, 8, 28, 9, 30, 15);
      final first = VaultService.mintFileName(
          slug: 'abebe-shop', at: at, taken: {});
      expect(first, 'abebe-shop-20260828-093015.storylite');

      final second = VaultService.mintFileName(
          slug: 'abebe-shop', at: at, taken: {first});
      expect(second, 'abebe-shop-20260828-093015-2.storylite');

      final third = VaultService.mintFileName(
          slug: 'abebe-shop', at: at, taken: {first, second});
      expect(third, 'abebe-shop-20260828-093015-3.storylite');
    });

    test('unnamed stores fall back to the app slug', () async {
      final bareFile = File('${tempDir.path}/bare.sqlite');
      final raw = sqlite3.open(bareFile.path);
      final bare = AppDatabase.forTesting(NativeDatabase.opened(raw));
      addTearDown(bare.close);

      final bareVault = VaultService(bare,
          vaultDir: vaultDir.path, databasePath: bareFile.path);
      final snapshot = await bareVault.capture(kind: vaultManualKind);

      expect(snapshot.fileName, startsWith('storylite-'));
      expect(snapshot.storeName, isNull);
      expect(snapshot.deviceId, isNull);
    });
  });

  group('listSnapshots', () {
    test('returns newest first with total size', () async {
      var tick = DateTime(2026, 8, 28, 9, 0, 0);
      final vaultA = VaultService(db,
          vaultDir: vaultDir.path,
          databasePath: dbFile.path,
          clock: () => tick);
      final older = await vaultA.capture(note: 'first', kind: vaultManualKind);
      tick = DateTime(2026, 8, 28, 10, 0, 0);
      final newer = await vaultA.capture(note: 'second', kind: vaultManualKind);

      final snapshots = await vault.listSnapshots();

      expect(snapshots.map((s) => s.fileName).toList(),
          [newer.fileName, older.fileName]);
      expect(snapshots.every((s) => s.sizeBytes > 0), isTrue);
    });

    test('unreadable files are listed with unknown metadata', () async {
      await vault.capture(kind: vaultManualKind);
      await File('${vaultDir.path}/garbage-20260101-000000.storylite')
          .writeAsBytes([0x00, 0x01, 0x02]);

      final snapshots = await vault.listSnapshots();

      final garbage = snapshots
          .firstWhere((s) => s.fileName.startsWith('garbage'));
      expect(garbage.storeName, isNull);
      expect(garbage.capturedAt, isNull);
      expect(garbage.sizeBytes, 3);
    });

    test('an empty vault lists nothing', () async {
      expect(await vault.listSnapshots(), isEmpty);
    });
  });

  group('restoreFrom', () {
    test('takes a safety snapshot, swaps the file, and rolls the data back',
        () async {
      final snapshot = await vault.capture(
          note: 'good state', kind: vaultManualKind);

      // Drift the live database forward after the snapshot was taken.
      await db.into(db.item).insert(
            ItemCompanion.insert(
              id: 'i2',
              name: 'Bread',
              unitId: 'u1',
              costPrice: 1000,
              sellingPrice: 1500,
            ),
          );

      final restored = await vault.restoreFrom(snapshot.fileName);

      // The live database is gone; the restored one holds the old content.
      final items = await (restored.select(restored.item)).get();
      expect(items.map((i) => i.name), ['Milk']);

      // The safety snapshot exists in the vault as an auto snapshot.
      final snapshots = await vault.listSnapshots();
      final safety = snapshots.firstWhere(
          (s) => s.note == 'Auto Snapshot — Before Restore');
      expect(safety.kind, vaultAutoKind);
      expect(snapshots.map((s) => s.fileName),
          contains(snapshot.fileName));

      await restored.close();
    });

    test('stale journal and WAL sidecars are removed before the swap',
        () async {
      final snapshot = await vault.capture(kind: vaultManualKind);
      File('${dbFile.path}-wal').writeAsBytesSync([1, 2, 3]);
      File('${dbFile.path}-shm').writeAsBytesSync([1, 2, 3]);
      File('${dbFile.path}-journal').writeAsBytesSync([1, 2, 3]);

      final restored = await vault.restoreFrom(snapshot.fileName);

      expect(File('${dbFile.path}-wal').existsSync(), isFalse);
      expect(File('${dbFile.path}-shm').existsSync(), isFalse);
      expect(File('${dbFile.path}-journal').existsSync(), isFalse);

      await restored.close();
    });

    test('refNos continue from the restored snapshot\'s device sequence',
        () async {
      // The snapshot was taken while device 3 had minted 42 sales.
      await db.into(db.deviceSequence).insert(
            DeviceSequenceCompanion.insert(
                deviceId: 3, entityType: 'sale', lastSequence: 42),
          );
      final snapshot = await vault.capture(kind: vaultManualKind);

      // After the snapshot, the device minted more refs.
      await (db.update(db.deviceSequence)
            ..where((ds) =>
                ds.deviceId.equals(3) & ds.entityType.equals('sale')))
          .write(const DeviceSequenceCompanion(lastSequence: drift.Value(50)));

      final restored = await vault.restoreFrom(snapshot.fileName);

      final refNo = await generateRefNo(restored, 3, 'sale');
      expect(refNo, 'SALE-3-43');

      await restored.close();
    });

    test('refuses snapshots whose schema differs from the running app',
        () async {
      // A pre-update auto snapshot: a v9 database with no stamp table.
      vaultDir.createSync(recursive: true);
      final oldSnapshot = File('${vaultDir.path}/old-20260101-000000.storylite');
      final raw = sqlite3.open(oldSnapshot.path);
      raw.execute('CREATE TABLE store (id TEXT PRIMARY KEY, name TEXT)');
      raw.execute('PRAGMA user_version = 9');
      raw.dispose();

      final beforeNames =
          (await vault.listSnapshots()).map((s) => s.fileName).toList();

      await expectLater(
        vault.restoreFrom(oldSnapshot.path.split('/').last),
        throwsA(isA<VaultException>()),
      );

      // Nothing changed: no safety snapshot, live database untouched.
      final afterNames =
          (await vault.listSnapshots()).map((s) => s.fileName).toList();
      expect(afterNames, beforeNames);
      final items = await (db.select(db.item)).get();
      expect(items.map((i) => i.name), ['Milk']);
    });

    test('restoring a snapshot that is not in the vault fails', () async {
      expect(
        () => vault.restoreFrom('missing-20260101-000000.storylite'),
        throwsA(isA<VaultException>()),
      );
    });
  });

  group('delete', () {
    test('removes the snapshot file and tolerates a missing one', () async {
      final snapshot = await vault.capture(kind: vaultManualKind);
      final path = '${vaultDir.path}/${snapshot.fileName}';
      expect(File(path).existsSync(), isTrue);

      await vault.delete(snapshot.fileName);
      expect(File(path).existsSync(), isFalse);

      // Deleting again is a no-op.
      await vault.delete(snapshot.fileName);
    });

    test('rejects path traversal', () {
      expectLater(
        vault.delete('../escape.storylite'),
        throwsA(isA<VaultException>()),
      );
      expectLater(
        vault.delete(r'sub\dir.storylite'),
        throwsA(isA<VaultException>()),
      );
    });
  });

  group('retention sweep', () {
    test('keeps the newest 20 auto snapshots and never touches manual ones',
        () async {
      var tick = DateTime(2026, 8, 28, 9, 0, 0);
      final vaultA = VaultService(db,
          vaultDir: vaultDir.path,
          databasePath: dbFile.path,
          clock: () => tick);

      // Two old manual snapshots.
      await vaultA.capture(note: 'manual 1', kind: vaultManualKind);
      tick = tick.add(const Duration(minutes: 1));
      await vaultA.capture(note: 'manual 2', kind: vaultManualKind);

      // 22 auto snapshots (safety snapshots included) — the sweep runs inside
      // every capture, so the vault never holds more than 20 autos.
      for (var i = 0; i < 22; i++) {
        tick = tick.add(const Duration(minutes: 1));
        await vaultA.capture(
          note: i == 10 ? 'Auto Snapshot — Before Import' : 'auto $i',
          kind: vaultAutoKind,
        );
      }

      final snapshots = await vault.listSnapshots();
      expect(snapshots, hasLength(22));
      expect(snapshots.where((s) => s.isAuto), hasLength(20));
      expect(snapshots.where((s) => s.isManual), hasLength(2));
      expect(
        snapshots.map((s) => s.note),
        isNot(contains(anyOf('auto 0', 'auto 1'))),
      );
      expect(snapshots.map((s) => s.note), contains('manual 1'));
      expect(snapshots.map((s) => s.note), contains('manual 2'));
      // The newest autos survive.
      expect(snapshots.map((s) => s.note), contains('auto 21'));
      expect(
        snapshots.map((s) => s.note),
        contains('Auto Snapshot — Before Import'),
      );
    });
  });
}
