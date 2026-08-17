import 'package:drift/drift.dart';

import '../../core/database/database.dart';

/// Result of consuming one batch during a sale or down-adjustment.
class BatchConsumption {
  BatchConsumption({
    required this.batchId,
    required this.unitCost,
    required this.consumedQuantity,
    required this.expired,
  });

  final String batchId;
  final int unitCost;
  final double consumedQuantity;

  /// True when the consumed batch's expiry date was before today (only set for
  /// items with an expiry date; always false otherwise).
  final bool expired;

  int get consumedCost => (unitCost * consumedQuantity).round();
}

/// One exact batch restore on sale void.
class BatchRestore {
  BatchRestore({required this.batchId, required this.quantity});

  final String batchId;
  final double quantity;
}

/// StockBatch is the single source of truth for on-hand quantity, cost and
/// expiry (ADR-0004). On-hand quantity is always derived from the sum of
/// `remainingQuantity` across an item's batches; it is never stored.
class StockBatchService {
  StockBatchService(this._db);

  final AppDatabase _db;

  /// Creates a fresh batch for a received or adjusted-in quantity. Returns the
  /// new batch id.
  Future<String> createBatch({
    required String itemId,
    required double quantity,
    required int unitCost,
    required String sourceTransactionId,
    String? receivingItemId,
    DateTime? expiryDate,
  }) async {
    final id = _newId();
    await _db.into(_db.stockBatch).insert(
          StockBatchCompanion.insert(
            id: id,
            itemId: itemId,
            originalQuantity: quantity,
            remainingQuantity: quantity,
            unitCost: unitCost,
            receivedAt: Value(DateTime.now()),
            sourceTransactionId: sourceTransactionId,
            receivingItemId: Value(receivingItemId),
            expiryDate: Value(expiryDate),
          ),
        );
    return id;
  }

  /// Consumes [quantity] from an item's batches.
  ///
  /// Items with `hasExpiryDate` are consumed FEFO (soonest expiry first,
  /// batches without an expiry last, ties broken by oldest receivedAt);
  /// everyone else FIFO by receivedAt.
  ///
  /// Throws [InsufficientStockException] when total on-hand is lower than
  /// [quantity] before consuming anything.
  Future<List<BatchConsumption>> consumeBatches({
    required String itemId,
    required double quantity,
  }) async {
    final item = await (_db.select(_db.item)
          ..where((t) => t.id.equals(itemId)))
        .getSingleOrNull();
    if (item == null) {
      throw InsufficientStockException('Item $itemId does not exist');
    }

    final batches = await _openBatchesFor(itemId, fefo: item.hasExpiryDate);

    final onHand = batches.fold<double>(0, (sum, b) => sum + b.remainingQuantity);
    if (onHand < quantity) {
      throw InsufficientStockException(
        'Insufficient stock for $itemId: need $quantity, have $onHand',
      );
    }

    var remaining = quantity;
    final today = DateTime.now();
    final consumptions = <BatchConsumption>[];

    for (final batch in batches) {
      if (remaining <= 0) break;
      final take = batch.remainingQuantity >= remaining
          ? remaining
          : batch.remainingQuantity;
      final expired = batch.expiryDate != null &&
          !batch.expiryDate!.isAfter(_startOfDay(today));

      final newRemaining = batch.remainingQuantity - take;
      await (_db.update(_db.stockBatch)..where((t) => t.id.equals(batch.id)))
          .write(StockBatchCompanion(remainingQuantity: Value(newRemaining)));
      remaining -= take;

      consumptions.add(
        BatchConsumption(
          batchId: batch.id,
          unitCost: batch.unitCost,
          consumedQuantity: take,
          expired: expired,
        ),
      );
    }

    return consumptions;
  }

  /// Restores exactly the batches (and quantities) consumed by a voided sale.
  /// Never lets a batch exceed its original quantity.
  Future<void> restoreBatches(List<BatchRestore> restores) async {
    for (final restore in restores) {
      final batch = await (_db.select(_db.stockBatch)
            ..where((t) => t.id.equals(restore.batchId)))
          .getSingleOrNull();
      if (batch == null) {
        throw InsufficientStockException(
          'Cannot restore batch ${restore.batchId}: batch not found',
        );
      }
      final restored = batch.remainingQuantity + restore.quantity;
      final capped = restored > batch.originalQuantity
          ? batch.originalQuantity
          : restored;
      await (_db.update(_db.stockBatch)..where((t) => t.id.equals(batch.id)))
          .write(StockBatchCompanion(remainingQuantity: Value(capped)));
    }
  }

  /// Derived on-hand quantity for one item.
  Future<double> getQuantityOnHand(String itemId) async {
    final sumExpr = _db.stockBatch.remainingQuantity.sum();
    final query = _db.selectOnly(_db.stockBatch)
      ..addColumns([sumExpr])
      ..where(_db.stockBatch.itemId.equals(itemId));
    final row = await query.getSingle();
    return row.read(sumExpr) ?? 0;
  }

  /// Derived on-hand quantity for all items that have any batch.
  Future<Map<String, double>> getQuantityOnHandByItem() async {
    final itemCol = _db.stockBatch.itemId;
    final sumExpr = _db.stockBatch.remainingQuantity.sum();
    final query = _db.selectOnly(_db.stockBatch)
      ..addColumns([itemCol, sumExpr])
      ..groupBy([itemCol]);
    final rows = await query.get();
    return {
      for (final row in rows) row.read(itemCol)!: row.read(sumExpr) ?? 0,
    };
  }

  /// All batches for an item with any remaining quantity, oldest received
  /// first.
  Future<List<StockBatchData>> getOpenBatches(String itemId) async {
    final query = _db.select(_db.stockBatch)
      ..where((t) => t.itemId.equals(itemId) & t.remainingQuantity.isBiggerThanValue(0))
      ..orderBy([(t) => OrderingTerm.asc(t.receivedAt)]);
    return query.get();
  }

  /// Number of open batches per item (any item with at least one batch
  /// that has remaining quantity).
  Future<Map<String, int>> getOpenBatchCounts() async {
    final itemCol = _db.stockBatch.itemId;
    final countExpr = _db.stockBatch.id.count();
    final query = _db.selectOnly(_db.stockBatch)
      ..addColumns([itemCol, countExpr])
      ..where(_db.stockBatch.remainingQuantity.isBiggerThanValue(0))
      ..groupBy([itemCol]);
    final rows = await query.get();
    return {
      for (final row in rows) row.read(itemCol)!: row.read(countExpr) ?? 0,
    };
  }

  /// Soonest expiry among each item's open batches. Only includes items
  /// with an open batch that has an expiry date.
  Future<Map<String, DateTime>> getSoonestExpiryByItem() async {
    final itemCol = _db.stockBatch.itemId;
    final minExpr = _db.stockBatch.expiryDate.min();
    final query = _db.selectOnly(_db.stockBatch)
      ..addColumns([itemCol, minExpr])
      ..where(
        _db.stockBatch.expiryDate.isNotNull() &
            _db.stockBatch.remainingQuantity.isBiggerThanValue(0),
      )
      ..groupBy([itemCol]);
    final rows = await query.get();
    return {
      for (final row in rows) row.read(itemCol)!: row.read(minExpr)!,
    };
  }

  /// Expiry dates captured on a receiving, keyed by receiving item id. Only
  /// includes items whose item tracks expiry.
  Future<Map<String, DateTime>> getExpiriesForReceiving(String receivingId) async {
    final itemIds = await (_db.selectOnly(_db.receivingItem)
      ..addColumns([_db.receivingItem.id])
      ..where(_db.receivingItem.receivingId.equals(receivingId)))
      .map((row) => row.read(_db.receivingItem.id)!)
      .get();

    if (itemIds.isEmpty) return {};

    final batches = await (_db.select(_db.stockBatch)
      ..where((t) => t.receivingItemId.isIn(itemIds)))
      .get();

    return {
      for (final b in batches)
        if (b.expiryDate != null) b.receivingItemId!: b.expiryDate!,
    };
  }

  /// Open batches across all items that expire within the next [days] days
  /// (or are already expired), ordered by expiry. Used by the dashboard.
  Future<List<StockBatchData>> getExpiringBatches({int days = 30}) async {
    final cutoff = _startOfDay(DateTime.now()).add(Duration(days: days));
    final query = _db.select(_db.stockBatch)
      ..where(
        (t) => t.expiryDate.isNotNull() &
            t.expiryDate.isSmallerOrEqualValue(cutoff) &
            t.remainingQuantity.isBiggerThanValue(0),
      )
      ..orderBy([(t) => OrderingTerm.asc(t.expiryDate)]);
    return query.get();
  }

  /// Inventory value (cost basis) for all items, keyed by item id.
  Future<Map<String, int>> getInventoryValueByItem() async {
    final itemCol = _db.stockBatch.itemId;
    final valueExpr =
        (_db.stockBatch.remainingQuantity * _db.stockBatch.unitCost.cast<double>()).sum();
    final query = _db.selectOnly(_db.stockBatch)
      ..addColumns([itemCol, valueExpr])
      ..groupBy([itemCol]);
    final rows = await query.get();
    return {
      for (final row in rows) row.read(itemCol)!: row.read(valueExpr)?.round() ?? 0,
    };
  }

  Future<List<StockBatchData>> _openBatchesFor(String itemId,
      {required bool fefo}) async {
    final t = _db.stockBatch;
    if (fefo) {
      // Nulls last so items with an expiry date always consume the soonest
      // expiring stock first, and untracked-expiry batches only as a fallback.
      // receivedAt is stored at second granularity; the monotonic batch id
      // tiebreaks equal-timestamp batches in creation order.
      final query = _db.select(t)
        ..where((t) => t.itemId.equals(itemId) & t.remainingQuantity.isBiggerThanValue(0))
        ..orderBy([
          (t) => OrderingTerm.asc(t.expiryDate.isNull()),
          (t) => OrderingTerm.asc(t.expiryDate),
          (t) => OrderingTerm.asc(t.receivedAt),
          (t) => OrderingTerm.asc(t.id),
        ]);
      return query.get();
    }
    final query = _db.select(t)
      ..where((t) => t.itemId.equals(itemId) & t.remainingQuantity.isBiggerThanValue(0))
      ..orderBy([
        (t) => OrderingTerm.asc(t.receivedAt),
        (t) => OrderingTerm.asc(t.id),
      ]);
    return query.get();
  }

  String _newId() => _newBatchId();

  static int _batchSeq = 0;

  /// Monotonic batch id: creation time + per-process sequence. Batches created
  /// in the same receivedAt second (e.g. two lines of one receiving) must still
  /// consume oldest-first, so ids double as a deterministic creation-order
  /// tiebreaker. `microsecondsSinceEpoch` grows ~monotonically and the
  /// sequence suffix guarantees order when the clock is stable.
  static String _newBatchId() =>
      'b-${DateTime.now().microsecondsSinceEpoch.toString().padLeft(16, '0')}-'
      '${(_batchSeq++).toString().padLeft(6, '0')}';

  static DateTime _startOfDay(DateTime d) =>
      DateTime(d.year, d.month, d.day);
}

class InsufficientStockException implements Exception {
  InsufficientStockException(this.message);

  final String message;

  @override
  String toString() => message;
}
