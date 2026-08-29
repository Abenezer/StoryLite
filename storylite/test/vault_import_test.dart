import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:sqlite3/sqlite3.dart';

import 'package:storylite/core/database/database.dart';
import 'package:storylite/core/services/auth_service.dart';
import 'package:storylite/core/services/vault_service.dart';
import 'package:storylite/core/utils/ref_no.dart';

/// The import validation gate and the startup pre-update hook: everything
/// that reads database files the live app did not create.
void main() {
  late Directory tempDir;
  late Directory vaultDir;
  late File dbFile;
  late AppDatabase db;
  late VaultService vault;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('vault_import_test');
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

  group('import validation gate', () {
    test('corrupt bytes are refused as not SQLite', () async {
      final file = File('${tempDir.path}/corrupt.storylite')
        ..writeAsBytesSync([0, 1, 2, 3, 4, 5]);

      final check = await vault.validateImport(file.path);

      expect(check.ok, isFalse);
      expect(check.problem, VaultImportProblem.notSqlite);
    });

    test('a foreign SQLite database is refused as not StoryLite', () async {
      final file = File('${tempDir.path}/foreign.storylite');
      final raw = sqlite3.open(file.path);
      raw.execute('CREATE TABLE notes (id INTEGER PRIMARY KEY, body TEXT)');
      raw.execute("INSERT INTO notes (body) VALUES ('hello')");
      raw.dispose();

      final check = await vault.validateImport(file.path);

      expect(check.ok, isFalse);
      expect(check.problem, VaultImportProblem.notStoryLite);
    });

    test('an older-schema StoryLite database is refused with the older message',
        () async {
      final file = File('${tempDir.path}/old.storylite');
      final raw = sqlite3.open(file.path);
      raw.execute('CREATE TABLE app_info (id INTEGER PRIMARY KEY)');
      raw.execute('CREATE TABLE store (id TEXT PRIMARY KEY, name TEXT)');
      raw.execute('PRAGMA user_version = 9');
      raw.dispose();

      final check = await vault.validateImport(file.path);

      expect(check.ok, isFalse);
      expect(check.problem, VaultImportProblem.olderSchema);
      expect(check.fileSchemaVersion, 9);
      expect(VaultService.importMessage(check.problem!),
          contains('older version'));
    });

    test('a newer-schema StoryLite database is refused with the newer message',
        () async {
      final file = File('${tempDir.path}/new.storylite');
      final raw = sqlite3.open(file.path);
      raw.execute('CREATE TABLE app_info (id INTEGER PRIMARY KEY)');
      raw.execute('CREATE TABLE store (id TEXT PRIMARY KEY, name TEXT)');
      raw.execute('PRAGMA user_version = 11');
      raw.dispose();

      final check = await vault.validateImport(file.path);

      expect(check.ok, isFalse);
      expect(check.problem, VaultImportProblem.newerSchema);
      expect(VaultService.importMessage(check.problem!),
          contains('update the application'));
    });

    test('a snapshot from this very vault validates clean', () async {
      final snapshot = await vault.capture(kind: vaultManualKind);

      final check = await vault
          .validateImport('${vaultDir.path}/${snapshot.fileName}');

      expect(check.ok, isTrue);
      expect(check.fileSchemaVersion, 10);
    });
  });

  group('importAndRestore', () {
    test('zero side effects when validation fails', () async {
      final before = await vault.listSnapshots();
      final itemsBefore = await (db.select(db.item)).get();

      final file = File('${tempDir.path}/corrupt.storylite')
        ..writeAsBytesSync([9, 9, 9]);

      await expectLater(
        vault.importAndRestore(file.path, originalFileName: 'corrupt.storylite'),
        throwsA(isA<VaultException>()),
      );

      expect(await vault.listSnapshots(), before);
      expect(await (db.select(db.item)).get(), itemsBefore);
      // Not even a safety snapshot was taken.
      expect(before.where((s) => s.note == 'Auto Snapshot — Before Import'),
          isEmpty);
    });

    test('a valid file enters the vault as a manual snapshot and becomes the '
        'active database', () async {
      // A snapshot captured on "another device" (a second vault on the same
      // store schema).
      final otherVaultDir = Directory('${tempDir.path}/other-vault');
      final otherDbFile = File('${tempDir.path}/other.sqlite');
      final otherRaw = sqlite3.open(otherDbFile.path);
      final otherDb = AppDatabase.forTesting(NativeDatabase.opened(otherRaw));
      addTearDown(otherDb.close);
      await otherDb.into(otherDb.store).insert(
            StoreCompanion.insert(id: 's2', name: 'Bonta Shop'),
          );
      await otherDb.into(otherDb.settings).insert(
            SettingsCompanion.insert(key: 'deviceId', value: '7'),
          );
      await otherDb.into(otherDb.unit).insert(
            UnitCompanion.insert(id: 'u1', name: 'Piece', symbol: 'pcs'),
          );
      await otherDb.into(otherDb.item).insert(
            ItemCompanion.insert(
              id: 'x1',
              name: 'Soap',
              unitId: 'u1',
              costPrice: 1000,
              sellingPrice: 2000,
            ),
          );
      final otherVault = VaultService(otherDb,
          vaultDir: otherVaultDir.path, databasePath: otherDbFile.path);
      final backup = await otherVault.capture(kind: vaultManualKind);
      final backupPath = '${otherVaultDir.path}/${backup.fileName}';

      // Import it here.
      final newDb = await vault.importAndRestore(backupPath,
          originalFileName: backup.fileName);

      // The active database now holds the imported store and items.
      final store = await (newDb.select(newDb.store)).getSingle();
      expect(store.name, 'Bonta Shop');
      final items = await (newDb.select(newDb.item)).get();
      expect(items.map((i) => i.name), ['Soap']);

      // The imported file entered the vault as a manual snapshot naming its
      // origin, and a single safety snapshot protects the previous state —
      // the restore must not take a second one.
      final snapshots = await vault.listSnapshots();
      expect(snapshots, hasLength(2));
      final imported = snapshots
          .firstWhere((s) => s.note!.startsWith('Imported from'));
      expect(imported.isManual, isTrue);
      expect(imported.storeName, 'Bonta Shop');
      expect(imported.deviceId, '7');
      expect(
        snapshots.map((s) => s.note),
        contains('Auto Snapshot — Before Import'),
      );
      expect(
        snapshots.map((s) => s.note),
        isNot(contains('Auto Snapshot — Before Restore')),
      );

      await newDb.close();
    });
  });

  group('readSnapshotBytes', () {
    test('returns the snapshot file\'s bytes', () async {
      final snapshot = await vault.capture(kind: vaultManualKind);

      final bytes =
          await vault.readSnapshotBytes(snapshot.fileName);
      final onDisk =
          File('${vaultDir.path}/${snapshot.fileName}').readAsBytesSync();

      expect(bytes, onDisk);
    });

    test('fails for a snapshot that is not in the vault', () {
      expectLater(
        vault.readSnapshotBytes('nope-20260101-000000.storylite'),
        throwsA(isA<VaultException>()),
      );
    });
  });

  /// Builds a snapshot on a separate database ("another device") that carries
  /// [deviceId], an owner and an operator, and one item. Returns the file path.
  Future<String> buildOtherSnapshot({
    required int deviceId,
    required String storeName,
    String? ownerPin,
    int saleSequence = 42,
  }) async {
    final otherVaultDir = Directory('${tempDir.path}/other-vault-$deviceId');
    final otherDbFile = File('${tempDir.path}/other-$deviceId.sqlite');
    final otherRaw = sqlite3.open(otherDbFile.path);
    final otherDb = AppDatabase.forTesting(NativeDatabase.opened(otherRaw));
    addTearDown(otherDb.close);
    await otherDb.into(otherDb.store).insert(
          StoreCompanion.insert(id: 's$deviceId', name: storeName),
        );
    await otherDb.into(otherDb.settings).insert(
          SettingsCompanion.insert(key: 'deviceId', value: '$deviceId'),
        );
    if (ownerPin != null) {
      await AuthService(otherDb).createUser(
        name: 'Owner',
        pin: ownerPin,
        role: 'owner',
      );
    }
    await AuthService(otherDb).createUser(
      name: 'Kas',
      pin: '2222',
      role: 'operator',
    );
    await otherDb.into(otherDb.unit).insert(
          UnitCompanion.insert(id: 'u1', name: 'Piece', symbol: 'pcs'),
        );
    await otherDb.into(otherDb.item).insert(
          ItemCompanion.insert(
            id: 'x1',
            name: 'Soap',
            unitId: 'u1',
            costPrice: 1000,
            sellingPrice: 2000,
          ),
        );
    await otherDb.into(otherDb.deviceSequence).insert(
          DeviceSequenceCompanion.insert(
              deviceId: deviceId, entityType: 'sale', lastSequence: saleSequence),
        );
    final otherVault = VaultService(otherDb,
        vaultDir: otherVaultDir.path, databasePath: otherDbFile.path);
    final backup = await otherVault.capture(kind: vaultManualKind);
    return '${otherVaultDir.path}/${backup.fileName}';
  }

  group('inspectImport', () {
    test('peeks at the incoming store, users, and device identity', () async {
      final backupPath = await buildOtherSnapshot(
        deviceId: 7,
        storeName: 'Bonta Shop',
        ownerPin: '1234',
      );

      final inspection = await vault.inspectImport(backupPath);

      expect(inspection.ok, isTrue);
      expect(inspection.storeName, 'Bonta Shop');
      expect(inspection.userCount, 2);
      expect(inspection.deviceId, '7');
      // max id + 1: device 7 is the only id the file has ever seen.
      expect(inspection.suggestedDeviceId, 8);
      expect(inspection.takenDeviceIds, [7]);
    });

    test('suggested id accounts for every device in the sequences', () async {
      final backupPath = await buildOtherSnapshot(
        deviceId: 7,
        storeName: 'Bonta Shop',
      );
      final raw = sqlite3.open(backupPath);
      raw.execute('INSERT INTO device_sequence '
          '(device_id, entity_type, last_sequence) VALUES (3, \'sale\', 9)');
      raw.dispose();

      final inspection = await vault.inspectImport(backupPath);

      expect(inspection.suggestedDeviceId, 8);
      expect(inspection.takenDeviceIds, [3, 7]);
    });

    test('an invalid file carries the gate problem and no peek data', () async {
      final file = File('${tempDir.path}/corrupt.storylite')
        ..writeAsBytesSync([0, 1, 2]);

      final inspection = await vault.inspectImport(file.path);

      expect(inspection.ok, isFalse);
      expect(inspection.check.problem, VaultImportProblem.notSqlite);
      expect(inspection.storeName, isNull);
      expect(inspection.userCount, isNull);
      expect(inspection.suggestedDeviceId, isNull);
      expect(inspection.takenDeviceIds, isEmpty);
    });
  });

  group('verifyImportOwnerPin', () {
    test('accepts the file\'s owner PIN and refuses wrong ones', () async {
      final backupPath = await buildOtherSnapshot(
        deviceId: 7,
        storeName: 'Bonta Shop',
        ownerPin: '1234',
      );

      expect(await vault.verifyImportOwnerPin(backupPath, '1234'), isTrue);
      expect(await vault.verifyImportOwnerPin(backupPath, '9999'), isFalse);
      expect(await vault.verifyImportOwnerPin(backupPath, ''), isFalse);
    });

    test('refuses a file with no owner and an invalid file', () async {
      final noOwnerPath = await buildOtherSnapshot(
        deviceId: 7,
        storeName: 'Bonta Shop',
      );
      expect(await vault.verifyImportOwnerPin(noOwnerPath, '1234'), isFalse);

      final corrupt = File('${tempDir.path}/corrupt.storylite')
        ..writeAsBytesSync([0, 1, 2]);
      expect(await vault.verifyImportOwnerPin(corrupt.path, '1234'), isFalse);
    });
  });

  group('importAndRestore (device renumber, ADR-0016)', () {
    test('adopts a renumbered identity and mints refs from 1 under it',
        () async {
      final backupPath = await buildOtherSnapshot(
        deviceId: 7,
        storeName: 'Bonta Shop',
        ownerPin: '1234',
      );

      final newDb = await vault.importAndRestore(backupPath,
          originalFileName: 'bonta.storylite', newDeviceId: 8);

      // settings.deviceId moved to the new identity; the old sequence row and
      // the minted history are untouched.
      final setting = await (newDb.select(newDb.settings)
            ..where((s) => s.key.equals('deviceId')))
          .getSingle();
      expect(setting.value, '8');
      final oldRow = await (newDb.select(newDb.deviceSequence)
            ..where((ds) =>
                ds.deviceId.equals(7) & ds.entityType.equals('sale')))
          .getSingleOrNull();
      expect(oldRow!.lastSequence, 42);

      // The new identity mints afresh from 1.
      expect(await generateRefNo(newDb, 8, 'sale'), 'SALE-8-1');

      // The imported snapshot in the vault shows the new identity.
      final snapshots = await vault.listSnapshots();
      final imported = snapshots
          .firstWhere((s) => s.note!.startsWith('Imported from'));
      expect(imported.deviceId, '8');

      await newDb.close();
    });

    test('refuses a taken device id with zero side effects', () async {
      final backupPath = await buildOtherSnapshot(
        deviceId: 7,
        storeName: 'Bonta Shop',
      );
      final before = await vault.listSnapshots();

      await expectLater(
        vault.importAndRestore(backupPath,
            originalFileName: 'bonta.storylite', newDeviceId: 7),
        throwsA(isA<VaultException>()),
      );

      // Nothing changed: no safety snapshot, live database untouched.
      expect(await vault.listSnapshots(), before);
      expect(before.where((s) => s.note == 'Auto Snapshot — Before Import'),
          isEmpty);
    });

    test('adopting the identity wholesale still works without a renumber',
        () async {
      final backupPath = await buildOtherSnapshot(
        deviceId: 7,
        storeName: 'Bonta Shop',
        ownerPin: '1234',
      );

      final newDb = await vault.importAndRestore(backupPath,
          originalFileName: 'bonta.storylite');

      final setting = await (newDb.select(newDb.settings)
            ..where((s) => s.key.equals('deviceId')))
          .getSingle();
      expect(setting.value, '7');
      expect(await generateRefNo(newDb, 7, 'sale'), 'SALE-7-43');

      await newDb.close();
    });
  });

  group('snapshotBeforeUpdate (startup hook)', () {
    test('an older-schema database is snapshotted before the upgrade',
        () async {
      final oldFile = File('${tempDir.path}/upgrade.sqlite');
      final raw = sqlite3.open(oldFile.path);
      raw.execute('CREATE TABLE store (id TEXT PRIMARY KEY, name TEXT)');
      raw.execute("INSERT INTO store VALUES ('s1', 'Abebe Shop')");
      raw.execute('PRAGMA user_version = 9');
      raw.dispose();

      final snapshot = await VaultService.snapshotBeforeUpdate(
        currentSchemaVersion: 10,
        databasePath: oldFile.path,
        vaultDir: vaultDir.path,
        appVersion: '0.0.1',
        clock: () => DateTime(2026, 8, 28, 9, 0, 0),
      );

      expect(snapshot, isNotNull);
      expect(snapshot!.note, 'Auto Snapshot — Before Update');
      expect(snapshot.kind, vaultAutoKind);
      expect(snapshot.schemaVersion, 9);
      expect(snapshot.storeName, 'Abebe Shop');
      expect(snapshot.fileName, 'abebe-shop-20260828-090000.storylite');
      expect(
        File('${vaultDir.path}/${snapshot.fileName}').existsSync(),
        isTrue,
      );
      // The live database itself is untouched — drift migrates it later.
      final stillOld = sqlite3.open(oldFile.path);
      expect(
        stillOld.select('PRAGMA user_version').first['user_version'],
        9,
      );
      stillOld.dispose();
    });

    test('a v9 database without the stamp table still snapshots, unstampable',
        () async {
      final oldFile = File('${tempDir.path}/pre10.sqlite');
      final raw = sqlite3.open(oldFile.path);
      raw.execute('CREATE TABLE store (id TEXT PRIMARY KEY, name TEXT)');
      raw.execute('PRAGMA user_version = 9');
      raw.dispose();

      final snapshot = await VaultService.snapshotBeforeUpdate(
        currentSchemaVersion: 10,
        databasePath: oldFile.path,
        vaultDir: vaultDir.path,
      );

      expect(snapshot, isNotNull);
      final listed = await VaultService(db,
              vaultDir: vaultDir.path, databasePath: dbFile.path)
          .listSnapshots();
      final entry =
          listed.firstWhere((s) => s.fileName == snapshot!.fileName);
      expect(entry.kind, isNull); // no stamp table to carry it
    });

    test('a matching-schema database is not snapshotted', () async {
      final current = File('${tempDir.path}/current.sqlite');
      final raw = sqlite3.open(current.path);
      raw.execute('CREATE TABLE store (id TEXT PRIMARY KEY, name TEXT)');
      raw.execute('PRAGMA user_version = 10');
      raw.dispose();

      final snapshot = await VaultService.snapshotBeforeUpdate(
        currentSchemaVersion: 10,
        databasePath: current.path,
        vaultDir: vaultDir.path,
      );

      expect(snapshot, isNull);
      expect(vaultDir.existsSync(), isFalse);
    });

    test('a missing database file is not snapshotted', () async {
      final snapshot = await VaultService.snapshotBeforeUpdate(
        currentSchemaVersion: 10,
        databasePath: '${tempDir.path}/ghost.sqlite',
        vaultDir: vaultDir.path,
      );

      expect(snapshot, isNull);
    });
  });
}
