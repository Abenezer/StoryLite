import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';

import 'package:storylite/core/database/database.dart';
import 'package:storylite/core/services/outbox_service.dart';
import 'package:storylite/core/services/stock_batch_service.dart';
import 'package:storylite/features/inventory/application/stock_service.dart';
import 'package:storylite/features/items/application/item_service.dart';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.into(db.settings).insert(SettingsCompanion.insert(
          key: 'deviceId',
          value: '1',
        ));
    await db.into(db.user).insert(UserCompanion.insert(
          id: 'u1',
          name: 'Owner',
          pinHash: 'x',
          salt: 'y',
          role: 'owner',
        ));
    await db.into(db.unit).insert(UnitCompanion.insert(
          id: 'u1',
          name: 'Kilogram',
          symbol: 'kg',
          allowsDecimals: const Value(false),
        ));
  });

  tearDown(() async {
    await db.close();
  });

  test('initial stock opens a batch at cost and books an adjustment',
      () async {
    final service = ItemService(db);
    final item = await service.createItem(
      name: 'Sugar',
      unitId: 'u1',
      costPrice: 3000,
      sellingPrice: 5000,
      initialStock: 5,
      createdBy: 'u1',
    );

    // On-hand reflects the initial stock via the opened batch.
    final batchService = StockBatchService(db);
    expect(await batchService.getQuantityOnHand(item.id), 5);
    final batches = await batchService.getOpenBatches(item.id);
    expect(batches, hasLength(1));
    expect(batches.single.unitCost, 3000);
    expect(batches.single.remainingQuantity, 5);

    // The movement history shows an "Initial stock" adjustment.
    final stockService = StockService(db, OutboxService(db));
    final movements = await stockService.getMovements(item.id);
    expect(movements, hasLength(1));
    expect(movements.single.type, 'adjustment');
    expect(movements.single.quantityChange, 5);

    final adjustments = await stockService.getAdjustments();
    expect(adjustments, hasLength(1));
    expect(adjustments.single.reason, 'Initial stock');
    expect(adjustments.single.previousQuantity, 0);
    expect(adjustments.single.newQuantity, 5);

    // Both the item-created and stock-adjusted outbox events are written.
    final eventTypes = (await (db.select(db.outboxEvent)).get())
        .map((e) => e.eventType)
        .toSet();
    expect(eventTypes, contains('item_created'));
    expect(eventTypes, contains('stock_adjusted'));
  });

  test('zero / empty initial stock books no adjustment and no batch',
      () async {
    final service = ItemService(db);
    final item = await service.createItem(
      name: 'Rice',
      unitId: 'u1',
      costPrice: 2000,
      sellingPrice: 4000,
      createdBy: 'u1',
    );

    expect(await StockBatchService(db).getQuantityOnHand(item.id), 0);
    final movements = await StockService(db, OutboxService(db))
        .getMovements(item.id);
    expect(movements, isEmpty);
    expect(await StockService(db, OutboxService(db)).getAdjustments(), isEmpty);
  });
}
