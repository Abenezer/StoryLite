import 'dart:typed_data';

import 'package:drift/drift.dart';
import 'package:intl/intl.dart';

import '../database/database.dart';
import 'vault_service_io.dart'
    if (dart.library.js_interop) 'vault_service_web.dart' as impl;

/// Snapshot kinds. Auto snapshots are created before risky operations and are
/// capped by the retention sweep; manual snapshots are never auto-deleted.
const vaultAutoKind = 'auto';
const vaultManualKind = 'manual';

/// One snapshot held in the vault, as read from its self-describing stamp.
/// A file that cannot be read as a StoryLite database still shows up (so the
/// owner can see and delete it), with unknown metadata.
class VaultSnapshot {
  final String fileName;
  final String? storeName;
  final String? deviceId;
  final String? appVersion;
  final int? schemaVersion;
  final String? kind;
  final DateTime? capturedAt;
  final String? note;
  final int sizeBytes;

  const VaultSnapshot({
    required this.fileName,
    required this.sizeBytes,
    this.storeName,
    this.deviceId,
    this.appVersion,
    this.schemaVersion,
    this.kind,
    this.capturedAt,
    this.note,
  });

  bool get isAuto => kind == vaultAutoKind;
  bool get isManual => kind == vaultManualKind;
}

/// Why a backup file cannot be imported.
enum VaultImportProblem {
  notSqlite,
  notOpenable,
  notStoryLite,
  newerSchema,
  olderSchema,
}

/// The outcome of the import validation gate.
class VaultImportCheck {
  final VaultImportProblem? problem;
  final int? fileSchemaVersion;

  const VaultImportCheck(this.problem, {this.fileSchemaVersion});

  bool get ok => problem == null;
}

/// The import gate plus a read-only peek at the incoming file: enough for the
/// confirmation and device-identity steps of Import (ADR-0016). Only meaningful
/// when [ok] — a failed gate carries nulls.
class VaultImportInspection {
  final VaultImportCheck check;
  final String? storeName;
  final int? userCount;
  final String? deviceId;

  /// Every device id present in the incoming data — the ids a renumber must
  /// avoid (per-device sequence rows are the authority on minted references).
  final List<int> takenDeviceIds;

  const VaultImportInspection({
    required this.check,
    this.storeName,
    this.userCount,
    this.deviceId,
    this.takenDeviceIds = const [],
  });

  bool get ok => check.ok;

  /// The simplest renumber suggestion: one more than every device id the file
  /// has ever seen (its own identity included).
  int get suggestedDeviceId {
    if (takenDeviceIds.isEmpty) return 1;
    return takenDeviceIds.reduce((a, b) => a > b ? a : b) + 1;
  }
}

/// A vault operation failed — the file is missing, not a StoryLite database,
/// or incompatible with the running app.
class VaultException implements Exception {
  final String message;
  const VaultException(this.message);

  @override
  String toString() => message;
}

/// Owns every vault file operation for the Data Vault (ADR-0014): capture,
/// listing, delete, retention, import validation, and restore. UI and business
/// services never touch vault paths or database files directly.
///
/// A snapshot is a complete copy of the SQLite database, stamped with an
/// `app_info` row at capture time so the file describes itself. No index
/// table exists anywhere — the vault directory is the index.
///
/// The vault is a **native-only** feature: snapshots are real files on a real
/// filesystem, so on web this resolves to a stub whose operations throw
/// [UnsupportedError] (and whose [snapshotBeforeUpdate] no-ops). The split —
/// `vault_service_io.dart` / `vault_service_web.dart` via conditional import —
/// keeps the web bundle free of `dart:io` and the `sqlite3` FFI package.
abstract interface class VaultService {
  factory VaultService(
    AppDatabase db, {
    String? vaultDir,
    String? databasePath,
    DateTime Function()? clock,
    AppDatabase Function()? createDatabase,
  }) =>
      impl.createVaultService(
        db,
        vaultDir: vaultDir,
        databasePath: databasePath,
        clock: clock,
        createDatabase: createDatabase,
      );

  /// Captures a snapshot of the live database, stamped and stored in the
  /// vault directory. See the native implementation for the full contract.
  Future<VaultSnapshot> capture({String? note, required String kind});

  /// Every snapshot in the vault, newest capture first.
  Future<List<VaultSnapshot>> listSnapshots();

  /// Deletes [fileName] from the vault.
  Future<void> delete(String fileName);

  /// Evicts the oldest auto snapshots beyond [keepAuto].
  Future<void> sweepRetention({int keepAuto = 20});

  /// Replaces the active database with [fileName]'s content, returning a
  /// fresh database bound to the restored file.
  Future<AppDatabase> restoreFrom(String fileName, {bool safetySnapshot = true});

  /// The raw bytes of [fileName]'s snapshot, for export as a backup file.
  Future<Uint8List> readSnapshotBytes(String fileName);

  /// Validates [sourcePath] as an importable backup file, **before any
  /// change**.
  Future<VaultImportCheck> validateImport(String sourcePath);

  /// The import gate plus a read-only peek at the incoming file — store name,
  /// user count, device identity, and the ids a renumber must avoid. Used by
  /// both Import doors for their confirmation and device-identity steps.
  Future<VaultImportInspection> inspectImport(String sourcePath);

  /// Whether [pin] is the owner PIN of the incoming file — the credential at
  /// the onboarding door (ADR-0015), verified against the file's own user
  /// table, read-only, before any change.
  Future<bool> verifyImportOwnerPin(String sourcePath, String pin);

  /// The full import flow: validate, snapshot the current state, capture the
  /// file into the vault, and restore from it. When [newDeviceId] is given the
  /// incoming device identity is renumbered before adoption (ADR-0016): the id
  /// must be unused in the incoming data, the sequence restarts from 1 under
  /// it, and history keeps the old identity.
  Future<AppDatabase> importAndRestore(
    String sourcePath, {
    String? originalFileName,
    int? newDeviceId,
  });

  // --- Pure helpers, shared with the native implementation ---

  /// Filesystem slug of the store name; `storylite` when unnamed.
  static String storeSlug(String? storeName) {
    final slug = (storeName ?? '')
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    return slug.isEmpty ? 'storylite' : slug;
  }

  /// `{slug}-{yyyyMMdd-HHmmss}[-n].storylite`, minted so a capture never
  /// collides with an existing vault file.
  static String mintFileName({
    required String slug,
    required DateTime at,
    required Set<String> taken,
  }) {
    final base =
        '$slug-${DateFormat('yyyyMMdd-HHmmss').format(at)}';
    var name = '$base.storylite';
    var n = 2;
    while (taken.contains(name)) {
      name = '$base-${n++}.storylite';
    }
    return name;
  }

  /// Human-readable refusal for each validation problem.
  static String importMessage(VaultImportProblem problem) {
    switch (problem) {
      case VaultImportProblem.notSqlite:
      case VaultImportProblem.notOpenable:
        return 'This file is not a valid backup file';
      case VaultImportProblem.notStoryLite:
        return 'This file is not a StoryLite backup';
      case VaultImportProblem.newerSchema:
        return 'This backup was created by a newer version of StoryLite. '
            'Please update the application first.';
      case VaultImportProblem.olderSchema:
        return 'This backup was created by an older version of StoryLite '
            'and cannot be opened here.';
    }
  }

  // --- Startup hook ---

  /// Captures "Auto Snapshot — Before Update" when the database on disk is
  /// older than [currentSchemaVersion]. Native-only: on web there is no
  /// database file to snapshot, so this returns null. See the native
  /// implementation for the full contract.
  static Future<VaultSnapshot?> snapshotBeforeUpdate({
    required int currentSchemaVersion,
    String? databasePath,
    String? vaultDir,
    String? appVersion,
    DateTime Function()? clock,
  }) {
    return impl.snapshotBeforeUpdate(
      currentSchemaVersion: currentSchemaVersion,
      databasePath: databasePath,
      vaultDir: vaultDir,
      appVersion: appVersion,
      clock: clock,
    );
  }
}