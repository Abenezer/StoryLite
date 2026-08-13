import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../utils/notes.dart';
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
  Supplier,
  Customer,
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
  int get schemaVersion => 5;

  Future<bool> _hasColumn(String table, String column) async {
    final cols = await customSelect('PRAGMA table_info($table)').get();
    return cols.any((r) => r.read<String>('name') == column);
  }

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
        if (from < 4) {
          await m.createTable(supplier);
          await m.createTable(customer);
          await m.addColumn(receiving, receiving.supplierId);
          await m.addColumn(sale, sale.customerId);

          final rows = await customSelect(
            'SELECT id, notes FROM receiving WHERE notes LIKE ?',
            variables: [Variable('%Supplier:%')],
          ).get();

          for (final row in rows) {
            final receivingId = row.read<String>('id');
            final parsed = extractSupplierFromNotes(row.read<String>('notes'));
            if (parsed == null) continue;

            final existing = await customSelect(
              'SELECT id FROM supplier WHERE name = ? COLLATE NOCASE',
              variables: [Variable(parsed.name)],
            ).getSingleOrNull();

            final supplierId = existing?.read<String>('id') ?? _uuid.v7();
            if (existing == null) {
              await customStatement(
                'INSERT INTO supplier (id, name, created_at) VALUES (?, ?, ?)',
                [supplierId, parsed.name, DateTime.now().millisecondsSinceEpoch ~/ 1000],
              );
            }

            await customStatement(
              'UPDATE receiving SET supplier_id = ? WHERE id = ?',
              [supplierId, receivingId],
            );

            final rest = parsed.remainingNotes;
            if (rest == null) {
              await customStatement(
                'UPDATE receiving SET notes = NULL WHERE id = ?',
                [receivingId],
              );
            } else {
              await customStatement(
                'UPDATE receiving SET notes = ? WHERE id = ?',
                [rest, receivingId],
              );
            }
          }
        }
        if (from < 5) {
          await m.renameColumn(sale, 'operator_id', sale.createdBy);
          await m.renameColumn(receiving, 'operator_id', receiving.createdBy);
          await m.renameColumn(stockAdjustment, 'operator_id', stockAdjustment.createdBy);

          // supplier and customer are created fresh by the <4 block with the
          // current (v5) schema when upgrading from v3, so guard every add.
          if (!await _hasColumn('outbox_event', 'status')) {
            await m.addColumn(outboxEvent, outboxEvent.status);
          }
          if (!await _hasColumn('product', 'created_by')) {
            await m.addColumn(product, product.createdBy);
          }
          if (!await _hasColumn('product', 'created_by_name')) {
            await m.addColumn(product, product.createdByName);
          }
          if (!await _hasColumn('product_category', 'created_by')) {
            await m.addColumn(productCategory, productCategory.createdBy);
          }
          if (!await _hasColumn('product_category', 'created_by_name')) {
            await m.addColumn(productCategory, productCategory.createdByName);
          }
          if (!await _hasColumn('unit', 'created_by')) {
            await m.addColumn(unit, unit.createdBy);
          }
          if (!await _hasColumn('unit', 'created_by_name')) {
            await m.addColumn(unit, unit.createdByName);
          }
          if (!await _hasColumn('supplier', 'created_by')) {
            await m.addColumn(supplier, supplier.createdBy);
          }
          if (!await _hasColumn('supplier', 'created_by_name')) {
            await m.addColumn(supplier, supplier.createdByName);
          }
          if (!await _hasColumn('customer', 'created_by')) {
            await m.addColumn(customer, customer.createdBy);
          }
          if (!await _hasColumn('customer', 'created_by_name')) {
            await m.addColumn(customer, customer.createdByName);
          }
        }
      },
      beforeOpen: (details) async {
        await customStatement('PRAGMA foreign_keys = ON');
      },
    );
  }
}
