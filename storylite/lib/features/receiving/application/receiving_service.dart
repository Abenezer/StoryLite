import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/database.dart';
import '../../../core/services/actor_resolver.dart';
import '../../../core/services/outbox_service.dart';
import '../../../core/services/stock_batch_service.dart';
import '../../../core/services/counterparty_service.dart';
import '../../../core/utils/ref_no.dart';
import '../../items/application/item_service.dart';

const _uuid = Uuid();

class ReceivingInput {
  final String? itemId;
  final String? itemName;
  final String? categoryId;
  final String unitId;
  final double quantity;
  final int costPrice;
  final DateTime? expiryDate;

  ReceivingInput({
    this.itemId,
    this.itemName,
    this.categoryId,
    required this.unitId,
    required this.quantity,
    required this.costPrice,
    this.expiryDate,
  });
}

class ReceivingService {
  final AppDatabase _db;
  final OutboxService _outboxService;
  final ItemService _itemService;
  final ActorResolver _actors;

  ReceivingService(this._db, this._outboxService, this._itemService)
      : _actors = ActorResolver(_db);

  Future<ReceivingData> receiveItems({
    required String createdBy,
    required List<ReceivingInput> items,
    String? notes,
    String? supplier,
    DateTime? receivingDate,
  }) async {
    final receivingId = _uuid.v7();
    ReceivingData? result;

    await _db.transaction(() async {
      final deviceId = await _actors.deviceId();
      final refNo = await generateRefNo(_db, deviceId, 'receiving');

      String? supplierId;
      if (supplier != null && supplier.trim().isNotEmpty) {
        supplierId = (await CounterpartyService(_db).resolveOrCreateSupplier(supplier, createdBy: createdBy)).id;
      }

      await _db.into(_db.receiving).insert(ReceivingCompanion.insert(
        id: receivingId,
        refNo: refNo,
        createdBy: createdBy,
        supplierId: Value(supplierId),
        receivingDate: receivingDate != null ? Value(receivingDate) : const Value.absent(),
        notes: notes != null && notes.isNotEmpty
            ? Value(notes)
            : const Value.absent(),
      ));

      int totalCost = 0;

      for (final item in items) {
        final unit = await _itemService.getUnit(item.unitId);
        final unitName = unit?.name ?? '';
        final unitSymbol = unit?.symbol ?? '';
        totalCost += (item.costPrice * item.quantity).round();

        String itemId;
        String itemName;

        if (item.itemId != null) {
          itemId = item.itemId!;
          final existingItem = await _itemService.getItem(item.itemId!);
          itemName = existingItem?.name ?? item.itemName ?? '';

          // Update the item master cost to the latest received cost so
          // future receivings default to the most recent unit cost.
          await (_db.update(_db.item)..where((p) => p.id.equals(itemId)))
              .write(ItemCompanion(costPrice: Value(item.costPrice)));
        } else {
          itemId = _uuid.v7();
          itemName = item.itemName ?? '';

          await _db.into(_db.item).insert(ItemCompanion.insert(
            id: itemId,
            name: itemName,
            categoryId: item.categoryId != null ? Value(item.categoryId!) : const Value.absent(),
            unitId: item.unitId,
            costPrice: item.costPrice,
            sellingPrice: 0,
            createdBy: createdBy.isEmpty ? const Value.absent() : Value(createdBy),
            createdByName: await _actors.actorName(createdBy).then((n) => n != null ? Value(n) : const Value.absent()),
          ));

          await _db.into(_db.outboxEvent).insert(_outboxService.createEvent(
            eventType: 'item_created',
            aggregateType: 'item',
            aggregateId: itemId,
            payload: {'name': itemName},
            actorId: createdBy.isEmpty ? null : createdBy,
            actorName: await _actors.actorName(createdBy),
            deviceId: deviceId,
          ));
        }

        final receivingItemId = _uuid.v7();
        await _db.into(_db.receivingItem).insert(ReceivingItemCompanion.insert(
          id: receivingItemId,
          receivingId: receivingId,
          itemId: itemId,
          itemName: itemName,
          quantity: item.quantity,
          costPrice: item.costPrice,
          unitId: item.unitId,
          unitName: unitName,
          unitSymbol: unitSymbol,
        ));

        await _db.into(_db.stockMovement).insert(StockMovementCompanion.insert(
          id: _uuid.v7(),
          itemId: itemId,
          quantityChange: item.quantity,
          type: 'receiving',
          referenceType: 'receiving',
          referenceId: receivingId,
        ));

        await StockBatchService(_db).createBatch(
          itemId: itemId,
          quantity: item.quantity,
          unitCost: item.costPrice,
          sourceTransactionId: receivingId,
          receivingItemId: receivingItemId,
          expiryDate: item.expiryDate,
        );
      }

      await _db.into(_db.outboxEvent).insert(_outboxService.createEvent(
        eventType: 'receiving_created',
        aggregateType: 'receiving',
        aggregateId: receivingId,
        payload: {'refNo': refNo},
        actorId: createdBy,
        actorName: await _actors.actorName(createdBy),
        deviceId: deviceId,
        detail: {'totalCost': totalCost},
      ));

      result = await ((_db.select(_db.receiving)..where((r) => r.id.equals(receivingId)))).getSingle();
    });

    return result!;
  }

  Future<List<ReceivingData>> getReceivings() async {
    return (_db.select(_db.receiving)..orderBy([(r) => OrderingTerm(expression: r.createdAt, mode: OrderingMode.desc)])).get();
  }

  Future<ReceivingData?> getReceiving(String id) async {
    return (_db.select(_db.receiving)..where((r) => r.id.equals(id))).getSingleOrNull();
  }

  Future<List<ReceivingItemData>> getReceivingItems(String receivingId) async {
    return (_db.select(_db.receivingItem)..where((ri) => ri.receivingId.equals(receivingId))).get();
  }
}
