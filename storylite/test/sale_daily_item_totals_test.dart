import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:uuid/uuid.dart';

import 'package:storylite/core/database/database.dart';
import 'package:storylite/core/services/outbox_service.dart';
import 'package:storylite/features/sales/application/sale_service.dart';

const _uuid = Uuid();

void main() {
  late AppDatabase db;
  late SaleService saleService;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    saleService = SaleService(db, OutboxService(db));
    await _seedItem(db, 'p1', 'Milk', 'pc');
    await _seedItem(db, 'p2', 'Sugar', 'kg');
  });

  tearDown(() async {
    await db.close();
  });

  group('getDailyItemTotals', () {
    test('merges items across active sales per day and excludes voided', () async {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final yesterday = today.subtract(const Duration(days: 1));

      // Today: two active sales + one voided sale.
      await _insertSale(
        db,
        's1',
        createdAt: today.add(const Duration(hours: 10)),
        total: 250,
        status: 'active',
        items: [
          ('p1', 'Milk', 2.0, 'pc', 200),
          ('p2', 'Sugar', 1.0, 'kg', 50),
        ],
      );
      await _insertSale(
        db,
        's2',
        createdAt: today.add(const Duration(hours: 11)),
        total: 300,
        status: 'active',
        items: [('p1', 'Milk', 3.0, 'pc', 300)],
      );
      await _insertSale(
        db,
        's3',
        createdAt: today.add(const Duration(hours: 12)),
        total: 500,
        status: 'voided',
        items: [('p2', 'Sugar', 10.0, 'kg', 500)],
      );

      // Yesterday: one active sale.
      await _insertSale(
        db,
        's4',
        createdAt: yesterday.add(const Duration(hours: 9)),
        total: 100,
        status: 'active',
        items: [('p2', 'Sugar', 4.0, 'kg', 100)],
      );

      final endExclusive = today.add(const Duration(days: 1));
      final totals = await saleService.getDailyItemTotals(
        start: yesterday,
        endExclusive: endExclusive,
      );

      final todayKey = _dayKey(today);
      final yesterdayKey = _dayKey(yesterday);

      expect(totals.keys, containsAll([todayKey, yesterdayKey]));

      // Today: Milk + Sugar only; the voided Sugar row is excluded.
      final todayRows = totals[todayKey]!;
      expect(todayRows, hasLength(2));
      // Sorted by revenue desc: Milk (500) before Sugar (50).
      expect(todayRows[0].itemName, 'Milk');
      expect(todayRows[0].quantity, 5.0); // 2 + 3 merged
      expect(todayRows[0].revenue, 500); // 200 + 300
      expect(todayRows[1].itemName, 'Sugar');
      expect(todayRows[1].quantity, 1.0);
      expect(todayRows[1].revenue, 50);

      final yesterdayRows = totals[yesterdayKey]!;
      expect(yesterdayRows.single.itemName, 'Sugar');
      expect(yesterdayRows.single.quantity, 4.0);
      expect(yesterdayRows.single.revenue, 100);
    });

    test('excludes sales outside the requested window', () async {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final yesterday = today.subtract(const Duration(days: 1));
      final tomorrow = today.add(const Duration(days: 1));

      await _insertSale(
        db,
        's-in',
        createdAt: today.add(const Duration(hours: 9)),
        total: 100,
        status: 'active',
        items: [('p1', 'Milk', 1.0, 'pc', 100)],
      );
      await _insertSale(
        db,
        's-out-tomorrow',
        createdAt: tomorrow.add(const Duration(hours: 9)),
        total: 200,
        status: 'active',
        items: [('p1', 'Milk', 2.0, 'pc', 200)],
      );
      await _insertSale(
        db,
        's-out-before',
        createdAt: yesterday.subtract(const Duration(days: 1)).add(const Duration(hours: 9)),
        total: 300,
        status: 'active',
        items: [('p2', 'Sugar', 3.0, 'kg', 300)],
      );

      final endExclusive = today.add(const Duration(days: 1));
      final totals = await saleService.getDailyItemTotals(
        start: yesterday,
        endExclusive: endExclusive,
      );

      expect(totals.keys, [_dayKey(today)]);
      expect(totals[_dayKey(today)]!.single.itemName, 'Milk');
      expect(totals[_dayKey(today)]!.single.revenue, 100);
    });
  });
}

Future<void> _seedItem(AppDatabase db, String id, String name, String symbol) async {
  await db.into(db.item).insert(ItemCompanion.insert(
    id: id,
    name: name,
    unitId: 'u-$symbol',
    costPrice: 1000,
    sellingPrice: 2000,
  ));
}

Future<void> _insertSale(
  AppDatabase db,
  String id, {
  required DateTime createdAt,
  required int total,
  required String status,
  required List<(String itemId, String name, double qty, String symbol, int subtotal)> items,
}) async {
  await db.into(db.sale).insert(SaleCompanion.insert(
    id: id,
    refNo: 'SALE-$id',
    createdAt: Value(createdAt),
    createdBy: 'owner1',
    totalAmount: total,
    saleStatus: Value(status),
  ));
  for (final (itemId, name, qty, symbol, subtotal) in items) {
    await db.into(db.saleItem).insert(SaleItemCompanion.insert(
      id: _uuid.v7(),
      saleId: id,
      itemId: itemId,
      itemName: name,
      quantity: qty,
      unitPrice: subtotal,
      costPrice: 1000,
      subtotal: subtotal,
      unitId: 'u-$symbol',
      unitName: '$symbol unit',
      unitSymbol: symbol,
    ));
  }
}

String _dayKey(DateTime dt) {
  return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
}
