import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:uuid/uuid.dart';

import 'package:storylite/core/database/database.dart';
import 'package:storylite/core/services/stock_batch_service.dart';

const _uuid = Uuid();

void main() {
  late AppDatabase db;
  late StockBatchService service;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    service = StockBatchService(db);
  });

  tearDown(() async {
    await db.close();
  });

  group('StockBatch CRUD', () {
    test('createBatch inserts a batch', () async {
      await _seedProduct(db, id: 'p1', name: 'Sugar');

      await service.createBatch(
        productId: 'p1',
        quantity: 100,
        unitCost: 4000,
        sourceTransactionId: 'tx-1',
      );

      final batches = await service.getOpenBatches('p1');
      expect(batches, hasLength(1));
      expect(batches.first.productId, 'p1');
      expect(batches.first.originalQuantity, 100);
      expect(batches.first.remainingQuantity, 100);
      expect(batches.first.unitCost, 4000);
      expect(batches.first.sourceTransactionId, 'tx-1');
    });

    test('createBatch stores expiry and receiving item link', () async {
      await _seedProduct(db, id: 'p1', name: 'Sugar');

      final expiry = DateTime(2026, 12, 31);
      await service.createBatch(
        productId: 'p1',
        quantity: 100,
        unitCost: 4000,
        sourceTransactionId: 'tx-1',
        receivingItemId: 'ri-1',
        expiryDate: expiry,
      );

      final batches = await service.getOpenBatches('p1');
      expect(batches.first.receivingItemId, 'ri-1');
      expect(batches.first.expiryDate, expiry);
    });

    test('originalQuantity and unitCost are immutable', () async {
      await _seedProduct(db, id: 'p1', name: 'Sugar');

      await service.createBatch(
        productId: 'p1',
        quantity: 100,
        unitCost: 4000,
        sourceTransactionId: 'tx-1',
      );

      await service.consumeBatches(productId: 'p1', quantity: 30);

      final batches = await service.getOpenBatches('p1');
      final batch = batches.first;

      expect(batch.originalQuantity, 100);
      expect(batch.unitCost, 4000);
      expect(batch.remainingQuantity, 70);
    });

    test('fully consumed batch keeps remainingQuantity=0', () async {
      await _seedProduct(db, id: 'p1', name: 'Sugar');

      await service.createBatch(
        productId: 'p1',
        quantity: 100,
        unitCost: 4000,
        sourceTransactionId: 'tx-1',
      );

      await service.consumeBatches(productId: 'p1', quantity: 100);

      final batches = await service.getOpenBatches('p1');
      expect(batches, isEmpty);
      final all = await (db.select(db.stockBatch)..where((t) => t.productId.equals('p1')))
          .get();
      expect(all.single.remainingQuantity, 0);
    });
  });

  group('FIFO consumption (no expiry tracked)', () {
    test('consumes from a single batch', () async {
      await _seedProduct(db, id: 'p1', name: 'Sugar');

      await service.createBatch(
        productId: 'p1',
        quantity: 100,
        unitCost: 4000,
        sourceTransactionId: 'tx-1',
      );

      final consumed = await service.consumeBatches(
        productId: 'p1',
        quantity: 30,
      );

      expect(consumed, hasLength(1));
      expect(consumed.first.unitCost, 4000);
      expect(consumed.first.consumedQuantity, 30);
      expect(consumed.first.consumedCost, 120000);

      expect(await service.getQuantityOnHand('p1'), 70);
    });

    test('consumes from the oldest received batch first', () async {
      await _seedProduct(db, id: 'p1', name: 'Sugar');

      await service.createBatch(
        productId: 'p1',
        quantity: 100,
        unitCost: 4000,
        sourceTransactionId: 'tx-1',
      );

      await service.createBatch(
        productId: 'p1',
        quantity: 50,
        unitCost: 4500,
        sourceTransactionId: 'tx-2',
      );

      final consumed = await service.consumeBatches(
        productId: 'p1',
        quantity: 80,
      );

      expect(consumed, hasLength(1));
      expect(consumed.first.unitCost, 4000);
      expect(consumed.first.consumedQuantity, 80);
      expect(consumed.first.consumedCost, 320000);

      final batches = await service.getOpenBatches('p1');
      expect(batches[0].remainingQuantity, 20);
      expect(batches[1].remainingQuantity, 50);
    });

    test('spans batches oldest-first', () async {
      await _seedProduct(db, id: 'p1', name: 'Sugar');

      await service.createBatch(
        productId: 'p1',
        quantity: 10,
        unitCost: 4000,
        sourceTransactionId: 'tx-1',
      );

      await service.createBatch(
        productId: 'p1',
        quantity: 20,
        unitCost: 4500,
        sourceTransactionId: 'tx-2',
      );

      await service.createBatch(
        productId: 'p1',
        quantity: 30,
        unitCost: 5000,
        sourceTransactionId: 'tx-3',
      );

      final consumed = await service.consumeBatches(
        productId: 'p1',
        quantity: 35,
      );

      expect(consumed, hasLength(3));
      expect(consumed[0].batchId, isNotEmpty);
      expect(consumed[0].unitCost, 4000);
      expect(consumed[0].consumedQuantity, 10);
      expect(consumed[0].consumedCost, 40000);

      expect(consumed[1].unitCost, 4500);
      expect(consumed[1].consumedQuantity, 20);
      expect(consumed[1].consumedCost, 90000);

      expect(consumed[2].unitCost, 5000);
      expect(consumed[2].consumedQuantity, 5);
      expect(consumed[2].consumedCost, 25000);

      final totalCogs = consumed.fold<int>(0, (sum, c) => sum + c.consumedCost);
      expect(totalCogs, 155000);
    });

    test('consumes an entire older batch before touching newer', () async {
      await _seedProduct(db, id: 'p1', name: 'Sugar');

      await service.createBatch(
        productId: 'p1',
        quantity: 30,
        unitCost: 5000,
        sourceTransactionId: 'tx-old',
      );

      await service.createBatch(
        productId: 'p1',
        quantity: 40,
        unitCost: 6000,
        sourceTransactionId: 'tx-new',
      );

      await service.consumeBatches(productId: 'p1', quantity: 30);

      // The older batch is fully consumed (excluded from open batches), the
      // newer one is untouched.
      final open = await service.getOpenBatches('p1');
      expect(open, hasLength(1));
      expect(open.single.remainingQuantity, 40);
      expect(await service.getQuantityOnHand('p1'), 40);
    });
  });

  group('FEFO consumption (expiry tracked)', () {
    test('consumes the soonest-expiring batch first', () async {
      await _seedProduct(db, id: 'p1', name: 'Sugar', hasExpiryDate: true);

      await service.createBatch(
        productId: 'p1',
        quantity: 100,
        unitCost: 4000,
        sourceTransactionId: 'tx-1',
        expiryDate: DateTime(2027, 6, 1),
      );

      await service.createBatch(
        productId: 'p1',
        quantity: 50,
        unitCost: 4500,
        sourceTransactionId: 'tx-2',
        expiryDate: DateTime(2026, 6, 1),
      );

      final consumed = await service.consumeBatches(productId: 'p1', quantity: 30);

      expect(consumed, hasLength(1));
      expect(consumed.first.unitCost, 4500);
      expect(consumed.first.consumedQuantity, 30);
    });

    test('consumes batches without expiry last', () async {
      await _seedProduct(db, id: 'p1', name: 'Sugar', hasExpiryDate: true);

      // No expiry, received first.
      await service.createBatch(
        productId: 'p1',
        quantity: 100,
        unitCost: 4000,
        sourceTransactionId: 'tx-1',
      );

      await service.createBatch(
        productId: 'p1',
        quantity: 50,
        unitCost: 4500,
        sourceTransactionId: 'tx-2',
        expiryDate: DateTime(2026, 6, 1),
      );

      final consumed = await service.consumeBatches(productId: 'p1', quantity: 30);

      expect(consumed, hasLength(1));
      expect(consumed.first.unitCost, 4500);
    });

    test('flags consumption of an expired batch', () async {
      await _seedProduct(db, id: 'p1', name: 'Sugar', hasExpiryDate: true);

      await service.createBatch(
        productId: 'p1',
        quantity: 100,
        unitCost: 4000,
        sourceTransactionId: 'tx-1',
        expiryDate: DateTime(2020, 1, 1),
      );

      // FEFO exhausts the expired batch first.
      final consumed = await service.consumeBatches(productId: 'p1', quantity: 100);
      expect(consumed.single.expired, isTrue);

      await service.createBatch(
        productId: 'p1',
        quantity: 100,
        unitCost: 4000,
        sourceTransactionId: 'tx-2',
        expiryDate: DateTime.now().add(const Duration(days: 30)),
      );

      final fresh = await service.consumeBatches(productId: 'p1', quantity: 10);
      expect(fresh.single.expired, isFalse);
    });
  });

  group('Insufficient batches', () {
    test('throws when no batches exist', () async {
      await _seedProduct(db, id: 'p1', name: 'Sugar');

      expect(
        () => service.consumeBatches(productId: 'p1', quantity: 10),
        throwsA(isA<InsufficientStockException>().having(
          (e) => e.toString(),
          'message',
          contains('Insufficient stock'),
        )),
      );
    });

    test('throws when quantity exceeds on-hand', () async {
      await _seedProduct(db, id: 'p1', name: 'Sugar');

      await service.createBatch(
        productId: 'p1',
        quantity: 50,
        unitCost: 4000,
        sourceTransactionId: 'tx-1',
      );

      expect(
        () => service.consumeBatches(productId: 'p1', quantity: 100),
        throwsA(isA<InsufficientStockException>().having(
          (e) => e.toString(),
          'message',
          contains('Insufficient stock'),
        )),
      );
    });

    test('insufficient consume leaves batches untouched', () async {
      await _seedProduct(db, id: 'p1', name: 'Sugar');

      await service.createBatch(
        productId: 'p1',
        quantity: 50,
        unitCost: 4000,
        sourceTransactionId: 'tx-1',
      );

      await expectLater(
        service.consumeBatches(productId: 'p1', quantity: 100),
        throwsA(isA<InsufficientStockException>()),
      );

      expect(await service.getQuantityOnHand('p1'), 50);
    });
  });

  group('Inventory valuation', () {
    test('values remaining batches at cost', () async {
      await _seedProduct(db, id: 'p1', name: 'Sugar');
      await _seedProduct(db, id: 'p2', name: 'Salt');

      await service.createBatch(
        productId: 'p1',
        quantity: 100,
        unitCost: 4000,
        sourceTransactionId: 'tx-1',
      );

      await service.createBatch(
        productId: 'p1',
        quantity: 50,
        unitCost: 4500,
        sourceTransactionId: 'tx-2',
      );

      await service.createBatch(
        productId: 'p2',
        quantity: 30,
        unitCost: 2000,
        sourceTransactionId: 'tx-3',
      );

      await service.consumeBatches(productId: 'p1', quantity: 120);

      final map = await service.getInventoryValueByProduct();
      expect(map['p1'], 30 * 4500);
      expect(map['p2'], 30 * 2000);
    });
  });

  group('Restore batches (sale void)', () {
    test('restores exactly the consumed batches', () async {
      await _seedProduct(db, id: 'p1', name: 'Sugar');

      await service.createBatch(
        productId: 'p1',
        quantity: 100,
        unitCost: 4000,
        sourceTransactionId: 'tx-1',
      );

      await service.createBatch(
        productId: 'p1',
        quantity: 50,
        unitCost: 4500,
        sourceTransactionId: 'tx-2',
      );

      final consumed = await service.consumeBatches(productId: 'p1', quantity: 120);

      await service.restoreBatches(
        consumed
            .map((c) => BatchRestore(batchId: c.batchId, quantity: c.consumedQuantity))
            .toList(),
      );

      final batches = await service.getOpenBatches('p1');
      expect(batches[0].remainingQuantity, 100);
      expect(batches[1].remainingQuantity, 50);
    });

    test('cannot restore a batch beyond its original quantity', () async {
      await _seedProduct(db, id: 'p1', name: 'Sugar');

      final batchId = await service.createBatch(
        productId: 'p1',
        quantity: 100,
        unitCost: 4000,
        sourceTransactionId: 'tx-1',
      );

      await service.consumeBatches(productId: 'p1', quantity: 40);

      // Over-restoring clamps to originalQuantity instead of erroring.
      await service.restoreBatches(
        [BatchRestore(batchId: batchId, quantity: 70)],
      );

      final batches = await service.getOpenBatches('p1');
      expect(batches.first.remainingQuantity, 100);
    });
  });

  group('Expiry queries', () {
    test('getExpiringBatches returns open batches within the window', () async {
      await _seedProduct(db, id: 'p1', name: 'Milk', hasExpiryDate: true);

      final today = DateTime.now();
      final in5Days = DateTime(today.year, today.month, today.day)
          .add(const Duration(days: 5));
      final in10Days = DateTime(today.year, today.month, today.day)
          .add(const Duration(days: 10));
      final in60Days = DateTime(today.year, today.month, today.day)
          .add(const Duration(days: 60));

      await service.createBatch(
        productId: 'p1',
        quantity: 10,
        unitCost: 4000,
        sourceTransactionId: 'tx-1',
        expiryDate: in5Days,
      );
      await service.createBatch(
        productId: 'p1',
        quantity: 10,
        unitCost: 4000,
        sourceTransactionId: 'tx-2',
        expiryDate: in10Days,
      );
      await service.createBatch(
        productId: 'p1',
        quantity: 10,
        unitCost: 4000,
        sourceTransactionId: 'tx-3',
        expiryDate: in60Days,
      );

      // FEFO consumes the +5 days batch first, leaving +10 and +60 open.
      await service.consumeBatches(productId: 'p1', quantity: 10);

      final expiring = await service.getExpiringBatches(days: 30);
      expect(expiring, hasLength(1));
      expect(expiring.single.expiryDate, in10Days);
    });

    test('getSoonestExpiryByProduct returns the soonest open expiry', () async {
      await _seedProduct(db, id: 'p1', name: 'Milk', hasExpiryDate: true);
      await _seedProduct(db, id: 'p2', name: 'Salt');

      final today = DateTime.now();
      final in10Days = DateTime(today.year, today.month, today.day)
          .add(const Duration(days: 10));
      final in3Days = DateTime(today.year, today.month, today.day)
          .add(const Duration(days: 3));

      await service.createBatch(
        productId: 'p1',
        quantity: 10,
        unitCost: 4000,
        sourceTransactionId: 'tx-1',
        expiryDate: in10Days,
      );
      await service.createBatch(
        productId: 'p1',
        quantity: 10,
        unitCost: 4000,
        sourceTransactionId: 'tx-2',
        expiryDate: in3Days,
      );

      final map = await service.getSoonestExpiryByProduct();
      expect(map['p1'], in3Days);
      expect(map.containsKey('p2'), isFalse);
    });
  });

  group('End-to-end scenario', () {
    test('100@40 + 50@45, sell 120@60 = COGS 4900, Profit 2300', () async {
      await _seedProduct(db, id: 'p1', name: 'Sugar', sellingPrice: 6000);

      await service.createBatch(
        productId: 'p1',
        quantity: 100,
        unitCost: 4000,
        sourceTransactionId: 'tx-1',
      );

      await service.createBatch(
        productId: 'p1',
        quantity: 50,
        unitCost: 4500,
        sourceTransactionId: 'tx-2',
      );

      final consumed = await service.consumeBatches(
        productId: 'p1',
        quantity: 120,
      );

      final totalCogs = consumed.fold<int>(0, (sum, c) => sum + c.consumedCost);
      expect(totalCogs, 100 * 4000 + 20 * 4500);

      final revenue = 120 * 6000;
      final grossProfit = revenue - totalCogs;
      expect(grossProfit, 120 * 6000 - (100 * 4000 + 20 * 4500));

      final map = await service.getInventoryValueByProduct();
      expect(map['p1'], 30 * 4500);

      expect(await service.getQuantityOnHand('p1'), 30);
    });
  });

  group('Multiple products', () {
    test('consumption is isolated per product', () async {
      await _seedProduct(db, id: 'p1', name: 'Sugar');
      await _seedProduct(db, id: 'p2', name: 'Salt');

      await service.createBatch(
        productId: 'p1',
        quantity: 100,
        unitCost: 4000,
        sourceTransactionId: 'tx-1',
      );

      await service.createBatch(
        productId: 'p2',
        quantity: 50,
        unitCost: 3000,
        sourceTransactionId: 'tx-2',
      );

      await service.consumeBatches(productId: 'p1', quantity: 30);

      expect(await service.getQuantityOnHand('p1'), 70);
      expect(await service.getQuantityOnHand('p2'), 50);
    });
  });
}

Future<void> _seedProduct(
  AppDatabase db, {
  required String id,
  required String name,
  int sellingPrice = 5000,
  bool hasExpiryDate = false,
}) async {
  final unitId = _uuid.v7();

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
        costPrice: 0,
        sellingPrice: sellingPrice,
        hasExpiryDate: Value(hasExpiryDate),
      ));
}
