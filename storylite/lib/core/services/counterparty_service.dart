import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../database/database.dart';
import 'actor_resolver.dart';

const _uuid = Uuid();

/// Look-up-or-create and search for suppliers and customers.
///
/// Supplier and Customer are name-only records (ADR-0008). Matches are exact on
/// trimmed, case-insensitive name; there is deliberately no unique constraint,
/// so lookups are the only place that guarantees a single record per spelling.
class CounterpartyService {
  final AppDatabase _db;
  final ActorResolver _actors;

  CounterpartyService(this._db) : _actors = ActorResolver(_db);

  /// Returns the supplier with [name], creating it if it does not exist.
  ///
  /// The name is trimmed; a blank name throws [ArgumentError]. Newly created
  /// suppliers record [createdBy] (the document creator) as their creator.
  Future<SupplierData> resolveOrCreateSupplier(String name, {required String createdBy}) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(name, 'name', 'must not be blank');
    }
    return _db.transaction(() async {
      final existing = await (_db.select(_db.supplier)
            ..where((s) => s.name.lower().equals(_asciiLower(trimmed))))
          .getSingleOrNull();
      if (existing != null) return existing;
      return _newSupplier(_uuid.v7(), trimmed, createdBy);
    });
  }

  /// Returns the customer with [name], creating it if it does not exist.
  ///
  /// The name is trimmed; a blank name throws [ArgumentError]. Newly created
  /// customers record [createdBy] (the document creator) as their creator.
  Future<CustomerData> resolveOrCreateCustomer(String name, {required String createdBy}) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(name, 'name', 'must not be blank');
    }
    return _db.transaction(() async {
      final existing = await (_db.select(_db.customer)
            ..where((c) => c.name.lower().equals(_asciiLower(trimmed))))
          .getSingleOrNull();
      if (existing != null) return existing;
      return _newCustomer(_uuid.v7(), trimmed, createdBy);
    });
  }

  Future<SupplierData> _newSupplier(String id, String name, String createdBy) async {
    return await _db.into(_db.supplier).insertReturning(
          SupplierCompanion.insert(
            id: id,
            name: name,
            createdBy: createdBy.isEmpty ? const Value.absent() : Value(createdBy),
            createdByName: await _actors.actorName(createdBy).then((n) => n != null ? Value(n) : const Value.absent()),
          ),
        );
  }

  Future<SupplierData?> getSupplier(String id) {
    return (_db.select(_db.supplier)..where((s) => s.id.equals(id)))
        .getSingleOrNull();
  }

  Future<CustomerData?> getCustomer(String id) {
    return (_db.select(_db.customer)..where((c) => c.id.equals(id)))
        .getSingleOrNull();
  }

  Future<CustomerData> _newCustomer(String id, String name, String createdBy) async {
    return await _db.into(_db.customer).insertReturning(
          CustomerCompanion.insert(
            id: id,
            name: name,
            createdBy: createdBy.isEmpty ? const Value.absent() : Value(createdBy),
            createdByName: await _actors.actorName(createdBy).then((n) => n != null ? Value(n) : const Value.absent()),
          ),
        );
  }

  /// Case-insensitive substring search over supplier names for autocomplete.
  /// A blank [query] returns nothing.
  Future<List<SupplierData>> searchSuppliers(String query, {int limit = 10}) {
    final q = query.trim();
    if (q.isEmpty) return Future.value(const []);
    return (_db.select(_db.supplier)
          ..where((s) => s.name.contains(q))
          ..orderBy([(s) => OrderingTerm(expression: s.name)])
          ..limit(limit))
        .get();
  }

  /// Case-insensitive substring search over customer names for autocomplete.
  /// A blank [query] returns nothing.
  Future<List<CustomerData>> searchCustomers(String query, {int limit = 10}) {
    final q = query.trim();
    if (q.isEmpty) return Future.value(const []);
    return (_db.select(_db.customer)
          ..where((c) => c.name.contains(q))
          ..orderBy([(c) => OrderingTerm(expression: c.name)])
          ..limit(limit))
        .get();
  }
}

/// Lowercases only ASCII A-Z, mirroring SQLite's `lower()` (and the `COLLATE
/// NOCASE` used by the v3→v4 migration). Dart's `toLowerCase()` folds Unicode,
/// which would disagree with the database and let e.g. accented names create
/// duplicate rows. Amharic is case-less, so for the names this app records the
/// two rules agree.
String _asciiLower(String value) {
  final runes = value.runes;
  return String.fromCharCodes(
    runes.map((r) => (r >= 65 && r <= 90) ? r + 32 : r),
  );
}
