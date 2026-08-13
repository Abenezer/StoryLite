import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:sqlite3/sqlite3.dart';

import 'package:storylite/core/database/database.dart';

/// Builds an in-memory database shaped like the app's schema version 4:
/// the three document tables still use `operator_id`, the outbox event has no
/// `status` column, and the entity tables have no creator columns.
Database _openV4Database() {
  final sqlite = sqlite3.openInMemory();

  sqlite.execute('''
    CREATE TABLE sale (
      id TEXT NOT NULL PRIMARY KEY,
      ref_no TEXT NOT NULL,
      created_at INTEGER NOT NULL,
      operator_id TEXT NOT NULL,
      total_amount INTEGER NOT NULL,
      sale_status TEXT NOT NULL DEFAULT 'active',
      voided_at INTEGER
    )
  ''');

  sqlite.execute('''
    CREATE TABLE receiving (
      id TEXT NOT NULL PRIMARY KEY,
      ref_no TEXT NOT NULL,
      created_at INTEGER NOT NULL,
      operator_id TEXT NOT NULL,
      notes TEXT
    )
  ''');

  sqlite.execute('''
    CREATE TABLE stock_adjustment (
      id TEXT NOT NULL PRIMARY KEY,
      ref_no TEXT NOT NULL,
      product_id TEXT NOT NULL,
      previous_quantity REAL NOT NULL,
      new_quantity REAL NOT NULL,
      quantity_change REAL NOT NULL,
      reason TEXT NOT NULL,
      operator_id TEXT NOT NULL,
      created_at INTEGER NOT NULL
    )
  ''');

  sqlite.execute('''
    CREATE TABLE outbox_event (
      id TEXT NOT NULL PRIMARY KEY,
      event_type TEXT NOT NULL,
      aggregate_type TEXT NOT NULL,
      aggregate_id TEXT NOT NULL,
      payload TEXT NOT NULL,
      created_at INTEGER NOT NULL
    )
  ''');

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
      created_at INTEGER NOT NULL
    )
  ''');

  sqlite.execute('CREATE TABLE product_category (id TEXT NOT NULL PRIMARY KEY, name TEXT)');
  sqlite.execute('CREATE TABLE unit (id TEXT NOT NULL PRIMARY KEY, name TEXT)');
  sqlite.execute('CREATE TABLE supplier (id TEXT NOT NULL PRIMARY KEY, name TEXT)');
  sqlite.execute('CREATE TABLE customer (id TEXT NOT NULL PRIMARY KEY, name TEXT)');

  sqlite.execute('PRAGMA user_version = 4');
  return sqlite;
}

/// Builds an in-memory database shaped like the app's schema version 3:
/// receiving and sale exist but have no supplier_id / customer_id columns, and
/// receiving.notes still holds the legacy `Supplier: <name>` lines. Includes
/// the tables the later migrations (v4, v5) also touch so the full upgrade
/// chain runs.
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

  sqlite.execute('''
    CREATE TABLE sale (
      id TEXT NOT NULL PRIMARY KEY,
      ref_no TEXT NOT NULL,
      created_at INTEGER NOT NULL,
      operator_id TEXT NOT NULL,
      total_amount INTEGER NOT NULL,
      sale_status TEXT NOT NULL DEFAULT 'active',
      voided_at INTEGER
    )
  ''');

  sqlite.execute('''
    CREATE TABLE stock_adjustment (
      id TEXT NOT NULL PRIMARY KEY,
      ref_no TEXT NOT NULL,
      product_id TEXT NOT NULL,
      previous_quantity REAL NOT NULL,
      new_quantity REAL NOT NULL,
      quantity_change REAL NOT NULL,
      reason TEXT NOT NULL,
      operator_id TEXT NOT NULL,
      created_at INTEGER NOT NULL
    )
  ''');

  sqlite.execute('''
    CREATE TABLE outbox_event (
      id TEXT NOT NULL PRIMARY KEY,
      event_type TEXT NOT NULL,
      aggregate_type TEXT NOT NULL,
      aggregate_id TEXT NOT NULL,
      payload TEXT NOT NULL,
      created_at INTEGER NOT NULL
    )
  ''');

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
      created_at INTEGER NOT NULL
    )
  ''');

  sqlite.execute('''
    CREATE TABLE product_category (
      id TEXT NOT NULL PRIMARY KEY,
      name TEXT NOT NULL,
      sort_order INTEGER NOT NULL DEFAULT 0,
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
      created_at INTEGER NOT NULL
    )
  ''');

  sqlite.execute('PRAGMA user_version = 3');
  return sqlite;
}

void main() {
  group('schema v4 to v5 migration', () {
    test('renames operator_id to created_by, adds status and creator columns',
        () async {
      final sqlite = _openV4Database();

      sqlite.execute(
        'INSERT INTO sale (id, ref_no, created_at, operator_id, total_amount, sale_status) '
        'VALUES (?, ?, ?, ?, ?, ?)',
        ['s1', 'SALE-1-1', 1700000000, 'op1', 1200, 'active'],
      );
      sqlite.execute(
        'INSERT INTO receiving (id, ref_no, created_at, operator_id, notes) '
        'VALUES (?, ?, ?, ?, ?)',
        ['r1', 'RECV-1-1', 1700000000, 'op1', 'notes'],
      );
      sqlite.execute(
        'INSERT INTO stock_adjustment '
        '(id, ref_no, product_id, previous_quantity, new_quantity, quantity_change, reason, operator_id, created_at) '
        'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
        ['a1', 'ADJ-1-1', 'p1', 10.0, 5.0, -5.0, 'damaged', 'op1', 1700000000],
      );
      sqlite.execute(
        'INSERT INTO product '
        '(id, name, category_id, unit_id, cost_price, selling_price, allow_price_override, low_stock_threshold, is_active, expiry_date, created_at) '
        'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
        ['p1', 'Milk', null, 'u1', 40, 50, 0, null, 1, null, 1700000000],
      );

      final db = AppDatabase.forTesting(NativeDatabase.opened(sqlite));

      final saleColumns = await db.customSelect('PRAGMA table_info(sale)').get();
      final saleCols = saleColumns.map((r) => r.data['name']).toSet();
      expect(saleCols, contains('created_by'));
      expect(saleCols, isNot(contains('operator_id')));

      final saleCreatedBy = (await db.customSelect(
        'SELECT created_by FROM sale WHERE id = ?',
        variables: [Variable('s1')],
      ).getSingle())
          .read<String>('created_by');
      expect(saleCreatedBy, 'op1');

      final receivingCreatedBy = (await db.customSelect(
        'SELECT created_by FROM receiving WHERE id = ?',
        variables: [Variable('r1')],
      ).getSingle())
          .read<String>('created_by');
      expect(receivingCreatedBy, 'op1');

      final adjustmentCreatedBy = (await db.customSelect(
        'SELECT created_by FROM stock_adjustment WHERE id = ?',
        variables: [Variable('a1')],
      ).getSingle())
          .read<String>('created_by');
      expect(adjustmentCreatedBy, 'op1');

      final productCreatedBy = (await db.customSelect(
        'SELECT created_by FROM product WHERE id = ?',
        variables: [Variable('p1')],
      ).getSingle())
          .read<String?>('created_by');
      expect(productCreatedBy, isNull);

      await db.into(db.outboxEvent).insert(OutboxEventCompanion.insert(
        id: 'e1',
        eventType: 'sale_created',
        aggregateType: 'sale',
        aggregateId: 's1',
        payload: '{}',
        createdAt: Value(DateTime.now()),
      ));
      final event = await (db.select(db.outboxEvent)..where((e) => e.id.equals('e1')))
          .getSingle();
      expect(event.status, 'pending');

      await db.close();
    });
  });

  group('schema v3 to v4 migration', () {
    test('backfills suppliers from "Supplier: <name>" notes lines', () async {
      final sqlite = _openV3Database();

      sqlite.execute(
        'INSERT INTO receiving (id, ref_no, created_at, operator_id, notes) '
        'VALUES (?, ?, ?, ?, ?)',
        ['r1', 'RECV-1', 1700000000, 'op1', 'Supplier: Acme\nNeed to reorder soon'],
      );
      sqlite.execute(
        'INSERT INTO receiving (id, ref_no, created_at, operator_id, notes) '
        'VALUES (?, ?, ?, ?, ?)',
        ['r2', 'RECV-2', 1700000001, 'op1', 'No supplier here'],
      );
      sqlite.execute(
        'INSERT INTO receiving (id, ref_no, created_at, operator_id, notes) '
        'VALUES (?, ?, ?, ?, ?)',
        ['r3', 'RECV-3', 1700000002, 'op1', 'Supplier:  '],
      );

      final db = AppDatabase.forTesting(NativeDatabase.opened(sqlite));

      final suppliers = await (db.select(db.supplier)).get();
      expect(suppliers, hasLength(1));
      expect(suppliers.single.name, 'Acme');

      final r1 = await (db.select(db.receiving)..where((r) => r.id.equals('r1')))
          .getSingle();
      expect(r1.supplierId, suppliers.single.id);
      expect(r1.notes, 'Need to reorder soon');

      final r2 = await (db.select(db.receiving)..where((r) => r.id.equals('r2')))
          .getSingle();
      expect(r2.supplierId, isNull);
      expect(r2.notes, 'No supplier here');

      final r3 = await (db.select(db.receiving)..where((r) => r.id.equals('r3')))
          .getSingle();
      expect(r3.supplierId, isNull);

      await db.close();
    });

    test('backfills suppliers when notes precede the supplier line', () async {
      final sqlite = _openV3Database();

      sqlite.execute(
        'INSERT INTO receiving (id, ref_no, created_at, operator_id, notes) '
        'VALUES (?, ?, ?, ?, ?)',
        ['r1', 'RECV-1', 1700000000, 'op1', 'Reorder next week\nSupplier: Acme'],
      );

      final db = AppDatabase.forTesting(NativeDatabase.opened(sqlite));

      final suppliers = await (db.select(db.supplier)).get();
      expect(suppliers, hasLength(1));
      expect(suppliers.single.name, 'Acme');

      final r1 = await (db.select(db.receiving)..where((r) => r.id.equals('r1')))
          .getSingle();
      expect(r1.supplierId, suppliers.single.id);
      expect(r1.notes, 'Reorder next week');

      await db.close();
    });

    test('reuses an existing supplier row when notes match an existing name',
        () async {
      final sqlite = _openV3Database();

      sqlite.execute(
        'INSERT INTO receiving (id, ref_no, created_at, operator_id, notes) '
        'VALUES (?, ?, ?, ?, ?)',
        ['r1', 'RECV-1', 1700000000, 'op1', 'Supplier: Acme'],
      );
      sqlite.execute(
        'INSERT INTO receiving (id, ref_no, created_at, operator_id, notes) '
        'VALUES (?, ?, ?, ?, ?)',
        ['r2', 'RECV-2', 1700000001, 'op1', 'Supplier:  ACME'],
      );

      final db = AppDatabase.forTesting(NativeDatabase.opened(sqlite));

      final suppliers = await (db.select(db.supplier)).get();
      expect(suppliers, hasLength(1));
      expect(suppliers.single.name, 'Acme');

      final r1 = await (db.select(db.receiving)..where((r) => r.id.equals('r1')))
          .getSingle();
      final r2 = await (db.select(db.receiving)..where((r) => r.id.equals('r2')))
          .getSingle();
      expect(r1.supplierId, suppliers.single.id);
      expect(r2.supplierId, suppliers.single.id);

      await db.close();
    });
  });
}
