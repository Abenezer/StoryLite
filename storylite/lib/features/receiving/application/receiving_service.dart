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

  /// Bulk-fetch line items for many receivings at once, keyed by receiving id.
  /// Used by the recapped list to show per-document line items and totals.
  Future<Map<String, List<ReceivingItemData>>> getReceivingItemsForIds(
    List<String> ids,
  ) async {
    if (ids.isEmpty) return {};
    final rows = await (_db.select(
      _db.receivingItem,
    )..where((ri) => ri.receivingId.isIn(ids))).get();
    final map = <String, List<ReceivingItemData>>{};
    for (final row in rows) {
      map.putIfAbsent(row.receivingId, () => []).add(row);
    }
    return map;
  }

  /// Aggregated received-item totals within a date window, keyed by the
  /// receiving's calendar day string (`yyyy-MM-dd`). The day an item is
  /// attributed to is the receiving's `receivingDate` (or its `createdAt` when
  /// no receiving date was set), matching how the list groups by day. Each
  /// day's list merges line items by item (summed quantity and cost value)
  /// across all receivings that day.
  Future<Map<String, List<ReceivingDayItem>>> getDailyReceivingItemTotals({
    required DateTime start,
    required DateTime endExclusive,
  }) async {
    final receivings = await getReceivings();
    final inWindow = <ReceivingData>[];
    for (final r in receivings) {
      final date = r.receivingDate ?? r.createdAt;
      final day = DateTime(date.year, date.month, date.day);
      if (!day.isBefore(start) && day.isBefore(endExclusive)) {
        inWindow.add(r);
      }
    }
    if (inWindow.isEmpty) return {};

    final ids = inWindow.map((r) => r.id).toList();
    final items = await (_db.select(
      _db.receivingItem,
    )..where((ri) => ri.receivingId.isIn(ids))).get();

    final dateById = <String, DateTime>{
      for (final r in inWindow) r.id: (r.receivingDate ?? r.createdAt),
    };

    final merged = <String, Map<String, ReceivingDayItem>>{};
    for (final it in items) {
      final date = dateById[it.receivingId];
      if (date == null) continue;
      final key = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      final dayMap = merged.putIfAbsent(key, () => {});
      final value = (it.costPrice * it.quantity).round();
      final existing = dayMap[it.itemId];
      if (existing == null) {
        dayMap[it.itemId] = ReceivingDayItem(
          itemId: it.itemId,
          itemName: it.itemName,
          quantity: it.quantity,
          costValue: value,
          unitSymbol: it.unitSymbol,
        );
      } else {
        dayMap[it.itemId] = ReceivingDayItem(
          itemId: existing.itemId,
          itemName: existing.itemName,
          quantity: existing.quantity + it.quantity,
          costValue: existing.costValue + value,
          unitSymbol: existing.unitSymbol,
        );
      }
    }

    return {
      for (final entry in merged.entries)
        entry.key: entry.value.values.toList()
          ..sort((a, b) => b.costValue.compareTo(a.costValue)),
    };
  }
}

/// A merged per-day received-item total: one row per item, summed across a
/// day's receivings. Cost value is the sum of `costPrice × quantity`
/// (Birr minor units).
class ReceivingDayItem {
  final String itemId;
  final String itemName;
  final double quantity;
  final int costValue;
  final String unitSymbol;

  ReceivingDayItem({
    required this.itemId,
    required this.itemName,
    required this.quantity,
    required this.costValue,
    required this.unitSymbol,
  });
}
