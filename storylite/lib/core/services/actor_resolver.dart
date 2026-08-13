import '../database/database.dart';

/// Resolves the audit-context pieces used when stamping outbox events: the
/// acting user's name (as a snapshot) and the device id.
///
/// One shared implementation so every event writer resolves actors the same
/// way, instead of each service carrying its own copy of these two lookups.
class ActorResolver {
  final AppDatabase _db;

  ActorResolver(this._db);

  /// The user's current name, or null when [userId] is blank or the user no
  /// longer exists. Event payloads keep their own name snapshot, so a null
  /// here only means "no acting user" at write time.
  Future<String?> actorName(String userId) async {
    if (userId.isEmpty) return null;
    final user = await (_db.select(_db.user)
      ..where((u) => u.id.equals(userId)))
        .getSingleOrNull();
    return user?.name;
  }

  /// The device id recorded during onboarding, defaulting to 1 when unset.
  Future<int> deviceId() async {
    final setting = await (_db.select(_db.settings)
      ..where((s) => s.key.equals('deviceId')))
        .getSingleOrNull();
    return int.tryParse(setting?.value ?? '') ?? 1;
  }
}
