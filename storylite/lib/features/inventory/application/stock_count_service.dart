import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/database.dart';
import '../../../core/services/actor_resolver.dart';
import '../../../core/services/outbox_service.dart';
import '../../../core/services/stock_batch_service.dart';
import '../../../core/utils/ref_no.dart';
import 'stock_service.dart';

const _uuid = Uuid();

/// One counted product on a stock count, joined with display metadata.
class StockCountItemView {
  final StockCountItemData item;
  final String productName;
  final String unitSymbol;

  StockCountItemView({
    required this.item,
    required this.productName,
    required this.unitSymbol,
  });
}

/// The stock-count reconciliation flow (ADR-0011): creates a count session,
/// records each counted product with its captured-but-hidden system snapshot,
/// and turns every non-zero difference into the appropriate signed adjustment
/// through the existing stock-adjustment path — all in one transaction.
///
/// `difference = countedQty − systemQtySnapshot`; a negative difference
/// consumes batches, a positive one opens a batch.
class StockCountService {
  final AppDatabase _db;
  final OutboxService _outbox;
  final ActorResolver _actors;
  final StockBatchService _batchService;
  late final StockService _stockService;

  StockCountService(this._db)
    : _outbox = OutboxService(_db),
      _actors = ActorResolver(_db),
      _batchService = StockBatchService(_db) {
    _stockService = StockService(_db, _outbox);
  }

  /// Opens a new count session, capturing each selected product's on-hand
  /// quantity as its hidden `systemQtySnapshot`. Counted quantities start at
  /// zero and are filled during the blind-count step.
  Future<StockCountData> createCountSession({
    required List<String> productIds,
    required String countedBy,
    String? note,
  }) async {
    return _db.transaction(() async {
      final deviceId = await _actors.deviceId();
      final refNo = await generateRefNo(_db, deviceId, 'stock_count');
      final id = _uuid.v7();

      await _db
          .into(_db.stockCount)
          .insert(
            StockCountCompanion.insert(
              id: id,
              refNo: refNo,
              countedBy: countedBy,
              note: Value(note),
            ),
          );

      for (final productId in productIds) {
        final qty = await _batchService.getQuantityOnHand(productId);
        await _db
            .into(_db.stockCountItem)
            .insert(
              StockCountItemCompanion.insert(
                id: _uuid.v7(),
                stockCountId: id,
                productId: productId,
                systemQtySnapshot: qty,
                countedQty: 0,
                difference: 0,
              ),
            );
      }

      await _db
          .into(_db.outboxEvent)
          .insert(
            _outbox.createEvent(
              eventType: 'stock_count_created',
              aggregateType: 'stock_count',
              aggregateId: id,
              payload: {'refNo': refNo},
              actorId: countedBy.isEmpty ? null : countedBy,
              actorName: await _actors.actorName(countedBy),
              deviceId: deviceId,
              detail: {'productCount': productIds.length},
            ),
          );

      return (_db.select(
        _db.stockCount,
      )..where((c) => c.id.equals(id))).getSingle();
    });
  }

  /// Records the physically counted quantity for one product. The captured
  /// system snapshot stays untouched; only the counted value and the derived
  /// difference change. Stock itself is not touched here.
  Future<void> recordCountedQty({
    required String stockCountItemId,
    required double countedQty,
  }) async {
    final item = await (_db.select(
      _db.stockCountItem,
    )..where((i) => i.id.equals(stockCountItemId))).getSingleOrNull();
    if (item == null) {
      throw Exception('Stock count item $stockCountItemId not found');
    }
    final difference = countedQty - item.systemQtySnapshot;
    await (_db.update(
      _db.stockCountItem,
    )..where((i) => i.id.equals(stockCountItemId))).write(
      StockCountItemCompanion(
        countedQty: Value(countedQty),
        difference: Value(difference),
      ),
    );
  }

  /// Applies the reconciliation: every non-zero difference becomes a signed
  /// adjustment through the existing stock-adjustment path in a single
  /// transaction — negative differences consume batches, positive ones open a
  /// batch. A count can only be applied once.
  Future<void> applyReconciliation(
    String stockCountId, {
    required String createdBy,
  }) async {
    await _db.transaction(() async {
      final count = await (_db.select(
        _db.stockCount,
      )..where((c) => c.id.equals(stockCountId))).getSingleOrNull();
      if (count == null) {
        throw Exception('Stock count $stockCountId not found');
      }
      if (count.appliedAt != null) {
        throw Exception('Stock count ${count.refNo} is already applied');
      }

      final items = await (_db.select(
        _db.stockCountItem,
      )..where((i) => i.stockCountId.equals(stockCountId))).get();

      for (final item in items) {
        final difference = item.difference;
        if (difference == 0) continue;
        await _stockService.adjustStock(
          createdBy: createdBy,
          productId: item.productId,
          quantityChange: difference,
          reason: 'Stock count ${count.refNo} reconciliation',
        );
      }

      await (_db.update(_db.stockCount)
            ..where((c) => c.id.equals(stockCountId)))
          .write(StockCountCompanion(appliedAt: Value(DateTime.now())));

      final deviceId = await _actors.deviceId();
      await _db
          .into(_db.outboxEvent)
          .insert(
            _outbox.createEvent(
              eventType: 'stock_count_applied',
              aggregateType: 'stock_count',
              aggregateId: stockCountId,
              payload: {'refNo': count.refNo},
              actorId: createdBy.isEmpty ? null : createdBy,
              actorName: await _actors.actorName(createdBy),
              deviceId: deviceId,
              detail: {
                'productCount': items.where((i) => i.difference != 0).length,
              },
            ),
          );
    });
  }

  /// All counts, newest first.
  Future<List<StockCountData>> listCounts() {
    return (_db.select(_db.stockCount)..orderBy([
          (c) => OrderingTerm(expression: c.createdAt, mode: OrderingMode.desc),
        ]))
        .get();
  }

  /// A count's items joined with product name/unit for display.
  Future<List<StockCountItemView>> getCountItems(String stockCountId) async {
    final items = await (_db.select(
      _db.stockCountItem,
    )..where((i) => i.stockCountId.equals(stockCountId))).get();
    if (items.isEmpty) return const [];

    final productIds = items.map((i) => i.productId).toSet();
    final products = await (_db.select(
      _db.product,
    )..where((p) => p.id.isIn(productIds))).get();
    final units = await _db.select(_db.unit).get();
    final productMap = {for (final p in products) p.id: p};
    final unitMap = {for (final u in units) u.id: u};

    return [
      for (final item in items)
        StockCountItemView(
          item: item,
          productName: productMap[item.productId]?.name ?? '',
          unitSymbol: unitMap[productMap[item.productId]?.unitId]?.symbol ?? '',
        ),
    ];
  }
}
