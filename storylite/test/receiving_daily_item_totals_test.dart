import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:uuid/uuid.dart';

import 'package:storylite/core/database/database.dart';
import 'package:storylite/core/services/outbox_service.dart';
import 'package:storylite/features/receiving/application/receiving_service.dart';
import 'package:storylite/features/items/application/item_service.dart';

const _uuid = Uuid();

void main() {
  late AppDatabase db;
  late ReceivingService receivingService;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    receivingService = ReceivingService(db, OutboxService(db), ItemService(db));
  });

  tearDown(() async {
    await db.close();
  });

  group('getDailyReceivingItemTotals', () {
    test('merges items across receivings per day by the receiving date', () async {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final yesterday = today.subtract(const Duration(days: 1));

      await _insertReceiving(
        db,
        'r1',
        receivingDate: today.add(const Duration(hours: 10)),
        items: [
          ('p1', 'Milk', 2.0, 'pc', 100),
          ('p2', 'Sugar', 1.0, 'kg', 50),
        ],
      );
      await _insertReceiving(
        db,
        'r2',
        receivingDate: today.add(const Duration(hours: 11)),
        items: [('p1', 'Milk', 3.0, 'pc', 100)],
      );
      await _insertReceiving(
        db,
        'r3',
        receivingDate: yesterday.add(const Duration(hours: 9)),
        items: [('p2', 'Sugar', 4.0, 'kg', 50)],
      );

      final endExclusive = today.add(const Duration(days: 1));
      final totals = await receivingService.getDailyReceivingItemTotals(
        start: yesterday,
        endExclusive: endExclusive,
      );

      final todayKey = _dayKey(today);
      final yesterdayKey = _dayKey(yesterday);

      expect(totals.keys, containsAll([todayKey, yesterdayKey]));

      final todayRows = totals[todayKey]!;
      expect(todayRows, hasLength(2));
      // Sorted by cost value desc: Milk (500) before Sugar (50).
      expect(todayRows[0].itemName, 'Milk');
      expect(todayRows[0].quantity, 5.0); // 2 + 3 merged
      expect(todayRows[0].costValue, 500); // 200 + 300
      expect(todayRows[1].itemName, 'Sugar');
      expect(todayRows[1].quantity, 1.0);
      expect(todayRows[1].costValue, 50);

      final yesterdayRows = totals[yesterdayKey]!;
      expect(yesterdayRows.single.itemName, 'Sugar');
      expect(yesterdayRows.single.quantity, 4.0);
      expect(yesterdayRows.single.costValue, 200);
    });

    test('attributes a receiving without a receiving date to its created day',
        () async {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final yesterday = today.subtract(const Duration(days: 1));

      // No receivingDate set → falls back to createdAt (yesterday).
      await _insertReceiving(
        db,
        'r1',
        createdAt: yesterday.add(const Duration(hours: 8)),
        items: [('p1', 'Milk', 2.0, 'pc', 100)],
      );

      final endExclusive = today.add(const Duration(days: 1));
      final totals = await receivingService.getDailyReceivingItemTotals(
        start: yesterday,
        endExclusive: endExclusive,
      );

      expect(totals.keys, [_dayKey(yesterday)]);
      expect(totals[_dayKey(yesterday)]!.single.itemName, 'Milk');
      expect(totals[_dayKey(yesterday)]!.single.costValue, 200);
    });

    test('excludes receivings outside the requested window', () async {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final yesterday = today.subtract(const Duration(days: 1));
      final tomorrow = today.add(const Duration(days: 1));

      await _insertReceiving(
        db,
        'in',
        receivingDate: today.add(const Duration(hours: 9)),
        items: [('p1', 'Milk', 1.0, 'pc', 100)],
      );
      await _insertReceiving(
        db,
        'out-tomorrow',
        receivingDate: tomorrow.add(const Duration(hours: 9)),
        items: [('p1', 'Milk', 2.0, 'pc', 200)],
      );
      await _insertReceiving(
        db,
        'out-before',
        receivingDate: yesterday.subtract(const Duration(days: 1)).add(const Duration(hours: 9)),
        items: [('p2', 'Sugar', 3.0, 'kg', 300)],
      );

      final endExclusive = today.add(const Duration(days: 1));
      final totals = await receivingService.getDailyReceivingItemTotals(
        start: yesterday,
        endExclusive: endExclusive,
      );

      expect(totals.keys, [_dayKey(today)]);
      expect(totals[_dayKey(today)]!.single.itemName, 'Milk');
      expect(totals[_dayKey(today)]!.single.costValue, 100);
    });
  });
}

Future<void> _insertReceiving(
  AppDatabase db,
  String id, {
  DateTime? receivingDate,
  DateTime? createdAt,
  required List<(String itemId, String name, double qty, String symbol, int costPrice)> items,
}) async {
  await db.into(db.receiving).insert(ReceivingCompanion.insert(
    id: id,
    refNo: 'RCV-$id',
    createdAt: Value(createdAt ?? DateTime.now()),
    receivingDate: receivingDate != null ? Value(receivingDate) : const Value.absent(),
    createdBy: 'owner1',
  ));
  for (final (itemId, name, qty, symbol, costPrice) in items) {
    await db.into(db.receivingItem).insert(ReceivingItemCompanion.insert(
      id: _uuid.v7(),
      receivingId: id,
      itemId: itemId,
      itemName: name,
      quantity: qty,
      costPrice: costPrice,
      unitId: 'u-$symbol',
      unitName: '$symbol unit',
      unitSymbol: symbol,
    ));
  }
}

String _dayKey(DateTime dt) {
  return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
}
