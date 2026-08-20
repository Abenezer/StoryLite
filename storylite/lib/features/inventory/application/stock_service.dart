import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/database.dart';
import '../../../core/services/actor_resolver.dart';
import '../../../core/services/outbox_service.dart';
import '../../../core/services/stock_batch_service.dart';
import '../../../core/utils/ref_no.dart';

const _uuid = Uuid();

/// Aggregated movement figures for one item over a stock period, shown on the
/// stock card. `sold` is net units out (sales minus sale voids), `received` is
/// units in, `adjusted` is the signed net of adjustments.
class MovementFigures {
  final String itemId;
  final double sold;
  final double received;
  final double adjusted;

  const MovementFigures({
    required this.itemId,
    required this.sold,
    required this.received,
    required this.adjusted,
  });
}

class StockService {
  final AppDatabase _db;
  final OutboxService _outboxService;
  final ActorResolver _actors;
  final StockBatchService _batchService;

  StockService(this._db, this._outboxService)
      : _actors = ActorResolver(_db),
        _batchService = StockBatchService(_db);

  Future<StockAdjustmentData> adjustStock({
    required String createdBy,
    required String itemId,
    required double quantityChange,
    required String reason,
    int? unitCost,
  }) async {
    StockAdjustmentData? result;

    await _db.transaction(() async {
      final previousQty = await _batchService.getQuantityOnHand(itemId);
      final newQty = previousQty + quantityChange;

      if (newQty < 0) {
        throw Exception('Adjustment would result in negative stock');
      }

      final deviceId = await _actors.deviceId();
      final refNo = await generateRefNo(_db, deviceId, 'stock_adjustment');

      final adjustmentId = _uuid.v7();

      await _db.into(_db.stockAdjustment).insert(StockAdjustmentCompanion.insert(
        id: adjustmentId,
        refNo: refNo,
        itemId: itemId,
        previousQuantity: previousQty,
        newQuantity: newQty,
        quantityChange: quantityChange,
        reason: reason,
        createdBy: createdBy,
      ));

      await _db.into(_db.stockMovement).insert(StockMovementCompanion.insert(
        id: _uuid.v7(),
        itemId: itemId,
        quantityChange: quantityChange,
        type: 'adjustment',
        referenceType: 'adjustment',
        referenceId: adjustmentId,
      ));

      if (quantityChange > 0) {
        final item = await (_db.select(_db.item)
          ..where((p) => p.id.equals(itemId)))
            .getSingleOrNull();

        final batchCost = unitCost ?? item?.costPrice ?? 0;
        await _batchService.createBatch(
          itemId: itemId,
          quantity: quantityChange,
          unitCost: batchCost,
          sourceTransactionId: adjustmentId,
        );
      } else if (quantityChange < 0) {
        await _batchService.consumeBatches(
          itemId: itemId,
          quantity: -quantityChange,
        );
      }

      await _db.into(_db.outboxEvent).insert(_outboxService.createEvent(
        eventType: 'stock_adjusted',
        aggregateType: 'stock_adjustment',
        aggregateId: adjustmentId,
        payload: {'refNo': refNo},
        actorId: createdBy,
        actorName: await _actors.actorName(createdBy),
        deviceId: deviceId,
        detail: {
          'previousQuantity': previousQty,
          'newQuantity': newQty,
          'quantityChange': quantityChange,
        },
      ));

      result = await (_db.select(_db.stockAdjustment)..where((sa) => sa.id.equals(adjustmentId))).getSingle();
    });

    return result!;
  }

  /// Derived on-hand quantity for an item.
  Future<double> getQuantityOnHand(String itemId) {
    return _batchService.getQuantityOnHand(itemId);
  }

  Future<List<StockMovementData>> getMovements(String itemId) async {
    return (_db.select(_db.stockMovement)
      ..where((sm) => sm.itemId.equals(itemId))
      ..orderBy([(sm) => OrderingTerm(expression: sm.createdAt, mode: OrderingMode.desc)]))
        .get();
  }

  /// Sums [StockMovement] rows per item over an inclusive window. A null
  /// `from`/`to` leaves that bound open (null/null means all time). Sale voids
  /// net against sales, so `sold` can go negative when voids exceed sales in a
  /// window (a sale before the window voided inside it).
  Future<Map<String, MovementFigures>> getMovementFigures({
    DateTime? from,
    DateTime? to,
  }) async {
    final query = _db.select(_db.stockMovement);
    if (from != null) {
      query.where((sm) => sm.createdAt.isBiggerOrEqualValue(from));
    }
    if (to != null) {
      query.where((sm) => sm.createdAt.isSmallerOrEqualValue(to));
    }
    final rows = await query.get();

    final sold = <String, double>{};
    final received = <String, double>{};
    final adjusted = <String, double>{};

    for (final row in rows) {
      if (row.type == 'sale' || row.type == 'sale_void') {
        sold[row.itemId] = (sold[row.itemId] ?? 0) - row.quantityChange;
      } else if (row.type == 'receiving') {
        received[row.itemId] =
            (received[row.itemId] ?? 0) + row.quantityChange;
      } else if (row.type == 'adjustment') {
        adjusted[row.itemId] =
            (adjusted[row.itemId] ?? 0) + row.quantityChange;
      }
    }

    final itemIds = <String>{...sold.keys, ...received.keys, ...adjusted.keys};
    return {
      for (final id in itemIds)
        id: MovementFigures(
          itemId: id,
          sold: sold[id] ?? 0,
          received: received[id] ?? 0,
          adjusted: adjusted[id] ?? 0,
        ),
    };
  }

  Future<List<StockAdjustmentData>> getAdjustments() {
    return (_db.select(_db.stockAdjustment)
      ..orderBy([(sa) => OrderingTerm(expression: sa.createdAt, mode: OrderingMode.desc)]))
        .get();
  }
}
