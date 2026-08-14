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
  ProductCategory,
  Unit,
  Product,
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
  int get schemaVersion => 7;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (m) async {
        await m.createAll();
      },
      onUpgrade: (m, from, to) async {
        // v6 introduced the batch model (StockBatch replacing Stock and
        // InventoryCostLayer, per-batch expiry). v7 adds the cash ledger and
        // the count tables. Early development: discard all existing data and
        // recreate the current schema from scratch.
        if (from < 7) {
          final rows = await customSelect(
            "SELECT name FROM sqlite_master "
            "WHERE type = 'table' AND name NOT LIKE 'sqlite_%'",
          ).get();

          for (final row in rows) {
            final name = row.read<String>('name');
            await customStatement('DROP TABLE IF EXISTS "$name"');
          }

          await m.createAll();
        }
      },
      beforeOpen: (details) async {
        await customStatement('PRAGMA foreign_keys = ON');
      },
    );
  }
}
