import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart';
import 'tables.dart';
import 'web.dart' if (dart.library.io) 'native.dart';

export 'tables.dart';

part 'database.g.dart';

@DriftDatabase(tables: [
  Store,
  User,
  ItemCategory,
  Unit,
  Item,
  Settings,
  DeviceSequence,
  Sale,
  SaleItem,
  Receiving,
  ReceivingItem,
  Supplier,
  Customer,
  StockMovement,
  StockAdjustment,
  OutboxEvent,
  StockBatch,
  SaleItemBatch,
  CashTransaction,
  CashCount,
  StockCount,
  StockCountItem,
  SnapshotStamp,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());
  AppDatabase.forTesting(super.e);

  static QueryExecutor _openConnection() {
    if (kIsWeb) {
      return connectOnWeb();
    }
    return driftDatabase(name: 'storylite');
  }

  @override
  int get schemaVersion => 11;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (m) async {
        await m.createAll();
      },
      onUpgrade: (m, from, to) async {
        // v9 added Item.description and renamed Receiving.receiptDate →
        // receivingDate. Early development: discard all existing data and
        // recreate the current schema from scratch.
        if (from < 9) {
          final rows = await customSelect(
            "SELECT name FROM sqlite_master "
            "WHERE type = 'table' AND name NOT LIKE 'sqlite_%'",
          ).get();

          for (final row in rows) {
            final name = row.read<String>('name');
            await customStatement('DROP TABLE IF EXISTS "$name"');
          }

          await m.createAll();
        } else {
          // v9+ survive; upgrades are additive only.
          // v10 added the app_info snapshot stamp for the Data Vault
          // (ADR-0014). Additive on purpose — createAll only creates missing
          // tables, so existing data survives (see ADR-0014: a wipe here would
          // destroy what the vault exists to protect).
          if (from < 10) {
            await m.createAll();
          }

          // v11 added User.phone and Store.storeType (both nullable, ADR-0017).
          // A phone number only ever enters the database verified; store type
          // is null for imported/restored stores.
          if (from < 11) {
            await m.addColumn(user, user.phone);
            await m.addColumn(store, store.storeType);
          }
        }
      },
      beforeOpen: (details) async {
        await customStatement('PRAGMA foreign_keys = ON');
      },
    );
  }
}
