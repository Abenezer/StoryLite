import 'dart:typed_data';

import 'package:drift/drift.dart';

import '../database/database.dart';
import 'vault_service.dart';

/// Web implementation of [VaultService]: the Data Vault is a native-only
/// feature (ADR-0014) — the web bundle is static files with no writable
/// filesystem for snapshot files to live in. Every operation is unsupported.
///
/// This stub exists so the web build compiles without `dart:io` or the
/// `sqlite3` FFI package; the vault nav item is already hidden on web
/// (`app_scaffold.dart`) and the startup hook no-ops.
class _VaultServiceWeb implements VaultService {
  _VaultServiceWeb(
    AppDatabase db, {
    String? vaultDir,
    String? databasePath,
    DateTime Function()? clock,
    AppDatabase Function()? createDatabase,
  });

  Never _unsupported() => throw UnsupportedError(
      'The Data Vault is not available on the web platform');

  @override
  Future<VaultSnapshot> capture({String? note, required String kind}) =>
      throw _unsupported();

  @override
  Future<List<VaultSnapshot>> listSnapshots() => throw _unsupported();

  @override
  Future<void> delete(String fileName) => throw _unsupported();

  @override
  Future<void> sweepRetention({int keepAuto = 20}) => throw _unsupported();

  @override
  Future<AppDatabase> restoreFrom(String fileName,
          {bool safetySnapshot = true}) =>
      throw _unsupported();

  @override
  Future<Uint8List> readSnapshotBytes(String fileName) => throw _unsupported();

  @override
  Future<VaultImportCheck> validateImport(String sourcePath) =>
      throw _unsupported();

  @override
  Future<VaultImportInspection> inspectImport(String sourcePath) =>
      throw _unsupported();

  @override
  Future<bool> verifyImportOwnerPin(String sourcePath, String pin) =>
      throw _unsupported();

  @override
  Future<AppDatabase> importAndRestore(String sourcePath,
          {String? originalFileName, int? newDeviceId}) =>
      throw _unsupported();
}

/// Creates the platform-appropriate [VaultService].
VaultService createVaultService(
  AppDatabase db, {
  String? vaultDir,
  String? databasePath,
  DateTime Function()? clock,
  AppDatabase Function()? createDatabase,
}) {
  return _VaultServiceWeb(
    db,
    vaultDir: vaultDir,
    databasePath: databasePath,
    clock: clock,
    createDatabase: createDatabase,
  );
}

/// No-op startup hook on web: there is no database file to snapshot, so the
/// pre-upgrade protection is moot (web is updated by redeploying static files,
/// ADR-0012/ADR-0014).
Future<VaultSnapshot?> snapshotBeforeUpdate({
  required int currentSchemaVersion,
  String? databasePath,
  String? vaultDir,
  String? appVersion,
  DateTime Function()? clock,
}) async {
  return null;
}