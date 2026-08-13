import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/database.dart';
import '../../../core/services/actor_resolver.dart';
import '../../../core/services/outbox_service.dart';
import '../../../core/services/cost_layer_service.dart';
import '../../../core/utils/ref_no.dart';

const _uuid = Uuid();

class StockService {
  final AppDatabase _db;
  final OutboxService _outboxService;
  final ActorResolver _actors;

  StockService(this._db, this._outboxService) : _actors = ActorResolver(_db);

  Future<StockAdjustmentData> adjustStock({
    required String createdBy,
    required String productId,
    required double quantityChange,
    required String reason,
    int? unitCost,
  }) async {
    StockAdjustmentData? result;

    await _db.transaction(() async {
      final existingStock = await (_db.select(_db.stock)
        ..where((s) => s.productId.equals(productId)))
          .getSingle();

      final previousQty = existingStock.quantityOnHand;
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
        productId: productId,
        previousQuantity: previousQty,
        newQuantity: newQty,
        quantityChange: quantityChange,
        reason: reason,
        createdBy: createdBy,
      ));

      await (_db.update(_db.stock)..where((s) => s.productId.equals(productId)))
          .write(StockCompanion(quantityOnHand: Value(newQty)));

      await _db.into(_db.stockMovement).insert(StockMovementCompanion.insert(
        id: _uuid.v7(),
        productId: productId,
        quantityChange: quantityChange,
        type: 'adjustment',
        referenceType: 'adjustment',
        referenceId: adjustmentId,
      ));

      final costLayerService = CostLayerService(_db);

      if (quantityChange > 0) {
        final product = await (_db.select(_db.product)
          ..where((p) => p.id.equals(productId)))
            .getSingleOrNull();

        final layerCost = unitCost ?? product?.costPrice ?? 0;
        await costLayerService.createLayer(
          productId: productId,
          quantity: quantityChange,
          unitCost: layerCost,
          sourceTransactionId: adjustmentId,
        );
      } else if (quantityChange < 0) {
        await costLayerService.consumeLayers(
          productId: productId,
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

  Future<List<StockData>> getAllStock() async {
    return _db.select(_db.stock).get();
  }

  Future<StockData?> getStock(String productId) async {
    return (_db.select(_db.stock)..where((s) => s.productId.equals(productId))).getSingleOrNull();
  }

  Future<List<StockMovementData>> getMovements(String productId) async {
    return (_db.select(_db.stockMovement)
      ..where((sm) => sm.productId.equals(productId))
      ..orderBy([(sm) => OrderingTerm(expression: sm.createdAt, mode: OrderingMode.desc)]))
        .get();
  }

  Future<List<StockAdjustmentData>> getAdjustments() {
    return (_db.select(_db.stockAdjustment)
      ..orderBy([(sa) => OrderingTerm(expression: sa.createdAt, mode: OrderingMode.desc)]))
        .get();
  }
}
