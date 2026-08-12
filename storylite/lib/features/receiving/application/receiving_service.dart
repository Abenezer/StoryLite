import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/database.dart';
import '../../../core/services/outbox_service.dart';
import '../../../core/services/cost_layer_service.dart';
import '../../../core/services/counterparty_service.dart';
import '../../../core/utils/ref_no.dart';
import '../../products/application/product_service.dart';
import '../../../core/services/auth_service.dart';
import '../../onboarding/application/onboarding_service.dart';

const _uuid = Uuid();

class ReceivingInput {
  final String? productId;
  final String? productName;
  final String? categoryId;
  final String unitId;
  final double quantity;
  final int costPrice;

  ReceivingInput({
    this.productId,
    this.productName,
    this.categoryId,
    required this.unitId,
    required this.quantity,
    required this.costPrice,
  });
}

class ReceivingService {
  final AppDatabase _db;
  final OutboxService _outboxService;
  final ProductService _productService;
  final AuthService _authService;

  ReceivingService(this._db, this._outboxService, this._productService, this._authService);

  Future<ReceivingData> receiveItems({
    required String operatorId,
    required List<ReceivingInput> items,
    String? notes,
    String? supplier,
    DateTime? receiptDate,
  }) async {
    final receivingId = _uuid.v7();
    ReceivingData? result;

    await _db.transaction(() async {
      final onboardingService = OnboardingService(_db, _authService);
      final deviceId = await onboardingService.getDeviceId();
      final refNo = await generateRefNo(_db, deviceId, 'receiving');

      String? supplierId;
      if (supplier != null && supplier.trim().isNotEmpty) {
        supplierId = (await CounterpartyService(_db).resolveOrCreateSupplier(supplier)).id;
      }

      await _db.into(_db.receiving).insert(ReceivingCompanion.insert(
        id: receivingId,
        refNo: refNo,
        operatorId: operatorId,
        supplierId: Value(supplierId),
        receiptDate: receiptDate != null ? Value(receiptDate) : const Value.absent(),
        notes: notes != null && notes.isNotEmpty
            ? Value(notes)
            : const Value.absent(),
      ));

      for (final item in items) {
        final unit = await _productService.getUnit(item.unitId);
        final unitName = unit?.name ?? '';
        final unitSymbol = unit?.symbol ?? '';

        String productId;
        String productName;

        if (item.productId != null) {
          productId = item.productId!;
          final existingProduct = await _productService.getProduct(item.productId!);
          productName = existingProduct?.name ?? item.productName ?? '';

          // Update the product master cost to the latest received cost so
          // future receipts default to the most recent unit cost.
          await (_db.update(_db.product)..where((p) => p.id.equals(productId)))
              .write(ProductCompanion(costPrice: Value(item.costPrice)));
        } else {
          productId = _uuid.v7();
          productName = item.productName ?? '';

          await _db.into(_db.product).insert(ProductCompanion.insert(
            id: productId,
            name: productName,
            categoryId: item.categoryId != null ? Value(item.categoryId!) : const Value.absent(),
            unitId: item.unitId,
            costPrice: item.costPrice,
            sellingPrice: 0,
          ));

          await _db.into(_db.stock).insert(StockCompanion.insert(
            productId: productId,
            quantityOnHand: 0,
          ));
        }

        await _db.into(_db.receivingItem).insert(ReceivingItemCompanion.insert(
          id: _uuid.v7(),
          receivingId: receivingId,
          productId: productId,
          productName: productName,
          quantity: item.quantity,
          costPrice: item.costPrice,
          unitId: item.unitId,
          unitName: unitName,
          unitSymbol: unitSymbol,
        ));

        final existingStock = await (_db.select(_db.stock)
          ..where((s) => s.productId.equals(productId)))
            .getSingleOrNull();

        if (existingStock != null) {
          final newQty = existingStock.quantityOnHand + item.quantity;
          await (_db.update(_db.stock)..where((s) => s.productId.equals(productId)))
              .write(StockCompanion(quantityOnHand: Value(newQty)));
        } else {
          await _db.into(_db.stock).insert(StockCompanion.insert(
            productId: productId,
            quantityOnHand: item.quantity,
          ));
        }

        final movementId = _uuid.v7();
        await _db.into(_db.stockMovement).insert(StockMovementCompanion.insert(
          id: movementId,
          productId: productId,
          quantityChange: item.quantity,
          type: 'receiving',
          referenceType: 'receiving',
          referenceId: receivingId,
        ));

        final costLayerService = CostLayerService(_db);
        await costLayerService.createLayer(
          productId: productId,
          quantity: item.quantity,
          unitCost: item.costPrice,
          sourceTransactionId: receivingId,
        );
      }

      await _db.into(_db.outboxEvent).insert(_outboxService.createEvent(
        eventType: 'receiving_created',
        aggregateType: 'receiving',
        aggregateId: receivingId,
        payload: {'refNo': refNo},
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
