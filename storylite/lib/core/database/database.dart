import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import 'tables.dart';
import 'web.dart' if (dart.library.io) 'native.dart';

export 'tables.dart';

part 'database.g.dart';

const _uuid = Uuid();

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
  Stock,
  StockMovement,
  StockAdjustment,
  OutboxEvent,
  InventoryCostLayer,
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
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (m) async {
        await m.createAll();
      },
      onUpgrade: (m, from, to) async {
        if (from < 2) {
          await m.createTable(inventoryCostLayer);
          await m.addColumn(saleItem, saleItem.cogs);

          final rows = await customSelect(
            'SELECT s.product_id, s.quantity_on_hand, p.cost_price '
            'FROM stock s JOIN product p ON s.product_id = p.id '
            'WHERE s.quantity_on_hand > 0',
          ).get();

          for (final row in rows) {
            final productId = row.read<String>('product_id');
            final qty = row.read<double>('quantity_on_hand');
            final cost = row.read<int>('cost_price');
            final layerId = _uuid.v7();
            await customStatement(
              'INSERT INTO inventory_cost_layer '
              '(id, product_id, original_quantity, remaining_quantity, unit_cost, received_at, source_transaction_id) '
              'VALUES (?, ?, ?, ?, ?, ?, ?)',
              [layerId, productId, qty, qty, cost, DateTime.now(), 'migration_v2'],
            );
          }
        }
        if (from < 3) {
          await m.addColumn(receiving, receiving.receiptDate);
        }
      },
      beforeOpen: (details) async {
        await customStatement('PRAGMA foreign_keys = ON');
      },
    );
  }
}
