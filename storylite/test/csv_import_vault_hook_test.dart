import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:sqlite3/sqlite3.dart';

import 'package:storylite/core/database/database.dart';
import 'package:storylite/core/services/vault_service.dart';
import 'package:storylite/features/items/application/csv_import_service.dart';

/// A spy vault that counts captures without touching the filesystem, so the
/// CSV-import hook can be asserted on an in-memory database.
class _SpyVault implements VaultService {
  int captures = 0;
  String? lastNote;
  String? lastKind;

  _SpyVault(AppDatabase db);

  @override
  Future<VaultSnapshot> capture({String? note, required String kind}) async {
    captures++;
    lastNote = note;
    lastKind = kind;
    return const VaultSnapshot(fileName: 'spy.storylite', sizeBytes: 0);
  }

  @override
  Future<void> delete(String fileName) => throw UnimplementedError();

  @override
  Future<AppDatabase> importAndRestore(
    String sourcePath, {
    String? originalFileName,
    int? newDeviceId,
  }) =>
      throw UnimplementedError();

  @override
  Future<VaultImportInspection> inspectImport(String sourcePath) =>
      throw UnimplementedError();

  @override
  Future<bool> verifyImportOwnerPin(String sourcePath, String pin) =>
      throw UnimplementedError();

  @override
  Future<List<VaultSnapshot>> listSnapshots() => throw UnimplementedError();

  @override
  Future<Uint8List> readSnapshotBytes(String fileName) =>
      throw UnimplementedError();

  @override
  Future<AppDatabase> restoreFrom(String fileName,
          {bool safetySnapshot = true}) =>
      throw UnimplementedError();

  @override
  Future<void> sweepRetention({int keepAuto = 20}) => throw UnimplementedError();

  @override
  Future<VaultImportCheck> validateImport(String sourcePath) =>
      throw UnimplementedError();
}

void main() {
  test('CSV item import captures an auto snapshot before committing',
      () async {
    final raw = sqlite3.openInMemory();
    final db = AppDatabase.forTesting(NativeDatabase.opened(raw));
    addTearDown(db.close);

    final spy = _SpyVault(db);
    final service = CsvImportService(db, vaultService: spy);
    final plan = await service.buildPlan(const []);

    await service.commit(plan, createdBy: 'u1');

    expect(spy.captures, 1);
    expect(spy.lastKind, vaultAutoKind);
    expect(spy.lastNote, 'Auto Snapshot — Before Item Import');
  });

  test('without a vault service the import commits unchanged', () async {
    final raw = sqlite3.openInMemory();
    final db = AppDatabase.forTesting(NativeDatabase.opened(raw));
    addTearDown(db.close);

    final service = CsvImportService(db);
    final plan = await service.buildPlan(const []);

    final summary = await service.commit(plan, createdBy: 'u1');
    expect(summary.total, 0);
  });
}
