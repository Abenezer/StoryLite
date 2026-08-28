import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

import '../database/database.dart';
import '../utils/app_info.dart';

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

  const VaultImportCheck._(this.problem, {this.fileSchemaVersion});

  bool get ok => problem == null;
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
/// All filesystem work is synchronous so the service completes within
/// microtasks wherever the database itself does — widget tests (fake async)
/// then exercise it exactly like production.
class VaultService {
  final AppDatabase _db;
  final String? _vaultDirOverride;
  final String? _databasePathOverride;
  final DateTime Function() _clock;
  final AppDatabase Function() _createDatabase;

  VaultService(
    this._db, {
    String? vaultDir,
    String? databasePath,
    DateTime Function()? clock,
    AppDatabase Function()? createDatabase,
  })  : _vaultDirOverride = vaultDir,
        _databasePathOverride = databasePath,
        _clock = clock ?? DateTime.now,
        _createDatabase = createDatabase ?? AppDatabase.new;

  // --- Paths ---

  /// The vault directory, outside the database. Overridable for tests; on web
  /// this throws, which is fine — the vault UI is native-only (ADR-0014).
  Future<Directory> vaultDirectory() async {
    if (_vaultDirOverride != null) return Directory(_vaultDirOverride);
    final docs = await getApplicationDocumentsDirectory();
    return Directory(p.join(docs.path, 'vault'));
  }

  /// The live database file this device runs on.
  Future<String> databasePath() async {
    if (_databasePathOverride != null) return _databasePathOverride;
    final docs = await getApplicationDocumentsDirectory();
    return p.join(docs.path, 'storylite.sqlite');
  }

  // --- Capture ---

  /// Stamps the live database, then copies it into the vault as a consistent,
  /// self-describing snapshot file.
  ///
  /// All filesystem work here is synchronous: the service must complete
  /// within microtasks so widget tests (fake async) exercise it the same way
  /// production does.
  Future<VaultSnapshot> capture({String? note, required String kind}) async {
    final dir = await vaultDirectory();
    dir.createSync(recursive: true);

    final stampedAt = _clock();
    await _stampLiveDatabase(note: note, kind: kind, at: stampedAt);

    final tmpPath = p.join(dir.path, '.capture-tmp.storylite');
    final tmp = File(tmpPath);
    if (tmp.existsSync()) tmp.deleteSync();

    // VACUUM INTO writes a consistent copy from the live connection — WAL
    // content included — and requires the target not to exist.
    await _db.customStatement(
        "VACUUM INTO '${tmpPath.replaceAll("'", "''")}'");

    final stamp = _readStamp(tmpPath);
    final taken = dir
        .listSync()
        .whereType<File>()
        .map((f) => p.basename(f.path))
        .toSet();
    final fileName = mintFileName(
      slug: storeSlug(stamp['storeName'] as String?),
      at: stampedAt,
      taken: taken,
    );

    final target = File(p.join(dir.path, fileName));
    tmp.renameSync(target.path);

    await sweepRetention();

    return _snapshotFor(target, stamp);
  }

  /// Writes the `app_info` stamp describing this capture into the live
  /// database, immediately before the copy is taken. The row travels into
  /// every snapshot file, and after a restore names the snapshot the state
  /// came from.
  Future<void> _stampLiveDatabase({
    String? note,
    required String kind,
    required DateTime at,
  }) async {
    final store =
        await (_db.select(_db.store)..limit(1)).getSingleOrNull();
    final deviceRow = await (_db.select(_db.settings)
          ..where((s) => s.key.equals('deviceId')))
        .getSingleOrNull();

    final companion = SnapshotStampCompanion.insert(
      id: const Value(1),
      storeName: Value(store?.name),
      deviceId: Value(deviceRow?.value),
      appVersion: Value(AppInfo.version),
      schemaVersion: Value(_db.schemaVersion),
      kind: Value(kind),
      capturedAt: Value(at),
      note: Value(note),
    );

    final existing = await (_db.select(_db.snapshotStamp)
          ..where((a) => a.id.equals(1)))
        .getSingleOrNull();
    if (existing == null) {
      await _db.into(_db.snapshotStamp).insert(companion);
    } else {
      await (_db.update(_db.snapshotStamp)..where((a) => a.id.equals(1)))
          .write(companion);
    }
  }

  // --- Listing ---

  /// Every snapshot in the vault, newest capture first. Unreadable files are
  /// included with unknown metadata so they stay visible and deletable.
  Future<List<VaultSnapshot>> listSnapshots() async {
    final dir = await vaultDirectory();
    if (!dir.existsSync()) return [];

    final files = dir
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.storylite'))
        .toList()
      ..sort((a, b) => a.path.compareTo(b.path));

    final snapshots = files.map(_snapshotFromFile).toList()
      ..sort((a, b) {
        final aAt = a.capturedAt;
        final bAt = b.capturedAt;
        if (aAt == null && bAt == null) return b.fileName.compareTo(a.fileName);
        if (aAt == null) return 1;
        if (bAt == null) return -1;
        final byTime = bAt.compareTo(aAt);
        if (byTime != 0) return byTime;
        return b.fileName.compareTo(a.fileName);
      });
    return snapshots;
  }

  VaultSnapshot _snapshotFromFile(File file) {
    try {
      return _snapshotFor(file, _readStamp(file.path));
    } catch (_) {
      return VaultSnapshot(
        fileName: p.basename(file.path),
        sizeBytes: file.lengthSync(),
      );
    }
  }

  VaultSnapshot _snapshotFor(File file, Map<String, Object?> stamp) {
    return VaultSnapshot(
      fileName: p.basename(file.path),
      sizeBytes: file.lengthSync(),
      storeName: stamp['storeName'] as String?,
      deviceId: stamp['deviceId'] as String?,
      appVersion: stamp['appVersion'] as String?,
      schemaVersion: stamp['schemaVersion'] as int?,
      kind: stamp['kind'] as String?,
      capturedAt: stamp['capturedAt'] as DateTime?,
      note: stamp['note'] as String?,
    );
  }

  // --- Naming ---

  /// Filesystem slug of the store name; `storylite` when unnamed.
  static String storeSlug(String? storeName) {
    final slug = (storeName ?? '')
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    return slug.isEmpty ? 'storylite' : slug;
  }

  // --- Delete and retention ---

  /// Deletes [fileName] from the vault. Deleting a name that is not present
  /// is a no-op.
  Future<void> delete(String fileName) async {
    _guardFileName(fileName);
    final dir = await vaultDirectory();
    final file = File(p.join(dir.path, fileName));
    if (file.existsSync()) file.deleteSync();
  }

  /// Evicts the oldest auto snapshots beyond [keepAuto]. Manual snapshots are
  /// never auto-deleted. Runs after every capture; safety snapshots count as
  /// auto.
  Future<void> sweepRetention({int keepAuto = 20}) async {
    final snapshots = await listSnapshots();
    final autos = snapshots.where((s) => s.isAuto).toList();
    for (final s in autos.skip(keepAuto)) {
      await delete(s.fileName);
    }
  }

  void _guardFileName(String fileName) {
    if (fileName.isEmpty ||
        fileName.contains('/') ||
        fileName.contains(r'\')) {
      throw VaultException('Invalid snapshot name "$fileName"');
    }
  }

  // --- Restore ---
  /// Replaces the active database with [fileName]'s content: the snapshot is
  /// compatibility-checked (exact schema match, per ADR-0014 — restoring an
  /// older snapshot would hit the wipe migration), a safety snapshot of the
  /// current state is captured first (so every restore can itself be
  /// undone), the live database is closed cleanly, and the snapshot file is
  /// swapped in. Returns a fresh database bound to the restored file — the
  /// caller swaps it into the provider tree and resets the session.
  ///
  /// The restore is a storage-layer act: no outbox event is written, and the
  /// audit trail rewinds wholesale with the database (ADR-0014).
  Future<AppDatabase> restoreFrom(
    String fileName, {
    bool safetySnapshot = true,
  }) async {
    final dir = await vaultDirectory();
    final snapshotFile = File(p.join(dir.path, fileName));
    if (!snapshotFile.existsSync()) {
      throw VaultException('Snapshot "$fileName" is not in the vault');
    }

    // Compatibility gate, before anything changes: the vault holds snapshots
    // from this device's whole history, including pre-update copies this
    // app's migration path cannot open without wiping them.
    final check = await validateImport(snapshotFile.path);
    if (!check.ok) {
      throw VaultException(importMessage(check.problem!));
    }

    if (safetySnapshot) {
      await capture(
        note: 'Auto Snapshot — Before Restore',
        kind: vaultAutoKind,
      );
    }

    await _db.close();

    final dbPath = await databasePath();
    for (final suffix in const ['-wal', '-shm', '-journal']) {
      final sidecar = File('$dbPath$suffix');
      if (sidecar.existsSync()) sidecar.deleteSync();
    }
    snapshotFile.copySync(dbPath);

    return _createDatabase();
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

  // --- Export ---

  /// The raw bytes of [fileName]'s snapshot, for export as a backup file.
  Future<Uint8List> readSnapshotBytes(String fileName) async {
    _guardFileName(fileName);
    final dir = await vaultDirectory();
    final file = File(p.join(dir.path, fileName));
    if (!file.existsSync()) {
      throw VaultException('Snapshot "$fileName" is not in the vault');
    }
    return file.readAsBytesSync();
  }

  // --- Import ---

  /// Validates [sourcePath] as an importable backup file, **before any
  /// change**: the file must be SQLite, open cleanly, carry the StoryLite
  /// shape (`app_info` + `Store`), and match the running app's schema version
  /// exactly — the historical migration path is a full wipe and would destroy
  /// an older snapshot, and a newer one cannot be opened at all.
  Future<VaultImportCheck> validateImport(String sourcePath) async {
    final file = File(sourcePath);
    if (!file.existsSync()) {
      return const VaultImportCheck._(VaultImportProblem.notSqlite);
    }

    // 1. SQLite magic header.
    final raf = file.openSync();
    try {
      final header = raf.readSync(16);
      final magic = utf8.encode('SQLite format 3');
      if (header.length < 16 ||
          header[15] != 0 ||
          !_bytesEqual(header.sublist(0, 15), magic)) {
        return const VaultImportCheck._(VaultImportProblem.notSqlite);
      }
    } finally {
      raf.closeSync();
    }

    // 2-4. Shape and schema version, on a read-only raw connection.
    Database raw;
    try {
      raw = sqlite3.open(sourcePath, mode: OpenMode.readOnly);
    } catch (_) {
      return const VaultImportCheck._(VaultImportProblem.notOpenable);
    }
    try {
      final tables = raw
          .select("SELECT name FROM sqlite_master WHERE type = 'table'")
          .map((r) => r['name'] as String)
          .toSet();
      if (!tables.contains('app_info') || !tables.contains('store')) {
        return const VaultImportCheck._(VaultImportProblem.notStoryLite);
      }

      final version =
          raw.select('PRAGMA user_version').first['user_version'] as int;
      if (version > _db.schemaVersion) {
        return VaultImportCheck._(VaultImportProblem.newerSchema,
            fileSchemaVersion: version);
      }
      if (version < _db.schemaVersion) {
        return VaultImportCheck._(VaultImportProblem.olderSchema,
            fileSchemaVersion: version);
      }
      return VaultImportCheck._(null, fileSchemaVersion: version);
    } catch (_) {
      return const VaultImportCheck._(VaultImportProblem.notOpenable);
    } finally {
      raw.dispose();
    }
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

  /// The full import flow: validate the picked file (nothing changes on
  /// failure), snapshot the current state, capture the file into the vault as
  /// a manual snapshot, and restore from it. Returns the fresh database bound
  /// to the imported content; the caller swaps it into the provider tree and
  /// resets the session.
  Future<AppDatabase> importAndRestore(
    String sourcePath, {
    String? originalFileName,
  }) async {
    final check = await validateImport(sourcePath);
    if (!check.ok) {
      throw VaultException(importMessage(check.problem!));
    }

    await capture(note: 'Auto Snapshot — Before Import', kind: vaultAutoKind);

    final dir = await vaultDirectory();
    final tmpPath = p.join(dir.path, '.import-tmp.storylite');
    final tmp = File(tmpPath);
    if (tmp.existsSync()) tmp.deleteSync();
    File(sourcePath).copySync(tmpPath);

    final importedAt = _clock();
    _updateStampCopy(tmpPath,
        at: importedAt,
        note: 'Imported from ${originalFileName ?? p.basename(sourcePath)}',
        kind: vaultManualKind);

    final stamp = _readStamp(tmpPath);
    final taken = dir
        .listSync()
        .whereType<File>()
        .map((f) => p.basename(f.path))
        .toSet();
    final fileName = mintFileName(
      slug: storeSlug(stamp['storeName'] as String?),
      at: importedAt,
      taken: taken,
    );
    tmp.renameSync(p.join(dir.path, fileName));

    // The safety snapshot was already taken above; the restore must not take
    // a second one.
    return restoreFrom(fileName, safetySnapshot: false);
  }

  /// Restamps a snapshot copy as it enters this vault: the note names its
  /// origin, the kind becomes manual, and the capture time becomes now. Store
  /// and device provenance from the source file are kept.
  void _updateStampCopy(
    String path, {
    required DateTime at,
    required String note,
    required String kind,
  }) {
    final raw = sqlite3.open(path);
    try {
      final epochSeconds = at.millisecondsSinceEpoch ~/ 1000;
      final noteSql = note.replaceAll("'", "''");
      raw.execute(
        "UPDATE app_info SET kind = '$kind', captured_at = $epochSeconds, "
        "note = '$noteSql' WHERE id = 1",
      );
    } finally {
      raw.dispose();
    }
  }

  static bool _bytesEqual(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  // --- Startup hook ---

  /// Captures "Auto Snapshot — Before Update" when the database on disk is
  /// older than [currentSchemaVersion]. Called at startup, before drift opens
  /// the database — with Shorebird OTA (ADR-0012) there is no pre-upgrade
  /// code hook, so this is the app-upgrade protection.
  ///
  /// Databases older than v10 carry no stamp table; the copy is still taken
  /// as a safety artifact (exact-match compatibility refuses to restore it).
  /// Returns null when nothing needs snapshotting. Throws on filesystem
  /// errors — the caller decides whether to block startup (it should not).
  static Future<VaultSnapshot?> snapshotBeforeUpdate({
    required int currentSchemaVersion,
    String? databasePath,
    String? vaultDir,
    String? appVersion,
    DateTime Function()? clock,
  }) async {
    if (databasePath == null || vaultDir == null) {
      final docs = await getApplicationDocumentsDirectory();
      databasePath ??= p.join(docs.path, 'storylite.sqlite');
      vaultDir ??= p.join(docs.path, 'vault');
    }
    final now = (clock ?? DateTime.now)();

    final dbFile = File(databasePath);
    if (!dbFile.existsSync()) return null;

    final raw = sqlite3.open(databasePath);
    try {
      final version =
          raw.select('PRAGMA user_version').first['user_version'] as int;
      if (version == 0 || version >= currentSchemaVersion) return null;

      final dir = Directory(vaultDir);
      dir.createSync(recursive: true);
      final tmpPath = p.join(vaultDir, '.capture-tmp.storylite');
      final tmp = File(tmpPath);
      if (tmp.existsSync()) tmp.deleteSync();

      raw.execute("VACUUM INTO '${tmpPath.replaceAll("'", "''")}'");

      // Stamp the copy when it can carry a stamp (v10+ databases do; the
      // store name comes from the copy itself).
      final copy = sqlite3.open(tmpPath);
      var storeName = <String>[];
      try {
        final hasStore = copy.select(
            "SELECT name FROM sqlite_master WHERE type = 'table' "
            "AND name = 'store'");
        if (hasStore.isNotEmpty) {
          storeName = copy
              .select('SELECT name FROM store LIMIT 1')
              .map((r) => r['name'] as String)
              .toList();
        }
        final hasStamp = copy.select(
            "SELECT name FROM sqlite_master WHERE type = 'table' "
            "AND name = 'app_info'");
        if (hasStamp.isNotEmpty) {
          final epochSeconds = now.millisecondsSinceEpoch ~/ 1000;
          copy.execute(
            "INSERT INTO app_info (id, store_name, device_id, app_version, "
            "schema_version, kind, captured_at, note) VALUES "
            "(1, ${storeName.isEmpty ? 'NULL' : "'${storeName.first.replaceAll("'", "''")}'"}, "
            "NULL, ${appVersion == null ? 'NULL' : "'$appVersion'"}, "
            "$version, 'auto', $epochSeconds, "
            "'Auto Snapshot — Before Update') "
            "ON CONFLICT(id) DO UPDATE SET kind = 'auto', "
            "captured_at = $epochSeconds, note = 'Auto Snapshot — Before Update'",
          );
        }
      } finally {
        copy.dispose();
      }

      final taken = dir
          .listSync()
          .whereType<File>()
          .map((f) => p.basename(f.path))
          .toSet();
      final fileName = mintFileName(
        slug: storeSlug(storeName.isEmpty ? null : storeName.first),
        at: now,
        taken: taken,
      );
      tmp.renameSync(p.join(vaultDir, fileName));

      return VaultSnapshot(
        fileName: fileName,
        sizeBytes: File(p.join(vaultDir, fileName)).lengthSync(),
        storeName: storeName.isEmpty ? null : storeName.first,
        appVersion: appVersion,
        schemaVersion: version,
        kind: vaultAutoKind,
        capturedAt: now,
        note: 'Auto Snapshot — Before Update',
      );
    } finally {
      raw.dispose();
    }
  }

  // --- Stamp reading ---

  /// Reads the `app_info` stamp from a snapshot file with a read-only raw
  /// connection. Returns an empty map when the file is not a StoryLite
  /// database; throws when it is not a database at all.
  Map<String, Object?> _readStamp(String path) {
    final sqlite = sqlite3.open(path, mode: OpenMode.readOnly);
    try {
      final table = sqlite.select(
        "SELECT name FROM sqlite_master "
        "WHERE type = 'table' AND name = 'app_info'",
      );
      if (table.isEmpty) return const {};

      final rows = sqlite.select(
        'SELECT store_name, device_id, app_version, schema_version, kind, '
        'captured_at, note FROM app_info WHERE id = 1',
      );
      if (rows.isEmpty) return const {};

      final r = rows.first;
      final capturedAt = r['captured_at'];
      return {
        'storeName': r['store_name'] as String?,
        'deviceId': r['device_id'] as String?,
        'appVersion': r['app_version'] as String?,
        'schemaVersion': r['schema_version'] as int?,
        'kind': r['kind'] as String?,
        'capturedAt': capturedAt is int
            ? DateTime.fromMillisecondsSinceEpoch(capturedAt * 1000)
            : null,
        'note': r['note'] as String?,
      };
    } finally {
      sqlite.dispose();
    }
  }
}
