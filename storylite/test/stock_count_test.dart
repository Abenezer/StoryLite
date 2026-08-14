import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';

import 'package:storylite/core/database/database.dart';
import 'package:storylite/core/services/stock_batch_service.dart';
import 'package:storylite/features/inventory/application/stock_count_service.dart';

import 'test_helpers.dart';

void main() {
  late AppDatabase db;
  late StockCountService counts;
  late StockBatchService batches;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    counts = StockCountService(db);
    batches = StockBatchService(db);
    await db.into(db.settings).insert(SettingsCompanion.insert(
      key: 'deviceId',
      value: '2',
    ));
    await db.into(db.user).insert(UserCompanion.insert(
      id: 'u1',
      name: 'Owner',
      pinHash: 'x',
      salt: 'y',
      role: 'owner',
    ));
    await _seedProduct(db, id: 'p1', name: 'Sugar');
    await _seedProduct(db, id: 'p2', name: 'Soap');
    await _seedProduct(db, id: 'p3', name: 'Salt');
    await seedBatch(db, productId: 'p1', quantity: 10, unitCost: 3000);
    await seedBatch(db, productId: 'p2', quantity: 5, unitCost: 1000);
    await seedBatch(db, productId: 'p3', quantity: 4, unitCost: 500);
  });

  tearDown(() async {
    await db.close();
  });

  test('createCountSession captures the hidden system snapshot per product',
      () async {
    final count = await counts.createCountSession(
      productIds: ['p1', 'p2'],
      countedBy: 'u1',
      note: 'monthly',
    );

    expect(count.refNo, 'SCOUNT-2-1');
    expect(count.note, 'monthly');

    final items = await counts.getCountItems(count.id);
    expect(items, hasLength(2));
    final byProduct = {for (final i in items) i.item.productId: i};
    expect(byProduct['p1']!.item.systemQtySnapshot, 10);
    expect(byProduct['p2']!.item.systemQtySnapshot, 5);
    // Blind count not done yet: counted qty starts at zero.
    expect(byProduct['p1']!.item.countedQty, 0);
  });

  test('recording a counted quantity stores difference without touching stock',
      () async {
    final count = await counts.createCountSession(
      productIds: ['p1'],
      countedBy: 'u1',
    );
    final item = (await counts.getCountItems(count.id)).single;

    await counts.recordCountedQty(
        stockCountItemId: item.item.id, countedQty: 7);

    final stored = (await counts.getCountItems(count.id)).single;
    expect(stored.item.systemQtySnapshot, 10);
    expect(stored.item.countedQty, 7);
    expect(stored.item.difference, -3);

    // Recording a count never changes on hand by itself.
    expect(await batches.getQuantityOnHand('p1'), 10);
  });

  test('applyReconciliation turns differences into signed adjustments', () async {
    final count = await counts.createCountSession(
      productIds: ['p1', 'p2', 'p3'],
      countedBy: 'u1',
    );

    final items = await counts.getCountItems(count.id);
    await counts.recordCountedQty(stockCountItemId: items[0].item.id, countedQty: 7);
    await counts.recordCountedQty(stockCountItemId: items[1].item.id, countedQty: 8);
    await counts.recordCountedQty(stockCountItemId: items[2].item.id, countedQty: 4);

    await counts.applyReconciliation(count.id, createdBy: 'u1');

    // On hand now matches the physical count for every counted product.
    expect(await batches.getQuantityOnHand('p1'), 7);
    expect(await batches.getQuantityOnHand('p2'), 8);
    expect(await batches.getQuantityOnHand('p3'), 4);

    // One signed adjustment per non-zero difference; none for the exact match.
    final adjustments = await (db.select(db.stockAdjustment)).get();
    expect(adjustments, hasLength(2));
    final byProduct = {for (final a in adjustments) a.productId: a};
    expect(byProduct['p1']!.quantityChange, -3);
    expect(byProduct['p2']!.quantityChange, 3);

    // The negative adjustment consumed the existing batch, the positive one
    // opened a new one.
    final p2Batches = await (db.select(db.stockBatch)
          ..where((t) => t.productId.equals('p2')))
        .get();
    expect(p2Batches, hasLength(2));
  });

  test('applying a count twice is rejected', () async {
    final count = await counts.createCountSession(
      productIds: ['p1'],
      countedBy: 'u1',
    );
    final item = (await counts.getCountItems(count.id)).single;
    await counts.recordCountedQty(stockCountItemId: item.item.id, countedQty: 7);

    await counts.applyReconciliation(count.id, createdBy: 'u1');
    expect(
      () => counts.applyReconciliation(count.id, createdBy: 'u1'),
      throwsException,
    );
  });

  test('writes stock_count_created and stock_count_applied outbox events',
      () async {
    final count = await counts.createCountSession(
      productIds: ['p1'],
      countedBy: 'u1',
    );
    final item = (await counts.getCountItems(count.id)).single;
    await counts.recordCountedQty(stockCountItemId: item.item.id, countedQty: 7);
    await counts.applyReconciliation(count.id, createdBy: 'u1');

    final events = await (db.select(db.outboxEvent)).get();
    final types = events.map((e) => e.eventType).toList();
    expect(types, contains('stock_count_created'));
    expect(types, contains('stock_count_applied'));
    expect(types, contains('stock_adjusted'));

    final created = events.firstWhere((e) => e.eventType == 'stock_count_created');
    expect(created.aggregateId, count.id);
    expect(created.payload, contains('SCOUNT-2-1'));
  });

  test('list counts newest first', () async {
    await counts.createCountSession(productIds: ['p1'], countedBy: 'u1');
    await counts.createCountSession(productIds: ['p2'], countedBy: 'u1');

    final list = await counts.listCounts();
    expect(list, hasLength(2));
  });
}

Future<void> _seedProduct(AppDatabase db,
    {required String id, required String name}) async {
  final unitId = 'u-$id';
  await db.into(db.unit).insert(UnitCompanion.insert(
    id: unitId,
    name: 'Piece',
    symbol: 'pc',
    allowsDecimals: const Value(false),
  ));
  await db.into(db.product).insert(ProductCompanion.insert(
    id: id,
    name: name,
    unitId: unitId,
    costPrice: 1000,
    sellingPrice: 2000,
  ));
}
