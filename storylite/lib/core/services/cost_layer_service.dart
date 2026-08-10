import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../database/database.dart';

const _uuid = Uuid();

class LayerConsumption {
  final String layerId;
  final int unitCost;
  final double consumedQuantity;
  final int consumedCost;

  LayerConsumption({
    required this.layerId,
    required this.unitCost,
    required this.consumedQuantity,
    required this.consumedCost,
  });
}

class CostLayerService {
  final AppDatabase _db;

  CostLayerService(this._db);

  Future<void> createLayer({
    required String productId,
    required double quantity,
    required int unitCost,
    required String sourceTransactionId,
  }) async {
    await _db.into(_db.inventoryCostLayer).insert(
      InventoryCostLayerCompanion.insert(
        id: _uuid.v7(),
        productId: productId,
        originalQuantity: quantity,
        remainingQuantity: quantity,
        unitCost: unitCost,
        sourceTransactionId: sourceTransactionId,
      ),
    );
  }

  Future<List<LayerConsumption>> consumeLayers({
    required String productId,
    required double quantity,
  }) async {
    final layers = await (_db.select(_db.inventoryCostLayer)
      ..where((l) => l.productId.equals(productId) & l.remainingQuantity.isBiggerThanValue(0))
      ..orderBy([(l) => OrderingTerm(expression: l.receivedAt, mode: OrderingMode.asc)]))
        .get();

    double remaining = quantity;
    final consumed = <LayerConsumption>[];

    for (final layer in layers) {
      if (remaining <= 0) break;

      final take = remaining < layer.remainingQuantity ? remaining : layer.remainingQuantity;
      final cost = (take * layer.unitCost).round();
      final newRemaining = layer.remainingQuantity - take;

      await (_db.update(_db.inventoryCostLayer)
        ..where((l) => l.id.equals(layer.id)))
          .write(InventoryCostLayerCompanion(
            remainingQuantity: Value(newRemaining),
          ));

      consumed.add(LayerConsumption(
        layerId: layer.id,
        unitCost: layer.unitCost,
        consumedQuantity: take,
        consumedCost: cost,
      ));

      remaining -= take;
    }

    if (remaining > 0.001) {
      throw Exception(
        'Insufficient cost layers for product. Needed $quantity, '
        'but only ${quantity - remaining} available in cost layers.',
      );
    }

    return consumed;
  }

  Future<int> getInventoryValue({String? productId}) async {
    if (productId != null) {
      final rows = await (_db.select(_db.inventoryCostLayer)
        ..where((l) => l.productId.equals(productId) & l.remainingQuantity.isBiggerThanValue(0)))
          .get();

      int total = 0;
      for (final row in rows) {
        total += (row.remainingQuantity * row.unitCost).round();
      }
      return total;
    }

    final rows = await (_db.select(_db.inventoryCostLayer)
      ..where((l) => l.remainingQuantity.isBiggerThanValue(0)))
        .get();

    int total = 0;
    for (final row in rows) {
      total += (row.remainingQuantity * row.unitCost).round();
    }
    return total;
  }

  Future<Map<String, int>> getInventoryValueByProduct() async {
    final rows = await (_db.select(_db.inventoryCostLayer)
      ..where((l) => l.remainingQuantity.isBiggerThanValue(0)))
        .get();

    final map = <String, int>{};
    for (final row in rows) {
      final value = (row.remainingQuantity * row.unitCost).round();
      map[row.productId] = (map[row.productId] ?? 0) + value;
    }
    return map;
  }

  Future<List<InventoryCostLayerData>> getProductLayers(String productId) async {
    return (_db.select(_db.inventoryCostLayer)
      ..where((l) => l.productId.equals(productId))
      ..orderBy([(l) => OrderingTerm(expression: l.receivedAt, mode: OrderingMode.asc)]))
        .get();
  }

  Future<void> restoreLayers({
    required String productId,
    required double quantity,
  }) async {
    final layers = await (_db.select(_db.inventoryCostLayer)
      ..where((l) => l.productId.equals(productId))
      ..orderBy([(l) => OrderingTerm(expression: l.receivedAt, mode: OrderingMode.desc)]))
        .get();

    double remaining = quantity;

    for (final layer in layers) {
      if (remaining <= 0) break;

      final consumed = layer.originalQuantity - layer.remainingQuantity;
      final canRestore = consumed < remaining ? consumed : remaining;

      if (canRestore > 0) {
        await (_db.update(_db.inventoryCostLayer)
          ..where((l) => l.id.equals(layer.id)))
            .write(InventoryCostLayerCompanion(
              remainingQuantity: Value(layer.remainingQuantity + canRestore),
            ));
        remaining -= canRestore;
      }
    }

    if (remaining > 0.001) {
      throw Exception('Cannot fully restore cost layers: insufficient consumed quantity');
    }
  }
}
