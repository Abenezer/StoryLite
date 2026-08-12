import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:sqlite3/sqlite3.dart';

import 'package:storylite/core/database/database.dart';

/// Builds an in-memory database shaped like the app's schema version 3:
/// receiving and sale exist but have no supplier_id / customer_id columns, and
/// receiving.notes still holds the legacy `Supplier: <name>` lines.
Database _openV3Database() {
  final sqlite = sqlite3.openInMemory();

  sqlite.execute('''
    CREATE TABLE receiving (
      id TEXT NOT NULL PRIMARY KEY,
      ref_no TEXT NOT NULL,
      created_at INTEGER NOT NULL,
      receipt_date INTEGER,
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

  sqlite.execute('PRAGMA user_version = 3');
  return sqlite;
}

void main() {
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
