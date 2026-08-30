import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:sqlite3/sqlite3.dart';

import 'package:storylite/core/database/database.dart';

/// Builds an in-memory database shaped like the app's pre-v6 schema (v5):
/// a `stock` running-total table, `inventory_cost_layer` batches, and a
/// `product` table with the per-product `expiry_date` column. Holds data rows
/// that must be discarded by the v6 full-wipe migration.
Database _openV5Database() {
  final sqlite = sqlite3.openInMemory();

  sqlite.execute('''
    CREATE TABLE product (
      id TEXT NOT NULL PRIMARY KEY,
      name TEXT NOT NULL,
      category_id TEXT,
      unit_id TEXT NOT NULL,
      cost_price INTEGER NOT NULL,
      selling_price INTEGER NOT NULL,
      allow_price_override INTEGER NOT NULL DEFAULT 0,
      low_stock_threshold INTEGER,
      is_active INTEGER NOT NULL DEFAULT 1,
      expiry_date INTEGER,
      created_at INTEGER NOT NULL,
      created_by TEXT,
      created_by_name TEXT
    )
  ''');

  sqlite.execute('''
    CREATE TABLE stock (
      product_id TEXT NOT NULL PRIMARY KEY,
      quantity_on_hand REAL NOT NULL,
      updated_at INTEGER NOT NULL
    )
  ''');

  sqlite.execute('''
    CREATE TABLE inventory_cost_layer (
      id TEXT NOT NULL PRIMARY KEY,
      product_id TEXT NOT NULL,
      original_quantity REAL NOT NULL,
      remaining_quantity REAL NOT NULL,
      unit_cost INTEGER NOT NULL,
      received_at INTEGER NOT NULL,
      source_transaction_id TEXT NOT NULL
    )
  ''');

  sqlite.execute('PRAGMA user_version = 5');
  return sqlite;
}

/// Builds an in-memory database shaped like the app's schema version 3 with a
/// data row in `receiving` — the oldest version any user can upgrade from.
Database _openV3Database() {
  final sqlite = sqlite3.openInMemory();

  sqlite.execute('''
    CREATE TABLE receiving (
      id TEXT NOT NULL PRIMARY KEY,
      ref_no TEXT NOT NULL,
      created_at INTEGER NOT NULL,
      operator_id TEXT NOT NULL,
      notes TEXT
    )
  ''');

  sqlite.execute('PRAGMA user_version = 3');
  return sqlite;
}

/// The table names the v11 schema defines. Anything not in this list is
/// legacy and must be dropped by the wipe migration.
const _v11Tables = {
  'store',
  'user',
  'item_category',
  'unit',
  'item',
  'settings',
  'device_sequence',
  'sale',
  'sale_item',
  'receiving',
  'receiving_item',
  'supplier',
  'customer',
  'stock_movement',
  'stock_adjustment',
  'outbox_event',
  'stock_batch',
  'sale_item_batch',
  'cash_transaction',
  'cash_count',
  'stock_count',
  'stock_count_item',
  'app_info',
};

/// The tables introduced by the v6→v7 bump. Each must exist after an upgrade
/// from any older version.
const _v7NewTables = {
  'cash_transaction',
  'cash_count',
  'stock_count',
  'stock_count_item',
};

void main() {
  group('schema v5 to v11 migration', () {
    test('discards all data and recreates the current schema', () async {
      final sqlite = _openV5Database();

      sqlite.execute(
        'INSERT INTO product '
        '(id, name, unit_id, cost_price, selling_price, expiry_date, created_at) '
        'VALUES (?, ?, ?, ?, ?, ?, ?)',
        ['p1', 'Milk', 'u1', 40, 50, null, 1700000000],
      );
      sqlite.execute(
        'INSERT INTO stock (product_id, quantity_on_hand, updated_at) '
        'VALUES (?, ?, ?)',
        ['p1', 23.0, 1700000000],
      );
      sqlite.execute(
        'INSERT INTO inventory_cost_layer '
        '(id, product_id, original_quantity, remaining_quantity, unit_cost, received_at, source_transaction_id) '
        'VALUES (?, ?, ?, ?, ?, ?, ?)',
        ['l1', 'p1', 23.0, 23.0, 40, 1700000000, 'seed'],
      );

      final db = AppDatabase.forTesting(NativeDatabase.opened(sqlite));

      expect(db.schemaVersion, 11);

      // Legacy tables are gone.
      final legacyTables = await db.customSelect(
        "SELECT name FROM sqlite_master WHERE type = 'table' "
        "AND name IN ('stock', 'inventory_cost_layer')",
      ).get();
      expect(legacyTables, isEmpty);

      // Every table that exists is one the current schema defines.
      final allTables = await db.customSelect(
        "SELECT name FROM sqlite_master WHERE type = 'table' "
        "AND name NOT LIKE 'sqlite_%' AND name != 'drift_versions'",
      ).get();
      final names = allTables.map((r) => r.read<String>('name')).toSet();
      expect(names.difference(_v11Tables), isEmpty);

      // The cash/count tables introduced in the v7 bump all survive.
      expect(names.containsAll(_v7NewTables), isTrue);

      // Legacy data was discarded, not migrated.
      final products = await (db.select(db.item)).get();
      expect(products, isEmpty);

      // The new batch model tables are usable.
      await db.into(db.stockBatch).insert(StockBatchCompanion.insert(
        id: 'b1',
        itemId: 'p1',
        originalQuantity: 10,
        remainingQuantity: 10,
        unitCost: 40,
        sourceTransactionId: 'seed',
      ));

      await db.close();
    });
  });

  group('schema v3 to v11 migration', () {
    test('old versions are wiped and recreated, not migrated', () async {
      final sqlite = _openV3Database();

      sqlite.execute(
        'INSERT INTO receiving (id, ref_no, created_at, operator_id, notes) '
        'VALUES (?, ?, ?, ?, ?)',
        ['r1', 'RECV-1', 1700000000, 'op1', 'Supplier: Acme'],
      );

      final db = AppDatabase.forTesting(NativeDatabase.opened(sqlite));

      expect(db.schemaVersion, 11);

      // receiving survived with the current (post-rename) columns but no rows.
      final columns = await db.customSelect('PRAGMA table_info(receiving)').get();
      final colNames = columns.map((r) => r.read<String>('name')).toSet();
      expect(colNames, contains('created_by'));
      expect(colNames, isNot(contains('operator_id')));

      final rows = await db.customSelect('SELECT COUNT(*) AS c FROM receiving').getSingle();
      expect(rows.read<int>('c'), 0);

      final suppliers = await (db.select(db.supplier)).get();
      expect(suppliers, isEmpty);

      await db.close();
    });
  });

  group('schema v9 to v11 migration', () {
    /// Builds a file-backed v9 database (the current schema minus `app_info`
    /// and the v11 columns) with data rows that must survive the 9→11 bump.
    /// The Data Vault requires this migration to be additive: a full wipe here
    /// would destroy the very data the vault exists to protect.
    Future<File> openV9Database(Directory dir) async {
      final file = File('${dir.path}/v9.sqlite');
      final sqlite = sqlite3.open(file.path);

      sqlite.execute('''
        CREATE TABLE store (
          id TEXT NOT NULL PRIMARY KEY,
          name TEXT NOT NULL,
          created_at INTEGER NOT NULL
        )
      ''');
      sqlite.execute('''
        CREATE TABLE user (
          id TEXT NOT NULL PRIMARY KEY,
          name TEXT NOT NULL,
          pin_hash TEXT NOT NULL,
          salt TEXT NOT NULL,
          role TEXT NOT NULL,
          created_at INTEGER NOT NULL
        )
      ''');
      sqlite.execute('''
        CREATE TABLE unit (
          id TEXT NOT NULL PRIMARY KEY,
          name TEXT NOT NULL,
          symbol TEXT NOT NULL,
          allows_decimals INTEGER NOT NULL DEFAULT 0,
          is_preset INTEGER NOT NULL DEFAULT 0,
          created_at INTEGER NOT NULL,
          created_by TEXT,
          created_by_name TEXT
        )
      ''');
      sqlite.execute('''
        CREATE TABLE item (
          id TEXT NOT NULL PRIMARY KEY,
          name TEXT NOT NULL,
          description TEXT,
          category_id TEXT,
          unit_id TEXT NOT NULL,
          cost_price INTEGER NOT NULL,
          selling_price INTEGER NOT NULL,
          allow_price_override INTEGER NOT NULL DEFAULT 0,
          low_stock_threshold INTEGER,
          is_active INTEGER NOT NULL DEFAULT 1,
          has_expiry_date INTEGER NOT NULL DEFAULT 0,
          created_at INTEGER NOT NULL,
          created_by TEXT,
          created_by_name TEXT
        )
      ''');

      sqlite.execute(
        'INSERT INTO store (id, name, created_at) VALUES (?, ?, ?)',
        ['s1', 'Abebe Shop', 1700000000],
      );
      sqlite.execute(
        'INSERT INTO user (id, name, pin_hash, salt, role, created_at) '
        'VALUES (?, ?, ?, ?, ?, ?)',
        ['u1', 'Owner', 'hash', 'salt', 'owner', 1700000000],
      );
      sqlite.execute(
        'INSERT INTO unit (id, name, symbol, created_at) VALUES (?, ?, ?, ?)',
        ['u1', 'Piece', 'pcs', 1700000000],
      );
      sqlite.execute(
        'INSERT INTO item (id, name, unit_id, cost_price, selling_price, created_at) '
        'VALUES (?, ?, ?, ?, ?, ?)',
        ['i1', 'Milk', 'u1', 4000, 5000, 1700000000],
      );

      sqlite.execute('PRAGMA user_version = 9');
      sqlite.dispose();
      return file;
    }

    test('preserves all data — the first non-wipe migration', () async {
      final dir = await Directory.systemTemp.createTemp('vault_migration');
      addTearDown(() async => dir.delete(recursive: true));
      final file = await openV9Database(dir);

      final db = AppDatabase.forTesting(NativeDatabase.opened(
        sqlite3.open(file.path),
      ));

      expect(db.schemaVersion, 11);

      // Existing data survived the bump.
      final store = await (db.select(db.store)).getSingle();
      expect(store.name, 'Abebe Shop');
      final user = await (db.select(db.user)).getSingle();
      expect(user.name, 'Owner');
      final item = await (db.select(db.item)).getSingle();
      expect(item.name, 'Milk');
      expect(item.costPrice, 4000);

      // The stamp table exists and starts empty.
      final stamps = await db.customSelect('SELECT * FROM app_info').get();
      expect(stamps, isEmpty);

      // The v11 columns were added, null for existing rows.
      final storeCols = (await db.customSelect('PRAGMA table_info(store)').get())
          .map((r) => r.read<String>('name'))
          .toSet();
      expect(storeCols, contains('store_type'));
      final userCols = (await db.customSelect('PRAGMA table_info(user)').get())
          .map((r) => r.read<String>('name'))
          .toSet();
      expect(userCols, contains('phone'));

      // Every current table exists after the upgrade.
      final allTables = await db.customSelect(
        "SELECT name FROM sqlite_master WHERE type = 'table' "
        "AND name NOT LIKE 'sqlite_%' AND name != 'drift_versions'",
      ).get();
      final names = allTables.map((r) => r.read<String>('name')).toSet();
      expect(names.containsAll(_v11Tables), isTrue);

      await db.close();
    });
  });

  group('v9 schema details', () {
    test('item has the description column and receiving uses receiving_date',
        () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());

      final itemColumns =
          await db.customSelect('PRAGMA table_info(item)').get();
      final itemColNames =
          itemColumns.map((r) => r.read<String>('name')).toSet();
      expect(itemColNames, contains('description'));

      // The receipt_date column was renamed to receiving_date.
      final receivingColumns =
          await db.customSelect('PRAGMA table_info(receiving)').get();
      final receivingColNames =
          receivingColumns.map((r) => r.read<String>('name')).toSet();
      expect(receivingColNames, contains('receiving_date'));
      expect(receivingColNames, isNot(contains('receipt_date')));

      // A description round-trips through the Item data class.
      await db.into(db.unit).insert(UnitCompanion.insert(
            id: 'u1',
            name: 'Piece',
            symbol: 'pcs',
          ));
      await db.into(db.item).insert(ItemCompanion.insert(
            id: 'i1',
            name: 'Coca Cola',
            description: const Value('500ml bottle'),
            unitId: 'u1',
            costPrice: 2000,
            sellingPrice: 2500,
          ));
      final item = await (db.select(db.item)..where((i) => i.id.equals('i1')))
          .getSingle();
      expect(item.description, '500ml bottle');

      // receivingDate writes and reads back.
      await db.into(db.receiving).insert(ReceivingCompanion.insert(
            id: 'r1',
            refNo: 'RECV-1-1',
            createdBy: 'u1',
            receivingDate: Value(DateTime(2026, 1, 15)),
          ));
      final receiving =
          await (db.select(db.receiving)..where((r) => r.id.equals('r1')))
              .getSingle();
      expect(receiving.receivingDate, DateTime(2026, 1, 15));

      await db.close();
    });

    test('sale has the payment_method column and the new tables are usable',
        () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());

      final saleColumns = await db.customSelect('PRAGMA table_info(sale)').get();
      final saleColNames =
          saleColumns.map((r) => r.read<String>('name')).toSet();
      expect(saleColNames, contains('payment_method'));

      // A sale defaults to cash.
      await db.into(db.sale).insert(SaleCompanion.insert(
            id: 's1',
            refNo: 'SALE-1-1',
            createdBy: 'u1',
            totalAmount: 5000,
          ));
      final sale = await (db.select(db.sale)..where((s) => s.id.equals('s1')))
          .getSingle();
      expect(sale.paymentMethod, 'cash');

      await db.into(db.cashTransaction).insert(CashTransactionCompanion.insert(
            id: 'ct1',
            refNo: 'CASH-1-1',
            direction: 'in',
            type: 'sale',
            amount: 5000,
            createdBy: 'u1',
          ));
      await db.into(db.cashCount).insert(CashCountCompanion.insert(
            id: 'cc1',
            refNo: 'COUNT-1-1',
            expectedCash: 5000,
            actualCash: 5000,
            difference: 0,
            countedBy: 'u1',
          ));
      await db.into(db.stockCount).insert(StockCountCompanion.insert(
            id: 'sc1',
            refNo: 'SCOUNT-1-1',
            countedBy: 'u1',
          ));
      await db.into(db.stockCountItem).insert(StockCountItemCompanion.insert(
            id: 'sci1',
            stockCountId: 'sc1',
        itemId: 'p1',
            systemQtySnapshot: 10,
            countedQty: 7,
            difference: -3,
          ));

      final counts = await (db.select(db.cashCount)).get();
      expect(counts, hasLength(1));

      await db.close();
    });
  });

  group('schema v10 to v11 migration', () {
    test('adds the phone and store type columns without touching data',
        () async {
      final sqlite = sqlite3.openInMemory();

      sqlite.execute('''
        CREATE TABLE store (
          id TEXT NOT NULL PRIMARY KEY,
          name TEXT NOT NULL,
          created_at INTEGER NOT NULL
        )
      ''');
      sqlite.execute('''
        CREATE TABLE user (
          id TEXT NOT NULL PRIMARY KEY,
          name TEXT NOT NULL,
          pin_hash TEXT NOT NULL,
          salt TEXT NOT NULL,
          role TEXT NOT NULL,
          created_at INTEGER NOT NULL
        )
      ''');
      sqlite.execute('''
        CREATE TABLE settings (
          key TEXT NOT NULL PRIMARY KEY,
          value TEXT NOT NULL
        )
      ''');
      sqlite.execute(
        'INSERT INTO store (id, name, created_at) VALUES (?, ?, ?)',
        ['s1', 'Abebe Shop', 1700000000],
      );
      sqlite.execute(
        'INSERT INTO user (id, name, pin_hash, salt, role, created_at) '
        'VALUES (?, ?, ?, ?, ?, ?)',
        ['u1', 'Owner', 'hash', 'salt', 'owner', 1700000000],
      );
      sqlite.execute('PRAGMA user_version = 10');

      final db = AppDatabase.forTesting(NativeDatabase.opened(sqlite));

      expect(db.schemaVersion, 11);

      // Data survived the bump.
      final store = await (db.select(db.store)).getSingle();
      expect(store.name, 'Abebe Shop');
      final user = await (db.select(db.user)).getSingle();
      expect(user.name, 'Owner');
      expect(user.phone, equals(null));
      expect(store.storeType, equals(null));

      // The new columns are writable through the data classes.
      await (db.update(db.store)..where((s) => s.id.equals('s1')))
          .write(const StoreCompanion(storeType: Value('hardware_store')));
      await (db.update(db.user)..where((u) => u.id.equals('u1')))
          .write(const UserCompanion(phone: Value('251911222333')));

      final updatedStore = await (db.select(db.store)).getSingle();
      expect(updatedStore.storeType, 'hardware_store');
      final updatedUser = await (db.select(db.user)).getSingle();
      expect(updatedUser.phone, '251911222333');

      await db.close();
    });
  });
}
