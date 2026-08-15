import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/database.dart';
import '../../../core/services/actor_resolver.dart';
import '../../../core/services/outbox_service.dart';
import '../../../core/services/stock_batch_service.dart';
import '../../inventory/application/stock_service.dart';

const _uuid = Uuid();

class ProductService {
  final AppDatabase _db;
  final OutboxService _outbox;
  final ActorResolver _actors;
  final StockBatchService _batchService;

  ProductService(this._db)
      : _outbox = OutboxService(_db),
        _actors = ActorResolver(_db),
        _batchService = StockBatchService(_db);

  Future<ProductData> createProduct({
    required String name,
    String? categoryId,
    required String unitId,
    required int costPrice,
    required int sellingPrice,
    bool allowPriceOverride = false,
    int? lowStockThreshold,
    bool hasExpiryDate = false,
    double initialStock = 0,
    required String createdBy,
  }) async {
    final id = _uuid.v7();
    await _db.transaction(() async {
      await _db.into(_db.product).insert(ProductCompanion.insert(
        id: id,
        name: name,
        categoryId: categoryId != null ? Value(categoryId) : const Value.absent(),
        unitId: unitId,
        costPrice: costPrice,
        sellingPrice: sellingPrice,
        allowPriceOverride: Value(allowPriceOverride),
        lowStockThreshold: lowStockThreshold != null ? Value(lowStockThreshold) : const Value.absent(),
        hasExpiryDate: Value(hasExpiryDate),
        createdBy: createdBy.isEmpty ? const Value.absent() : Value(createdBy),
        createdByName: await _actors.actorName(createdBy).then((n) => n != null ? Value(n) : const Value.absent()),
      ));

      await _db.into(_db.outboxEvent).insert(_outbox.createEvent(
        eventType: 'product_created',
        aggregateType: 'product',
        aggregateId: id,
        payload: {'name': name},
        actorId: createdBy.isEmpty ? null : createdBy,
        actorName: await _actors.actorName(createdBy),
        deviceId: await _actors.deviceId(),
      ));

      if (initialStock > 0) {
        await _bookInitialStock(
          productId: id,
          quantity: initialStock,
          unitCost: costPrice,
          createdBy: createdBy,
        );
      }
    });

    return (_db.select(_db.product)..where((p) => p.id.equals(id))).getSingle();
  }

  /// Books the create-form "Initial Stock" as a stock adjustment in the same
  /// transaction as the product insert. Reuses the single-writer adjustment
  /// path ([StockService.adjustStock]) so the movement history, batch-at-cost,
  /// refNo and outbox event all follow the same rules as a manual adjustment.
  Future<void> _bookInitialStock({
    required String productId,
    required double quantity,
    required int unitCost,
    required String createdBy,
  }) async {
    await StockService(_db, _outbox).adjustStock(
      createdBy: createdBy,
      productId: productId,
      quantityChange: quantity,
      reason: 'Initial stock',
      unitCost: unitCost,
    );
  }

  Future<void> updateProduct({
    required String id,
    required String name,
    String? categoryId,
    required String unitId,
    required int costPrice,
    required int sellingPrice,
    required bool allowPriceOverride,
    int? lowStockThreshold,
    required bool hasExpiryDate,
    required String createdBy,
  }) async {
    await _db.transaction(() async {
      final before = await (_db.select(_db.product)..where((p) => p.id.equals(id))).getSingleOrNull();
      if (before == null) return;

      await (_db.update(_db.product)..where((p) => p.id.equals(id))).write(
        ProductCompanion(
          name: Value(name),
          categoryId: categoryId != null ? Value(categoryId) : const Value.absent(),
          unitId: Value(unitId),
          costPrice: Value(costPrice),
          sellingPrice: Value(sellingPrice),
          allowPriceOverride: Value(allowPriceOverride),
          lowStockThreshold: lowStockThreshold != null ? Value(lowStockThreshold) : const Value.absent(),
          hasExpiryDate: Value(hasExpiryDate),
        ),
      );

      await _db.into(_db.outboxEvent).insert(_outbox.createEvent(
        eventType: 'product_updated',
        aggregateType: 'product',
        aggregateId: id,
        payload: {'name': name},
        actorId: createdBy.isEmpty ? null : createdBy,
        actorName: await _actors.actorName(createdBy),
        deviceId: await _actors.deviceId(),
        detail: {
          'name': {'from': before.name, 'to': name},
          'costPrice': {'from': before.costPrice, 'to': costPrice},
          'sellingPrice': {'from': before.sellingPrice, 'to': sellingPrice},
        },
      ));
    });
  }

  Future<ProductData?> getProduct(String id) async {
    return (_db.select(_db.product)..where((p) => p.id.equals(id))).getSingleOrNull();
  }

  Future<List<ProductData>> getProducts({String? search, String? categoryId, bool showOnlyInactive = false, bool showAll = false}) async {
    var query = _db.select(_db.product);

    if (!showAll) {
      query = query..where((p) => p.isActive.equals(!showOnlyInactive));
    }

    if (search != null && search.isNotEmpty) {
      query = query..where((p) => p.name.lower().contains(search.toLowerCase()));
    }
    if (categoryId != null) {
      query = query..where((p) => p.categoryId.equals(categoryId));
    }

    return query.get();
  }

  Future<List<ProductData>> getInactiveProducts({String? search}) async {
    return (_db.select(_db.product)
      ..where((p) => p.isActive.equals(false)))
        .get();
  }

  Future<List<ProductData>> getZeroPriceProducts() async {
    return (_db.select(_db.product)
      ..where((p) => p.sellingPrice.equals(0) & p.isActive.equals(true)))
        .get();
  }

  /// Open batches expiring within the threshold (or already expired), soonest
  /// first. Used by the dashboard alerts.
  Future<List<StockBatchData>> getExpiringBatches({int daysThreshold = 30}) {
    return _batchService.getExpiringBatches(days: daysThreshold);
  }

  /// Soonest open-batch expiry per product. Used for the product list badge.
  Future<Map<String, DateTime>> getSoonestOpenExpiryByProduct() {
    return _batchService.getSoonestExpiryByProduct();
  }

  Future<List<ProductWithStock>> getLowStockProducts() async {
    final allProducts = await getProductsWithStock();
    return allProducts.where((p) {
      return p.product.lowStockThreshold != null &&
          p.quantityOnHand <= p.product.lowStockThreshold!;
    }).toList();
  }

  Future<List<ProductWithStock>> getProductsWithStock({String? search, bool showOnlyInactive = false, bool showAll = false}) async {
    final products = await getProducts(search: search, showOnlyInactive: showOnlyInactive, showAll: showAll);
    final onHand = await _batchService.getQuantityOnHandByProduct();
    final batchCounts = await _batchService.getOpenBatchCounts();
    final units = await _db.select(_db.unit).get();

    final unitMap = {for (final u in units) u.id: u};

    return products.map((p) {
      final unit = unitMap[p.unitId];
      return ProductWithStock(
        product: p,
        quantityOnHand: onHand[p.id] ?? 0,
        openBatchCount: batchCounts[p.id] ?? 0,
        unitSymbol: unit?.symbol ?? '',
        unitName: unit?.name ?? '',
      );
    }).toList();
  }

  /// Products that have been sold before, most-frequently-sold first.
  /// Used by the point-of-sale quick-select section.
  Future<List<ProductWithStock>> getFrequentlySoldProducts({
    int limit = 8,
  }) async {
    final allByFreq = await _productsBySellFrequency();
    return allByFreq.take(limit).toList();
  }

  Future<List<ProductWithStock>> _productsBySellFrequency() async {
    final active = await getProductsWithStock(search: null, showOnlyInactive: false);
    final saleItems = await _db.select(_db.saleItem).get();

    final counts = <String, int>{};
    for (final si in saleItems) {
      counts[si.productId] = (counts[si.productId] ?? 0) + 1;
    }

    final result = active.where((p) => counts.containsKey(p.product.id)).toList()
      ..sort((a, b) => (counts[b.product.id] ?? 0).compareTo(counts[a.product.id] ?? 0));

    return result;
  }

  /// Products that have been received before, most-frequently-received first.
  /// Used by the receiving screen quick-select section.
  Future<List<ProductWithStock>> getFrequentlyReceivedProducts({
    int limit = 8,
  }) async {
    final active = await getProductsWithStock(search: null, showOnlyInactive: false);
    final receivingItems = await _db.select(_db.receivingItem).get();

    final counts = <String, int>{};
    for (final ri in receivingItems) {
      counts[ri.productId] = (counts[ri.productId] ?? 0) + 1;
    }

    final result = active.where((p) => counts.containsKey(p.product.id)).toList()
      ..sort((a, b) => (counts[b.product.id] ?? 0).compareTo(counts[a.product.id] ?? 0));

    return result.take(limit).toList();
  }

  Future<void> toggleActive(String productId, bool isActive, {required String createdBy}) async {
    await _db.transaction(() async {
      final before = await (_db.select(_db.product)..where((p) => p.id.equals(productId))).getSingleOrNull();
      if (before == null) return;

      await (_db.update(_db.product)..where((p) => p.id.equals(productId))).write(
        ProductCompanion(isActive: Value(isActive)),
      );

      await _db.into(_db.outboxEvent).insert(_outbox.createEvent(
        eventType: 'product_updated',
        aggregateType: 'product',
        aggregateId: productId,
        payload: {'name': before.name},
        actorId: createdBy.isEmpty ? null : createdBy,
        actorName: await _actors.actorName(createdBy),
        deviceId: await _actors.deviceId(),
        detail: {
          'isActive': {'from': before.isActive, 'to': isActive},
        },
      ));
    });
  }

  Future<List<UnitData>> getUnits() async {
    return (_db.select(_db.unit)..orderBy([(u) => OrderingTerm(expression: u.name)])).get();
  }

  Future<UnitData?> getUnit(String id) async {
    return (_db.select(_db.unit)..where((u) => u.id.equals(id))).getSingleOrNull();
  }

  Future<UnitData> createUnit({
    required String name,
    required String symbol,
    required bool allowsDecimals,
    required String createdBy,
  }) async {
    final id = _uuid.v7();
    await _db.transaction(() async {
      await _db.into(_db.unit).insert(UnitCompanion.insert(
        id: id,
        name: name,
        symbol: symbol,
        allowsDecimals: Value(allowsDecimals),
        isPreset: const Value(false),
        createdBy: createdBy.isEmpty ? const Value.absent() : Value(createdBy),
        createdByName: await _actors.actorName(createdBy).then((n) => n != null ? Value(n) : const Value.absent()),
      ));

      await _db.into(_db.outboxEvent).insert(_outbox.createEvent(
        eventType: 'unit_created',
        aggregateType: 'unit',
        aggregateId: id,
        payload: {'name': name, 'symbol': symbol},
        actorId: createdBy.isEmpty ? null : createdBy,
        actorName: await _actors.actorName(createdBy),
        deviceId: await _actors.deviceId(),
      ));
    });
    return (_db.select(_db.unit)..where((u) => u.id.equals(id))).getSingle();
  }

  Future<List<ProductCategoryData>> getCategories() async {
    return (_db.select(_db.productCategory)..orderBy([(c) => OrderingTerm(expression: c.sortOrder)])).get();
  }

  Future<ProductCategoryData> createCategory(String name, {required String createdBy}) async {
    final maxOrder = await (_db.select(_db.productCategory)..orderBy([(c) => OrderingTerm(expression: c.sortOrder, mode: OrderingMode.desc)])..limit(1)).getSingleOrNull();
    final id = _uuid.v7();
    await _db.transaction(() async {
      await _db.into(_db.productCategory).insert(ProductCategoryCompanion.insert(
        id: id,
        name: name,
        sortOrder: Value((maxOrder?.sortOrder ?? 0) + 1),
        createdBy: createdBy.isEmpty ? const Value.absent() : Value(createdBy),
        createdByName: await _actors.actorName(createdBy).then((n) => n != null ? Value(n) : const Value.absent()),
      ));

      await _db.into(_db.outboxEvent).insert(_outbox.createEvent(
        eventType: 'category_created',
        aggregateType: 'product_category',
        aggregateId: id,
        payload: {'name': name},
        actorId: createdBy.isEmpty ? null : createdBy,
        actorName: await _actors.actorName(createdBy),
        deviceId: await _actors.deviceId(),
      ));
    });
    return (_db.select(_db.productCategory)..where((c) => c.id.equals(id))).getSingle();
  }

  Future<void> deleteCategory(String id, {required String createdBy}) async {
    await (_db.delete(_db.productCategory)..where((c) => c.id.equals(id))).go();
  }
}

class ProductWithStock {
  final ProductData product;
  final double quantityOnHand;

  /// Number of open batches behind the on-hand quantity. Shown on the stock
  /// list so users know stock spans multiple costs/expiries.
  final int openBatchCount;
  final String unitSymbol;
  final String unitName;

  ProductWithStock({
    required this.product,
    required this.quantityOnHand,
    required this.openBatchCount,
    required this.unitSymbol,
    required this.unitName,
  });
}
