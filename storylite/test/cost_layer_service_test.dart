import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:uuid/uuid.dart';

import 'package:storylite/core/database/database.dart';
import 'package:storylite/core/services/cost_layer_service.dart';

const _uuid = Uuid();

void main() {
  late AppDatabase db;
  late CostLayerService service;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    service = CostLayerService(db);
  });

  tearDown(() async {
    await db.close();
  });

  group('InventoryCostLayer CRUD', () {
    test('createLayer inserts a cost layer', () async {
      await _seedProduct(db, id: 'p1', name: 'Sugar');

      await service.createLayer(
        productId: 'p1',
        quantity: 100,
        unitCost: 4000,
        sourceTransactionId: 'tx-1',
      );

      final layers = await service.getProductLayers('p1');
      expect(layers, hasLength(1));
      expect(layers.first.productId, 'p1');
      expect(layers.first.originalQuantity, 100);
      expect(layers.first.remainingQuantity, 100);
      expect(layers.first.unitCost, 4000);
      expect(layers.first.sourceTransactionId, 'tx-1');
    });

    test('originalQuantity and unitCost are immutable', () async {
      await _seedProduct(db, id: 'p1', name: 'Sugar');

      await service.createLayer(
        productId: 'p1',
        quantity: 100,
        unitCost: 4000,
        sourceTransactionId: 'tx-1',
      );

      await service.consumeLayers(productId: 'p1', quantity: 30);

      final layers = await service.getProductLayers('p1');
      final layer = layers.first;

      expect(layer.originalQuantity, 100);
      expect(layer.unitCost, 4000);
      expect(layer.remainingQuantity, 70);
    });

    test('fully consumed layer keeps remainingQuantity=0', () async {
      await _seedProduct(db, id: 'p1', name: 'Sugar');

      await service.createLayer(
        productId: 'p1',
        quantity: 100,
        unitCost: 4000,
        sourceTransactionId: 'tx-1',
      );

      await service.consumeLayers(productId: 'p1', quantity: 100);

      final layers = await service.getProductLayers('p1');
      expect(layers, hasLength(1));
      expect(layers.first.remainingQuantity, 0);
    });
  });

  group('FIFO consumption', () {
    test('consumes from single layer', () async {
      await _seedProduct(db, id: 'p1', name: 'Sugar');

      await service.createLayer(
        productId: 'p1',
        quantity: 100,
        unitCost: 4000,
        sourceTransactionId: 'tx-1',
      );

      final consumed = await service.consumeLayers(
        productId: 'p1',
        quantity: 30,
      );

      expect(consumed, hasLength(1));
      expect(consumed.first.unitCost, 4000);
      expect(consumed.first.consumedQuantity, 30);
      expect(consumed.first.consumedCost, 120000);

      final layers = await service.getProductLayers('p1');
      expect(layers.first.remainingQuantity, 70);
    });

    test('consumes from oldest layer first', () async {
      await _seedProduct(db, id: 'p1', name: 'Sugar');

      await service.createLayer(
        productId: 'p1',
        quantity: 100,
        unitCost: 4000,
        sourceTransactionId: 'tx-1',
      );

      await service.createLayer(
        productId: 'p1',
        quantity: 50,
        unitCost: 4500,
        sourceTransactionId: 'tx-2',
      );

      final consumed = await service.consumeLayers(
        productId: 'p1',
        quantity: 80,
      );

      expect(consumed, hasLength(1));
      expect(consumed.first.unitCost, 4000);
      expect(consumed.first.consumedQuantity, 80);
      expect(consumed.first.consumedCost, 320000);

      final layers = await service.getProductLayers('p1');
      expect(layers[0].remainingQuantity, 20);
      expect(layers[1].remainingQuantity, 50);
    });

    test('consumes from oldest layer first (different order check)', () async {
      await _seedProduct(db, id: 'p1', name: 'Sugar');

      await service.createLayer(
        productId: 'p1',
        quantity: 10,
        unitCost: 4000,
        sourceTransactionId: 'tx-1',
      );

      await service.createLayer(
        productId: 'p1',
        quantity: 20,
        unitCost: 4500,
        sourceTransactionId: 'tx-2',
      );

      await service.createLayer(
        productId: 'p1',
        quantity: 30,
        unitCost: 5000,
        sourceTransactionId: 'tx-3',
      );

      final consumed = await service.consumeLayers(
        productId: 'p1',
        quantity: 35,
      );

      expect(consumed, hasLength(3));
      expect(consumed[0].layerId, isNotEmpty);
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

    test('consumes entire older layer before touching newer', () async {
      await _seedProduct(db, id: 'p1', name: 'Sugar');

      await service.createLayer(
        productId: 'p1',
        quantity: 30,
        unitCost: 5000,
        sourceTransactionId: 'tx-old',
      );

      await service.createLayer(
        productId: 'p1',
        quantity: 40,
        unitCost: 6000,
        sourceTransactionId: 'tx-new',
      );

      await service.consumeLayers(productId: 'p1', quantity: 30);

      final layers = await service.getProductLayers('p1');
      expect(layers[0].remainingQuantity, 0);
      expect(layers[1].remainingQuantity, 40);
    });
  });

  group('Insufficient cost layers', () {
    test('throws when no layers exist', () async {
      await _seedProduct(db, id: 'p1', name: 'Sugar');

      await db.into(db.stock).insert(StockCompanion.insert(
            productId: 'p1',
            quantityOnHand: 100,
          ));

      expect(
        () => service.consumeLayers(productId: 'p1', quantity: 10),
        throwsA(isA<Exception>().having(
          (e) => e.toString(),
          'message',
          contains('Insufficient cost layers'),
        )),
      );
    });

    test('throws when quantity exceeds remaining layers', () async {
      await _seedProduct(db, id: 'p1', name: 'Sugar');

      await service.createLayer(
        productId: 'p1',
        quantity: 50,
        unitCost: 4000,
        sourceTransactionId: 'tx-1',
      );

      expect(
        () => service.consumeLayers(productId: 'p1', quantity: 100),
        throwsA(isA<Exception>().having(
          (e) => e.toString(),
          'message',
          contains('Insufficient cost layers'),
        )),
      );
    });
  });

  group('Inventory valuation', () {
    test('getInventoryValue returns total value', () async {
      await _seedProduct(db, id: 'p1', name: 'Sugar');
      await _seedProduct(db, id: 'p2', name: 'Salt');

      await service.createLayer(
        productId: 'p1',
        quantity: 100,
        unitCost: 4000,
        sourceTransactionId: 'tx-1',
      );

      await service.createLayer(
        productId: 'p1',
        quantity: 50,
        unitCost: 4500,
        sourceTransactionId: 'tx-2',
      );

      await service.createLayer(
        productId: 'p2',
        quantity: 30,
        unitCost: 2000,
        sourceTransactionId: 'tx-3',
      );

      final total = await service.getInventoryValue();
      expect(total, 100 * 4000 + 50 * 4500 + 30 * 2000);
    });

    test('getInventoryValue by product', () async {
      await _seedProduct(db, id: 'p1', name: 'Sugar');
      await _seedProduct(db, id: 'p2', name: 'Salt');

      await service.createLayer(
        productId: 'p1',
        quantity: 100,
        unitCost: 4000,
        sourceTransactionId: 'tx-1',
      );

      await service.createLayer(
        productId: 'p2',
        quantity: 30,
        unitCost: 2000,
        sourceTransactionId: 'tx-2',
      );

      final p1Value = await service.getInventoryValue(productId: 'p1');
      expect(p1Value, 100 * 4000);

      final p2Value = await service.getInventoryValue(productId: 'p2');
      expect(p2Value, 30 * 2000);
    });

    test('getInventoryValue excludes consumed layers', () async {
      await _seedProduct(db, id: 'p1', name: 'Sugar');

      await service.createLayer(
        productId: 'p1',
        quantity: 100,
        unitCost: 4000,
        sourceTransactionId: 'tx-1',
      );

      await service.createLayer(
        productId: 'p1',
        quantity: 50,
        unitCost: 4500,
        sourceTransactionId: 'tx-2',
      );

      await service.consumeLayers(productId: 'p1', quantity: 120);

      final value = await service.getInventoryValue();
      expect(value, 30 * 4500);
    });

    test('getInventoryValueByProduct returns per-product map', () async {
      await _seedProduct(db, id: 'p1', name: 'Sugar');
      await _seedProduct(db, id: 'p2', name: 'Salt');

      await service.createLayer(
        productId: 'p1',
        quantity: 100,
        unitCost: 4000,
        sourceTransactionId: 'tx-1',
      );

      await service.createLayer(
        productId: 'p2',
        quantity: 50,
        unitCost: 3000,
        sourceTransactionId: 'tx-2',
      );

      final map = await service.getInventoryValueByProduct();
      expect(map['p1'], 100 * 4000);
      expect(map['p2'], 50 * 3000);
    });
  });

  group('Restore layers (sale void)', () {
    test('restoreLayers returns consumed quantity back', () async {
      await _seedProduct(db, id: 'p1', name: 'Sugar');

      await service.createLayer(
        productId: 'p1',
        quantity: 100,
        unitCost: 4000,
        sourceTransactionId: 'tx-1',
      );

      await service.consumeLayers(productId: 'p1', quantity: 40);

      await service.restoreLayers(productId: 'p1', quantity: 40);

      final layers = await service.getProductLayers('p1');
      expect(layers.first.remainingQuantity, 100);
    });

    test('restoreLayers cannot exceed original quantity', () async {
      await _seedProduct(db, id: 'p1', name: 'Sugar');

      await service.createLayer(
        productId: 'p1',
        quantity: 100,
        unitCost: 4000,
        sourceTransactionId: 'tx-1',
      );

      await service.consumeLayers(productId: 'p1', quantity: 40);

      expect(
        () => service.restoreLayers(productId: 'p1', quantity: 70),
        throwsA(isA<Exception>().having(
          (e) => e.toString(),
          'message',
          contains('Cannot fully restore'),
        )),
      );
    });
  });

  group('End-to-end scenario', () {
    test('100@40 + 50@45, sell 120@60 = COGS 4900, Profit 2300', () async {
      await _seedProduct(db, id: 'p1', name: 'Sugar', sellingPrice: 6000);

      await service.createLayer(
        productId: 'p1',
        quantity: 100,
        unitCost: 4000,
        sourceTransactionId: 'tx-1',
      );

      await service.createLayer(
        productId: 'p1',
        quantity: 50,
        unitCost: 4500,
        sourceTransactionId: 'tx-2',
      );

      final initialValue = await service.getInventoryValue();
      expect(initialValue, 100 * 4000 + 50 * 4500);

      final consumed = await service.consumeLayers(
        productId: 'p1',
        quantity: 120,
      );

      final totalCogs = consumed.fold<int>(0, (sum, c) => sum + c.consumedCost);
      expect(totalCogs, 100 * 4000 + 20 * 4500);

      final revenue = 120 * 6000;
      final grossProfit = revenue - totalCogs;
      expect(grossProfit, 120 * 6000 - (100 * 4000 + 20 * 4500));

      final remainingValue = await service.getInventoryValue();
      expect(remainingValue, 30 * 4500);

      final layers = await service.getProductLayers('p1');
      expect(layers[0].remainingQuantity, 0);
      expect(layers[1].remainingQuantity, 30);
    });
  });

  group('Multiple products', () {
    test('FIFO is isolated per product', () async {
      await _seedProduct(db, id: 'p1', name: 'Sugar');
      await _seedProduct(db, id: 'p2', name: 'Salt');

      await service.createLayer(
        productId: 'p1',
        quantity: 100,
        unitCost: 4000,
        sourceTransactionId: 'tx-1',
      );

      await service.createLayer(
        productId: 'p2',
        quantity: 50,
        unitCost: 3000,
        sourceTransactionId: 'tx-2',
      );

      await service.consumeLayers(productId: 'p1', quantity: 30);

      final p1Layers = await service.getProductLayers('p1');
      expect(p1Layers.first.remainingQuantity, 70);

      final p2Layers = await service.getProductLayers('p2');
      expect(p2Layers.first.remainingQuantity, 50);
    });
  });
}

Future<void> _seedProduct(
  AppDatabase db, {
  required String id,
  required String name,
  int sellingPrice = 5000,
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
      ));
}
