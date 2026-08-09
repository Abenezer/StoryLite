import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:uuid/uuid.dart';
import '../database/database.dart';

const _uuid = Uuid();

class AuthService {
  final AppDatabase _db;

  AuthService(this._db);

  String _hashPin(String pin, String salt) {
    final bytes = utf8.encode('$pin$salt');
    return sha256.convert(bytes).toString();
  }

  String _generateSalt() {
    return _uuid.v4();
  }

  Future<UserData> createUser({
    required String name,
    required String pin,
    required String role,
  }) async {
    final salt = _generateSalt();
    final pinHash = _hashPin(pin, salt);

    final id = _uuid.v7();
    await _db.into(_db.user).insert(UserCompanion.insert(
      id: id,
      name: name,
      pinHash: pinHash,
      salt: salt,
      role: role,
    ));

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

  Future<void> deleteUser(String userId) async {
    await (_db.delete(_db.user)..where((u) => u.id.equals(userId))).go();
  }
}
