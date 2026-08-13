import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:uuid/uuid.dart';
import '../database/database.dart';
import 'actor_resolver.dart';
import 'outbox_service.dart';

const _uuid = Uuid();

class AuthService {
  final AppDatabase _db;
  final OutboxService _outbox;
  final ActorResolver _actors;

  AuthService(this._db)
      : _outbox = OutboxService(_db),
        _actors = ActorResolver(_db);

  String _hashPin(String pin, String salt) {
    final bytes = utf8.encode('$pin$salt');
    return sha256.convert(bytes).toString();
  }

  String _generateSalt() {
    return _uuid.v4();
  }

  /// Creates a user and records a `user_created` event in the same transaction.
  ///
  /// [actingUserId] is the user performing the creation; during onboarding it
  /// is null and the bootstrap owner is recorded as its own creator.
  Future<UserData> createUser({
    required String name,
    required String pin,
    required String role,
    String? actingUserId,
  }) async {
    final salt = _generateSalt();
    final pinHash = _hashPin(pin, salt);

    final id = _uuid.v7();
    await _db.transaction(() async {
      await _db.into(_db.user).insert(UserCompanion.insert(
        id: id,
        name: name,
        pinHash: pinHash,
        salt: salt,
        role: role,
      ));

      final actorId = (actingUserId == null || actingUserId.isEmpty) ? id : actingUserId;
      await _db.into(_db.outboxEvent).insert(_outbox.createEvent(
        eventType: 'user_created',
        aggregateType: 'user',
        aggregateId: id,
        payload: {'name': name, 'role': role},
        actorId: actorId,
        actorName: await _actors.actorName(actorId) ?? name,
        deviceId: await _actors.deviceId(),
      ));
    });

    return (_db.select(_db.user)..where((u) => u.id.equals(id))).getSingle();
  }

  Future<UserData?> verifyPin(String userId, String pin) async {
    final user = await (_db.select(_db.user)
      ..where((u) => u.id.equals(userId)))
        .getSingleOrNull();

    if (user == null) return null;

    final hash = _hashPin(pin, user.salt);
    if (hash == user.pinHash) return user;

    return null;
  }

  Future<List<UserData>> getUsers() async {
    return _db.select(_db.user).get();
  }

  Future<List<UserData>> getOperators() async {
    return (_db.select(_db.user)..where((u) => u.role.equals('operator')))
        .get();
  }

  Future<UserData?> getOwner() async {
    return (_db.select(_db.user)..where((u) => u.role.equals('owner')))
        .getSingleOrNull();
  }

  Future<bool> hasUsers() async {
    final users = await _db.select(_db.user).get();
    return users.isNotEmpty;
  }

  /// Deletes a user and records a `user_deleted` event in the same transaction.
  ///
  /// The deleted user's name and role are snapshotted into the event payload so
  /// the audit trail still resolves after the row is gone.
  Future<void> deleteUser(String userId, {required String actingUserId}) async {
    await _db.transaction(() async {
      final user = await (_db.select(_db.user)
        ..where((u) => u.id.equals(userId)))
          .getSingleOrNull();
      if (user == null) return;

      await (_db.delete(_db.user)..where((u) => u.id.equals(userId))).go();

      await _db.into(_db.outboxEvent).insert(_outbox.createEvent(
        eventType: 'user_deleted',
        aggregateType: 'user',
        aggregateId: userId,
        payload: {'name': user.name, 'role': user.role},
        actorId: actingUserId.isEmpty ? null : actingUserId,
        actorName: await _actors.actorName(actingUserId),
        deviceId: await _actors.deviceId(),
      ));
    });
  }
}
