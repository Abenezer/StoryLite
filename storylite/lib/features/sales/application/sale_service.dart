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

class SaleItemInput {
  final String productId;
  final double quantity;
  final int? overrideUnitPrice;

  SaleItemInput({
    required this.productId,
    required this.quantity,
    this.overrideUnitPrice,
  });
}

class CreateSaleResult {
  final SaleData sale;
  final List<SaleItemData> items;

  CreateSaleResult({required this.sale, required this.items});
}

class SaleService {
  final AppDatabase _db;
  final OutboxService _outboxService;
  final ProductService _productService;
  final AuthService _authService;

  SaleService(this._db, this._outboxService, this._productService, this._authService);

  Future<CreateSaleResult> createSale({
    required String operatorId,
    required List<SaleItemInput> items,
    String? customer,
  }) async {
    final saleId = _uuid.v7();
    CreateSaleResult? result;

    await _db.transaction(() async {
      final costLayerService = CostLayerService(_db);
      final onboardingService = OnboardingService(_db, _authService);
      final deviceId = await onboardingService.getDeviceId();
      final refNo = await generateRefNo(_db, deviceId, 'sale');

      int totalAmount = 0;
      final saleItemCompanions = <SaleItemCompanion>[];

      for (final input in items) {
        final product = await (_db.select(_db.product)
          ..where((p) => p.id.equals(input.productId)))
            .getSingle();

        final unit = await (_db.select(_db.unit)
          ..where((u) => u.id.equals(product.unitId)))
            .getSingle();

        final stock = await (_db.select(_db.stock)
          ..where((s) => s.productId.equals(input.productId)))
            .getSingle();

        final currentStock = stock.quantityOnHand;
        if (currentStock < input.quantity) {
          throw Exception('Insufficient stock for ${product.name}: have $currentStock ${unit.symbol}, need ${input.quantity} ${unit.symbol}');
        }

        int unitPrice = input.overrideUnitPrice ?? product.sellingPrice;

        if (input.overrideUnitPrice != null && !product.allowPriceOverride) {
          unitPrice = product.sellingPrice;
        }

        final subtotal = (unitPrice * input.quantity).round();
        totalAmount += subtotal;

        final layerConsumptions = await costLayerService.consumeLayers(
          productId: input.productId,
          quantity: input.quantity,
        );

        final cogs = layerConsumptions.fold<int>(0, (sum, lc) => sum + lc.consumedCost);

        saleItemCompanions.add(SaleItemCompanion.insert(
          id: _uuid.v7(),
          saleId: saleId,
          productId: input.productId,
          productName: product.name,
          quantity: input.quantity,
          unitPrice: unitPrice,
          costPrice: product.costPrice,
          subtotal: subtotal,
          cogs: Value(cogs),
          unitId: unit.id,
          unitName: unit.name,
          unitSymbol: unit.symbol,
        ));
      }

      String? customerId;
      if (customer != null && customer.trim().isNotEmpty) {
        customerId = (await CounterpartyService(_db).resolveOrCreateCustomer(customer)).id;
      }

      await _db.into(_db.sale).insert(SaleCompanion.insert(
        id: saleId,
        refNo: refNo,
        operatorId: operatorId,
        totalAmount: totalAmount,
        customerId: Value(customerId),
      ));

      for (final item in saleItemCompanions) {
        await _db.into(_db.saleItem).insert(item);
      }

      for (final input in items) {
        final stock = await (_db.select(_db.stock)
          ..where((s) => s.productId.equals(input.productId)))
            .getSingle();

        final newQty = stock.quantityOnHand - input.quantity;
        await (_db.update(_db.stock)..where((s) => s.productId.equals(input.productId)))
            .write(StockCompanion(quantityOnHand: Value(newQty)));

        await _db.into(_db.stockMovement).insert(StockMovementCompanion.insert(
          id: _uuid.v7(),
          productId: input.productId,
          quantityChange: -input.quantity,
          type: 'sale',
          referenceType: 'sale',
          referenceId: saleId,
        ));
      }

      await _db.into(_db.outboxEvent).insert(_outboxService.createEvent(
        eventType: 'sale_created',
        aggregateType: 'sale',
        aggregateId: saleId,
        payload: {'refNo': refNo},
      ));

      final sale = await ((_db.select(_db.sale)..where((s) => s.id.equals(saleId)))).getSingle();
      final saleItems = await (_db.select(_db.saleItem)
        ..where((si) => si.saleId.equals(saleId)))
          .get();

      result = CreateSaleResult(sale: sale, items: saleItems);
    });

    return result!;
  }

  Future<void> voidSale(String saleId) async {
    await _db.transaction(() async {
      final costLayerService = CostLayerService(_db);

      final sale = await (_db.select(_db.sale)
        ..where((s) => s.id.equals(saleId)))
          .getSingle();

      if (sale.saleStatus == 'voided') {
        throw Exception('Sale is already voided');
      }

      await (_db.update(_db.sale)..where((s) => s.id.equals(saleId))).write(
        SaleCompanion(
          saleStatus: const Value('voided'),
          voidedAt: Value(DateTime.now()),
        ),
      );

      final items = await (_db.select(_db.saleItem)
        ..where((si) => si.saleId.equals(saleId)))
          .get();

      for (final item in items) {
        final stock = await (_db.select(_db.stock)
          ..where((s) => s.productId.equals(item.productId)))
            .getSingle();

        final newQty = stock.quantityOnHand + item.quantity;
        await (_db.update(_db.stock)..where((s) => s.productId.equals(item.productId)))
            .write(StockCompanion(quantityOnHand: Value(newQty)));

        await _db.into(_db.stockMovement).insert(StockMovementCompanion.insert(
          id: _uuid.v7(),
          productId: item.productId,
          quantityChange: item.quantity,
          type: 'sale_void',
          referenceType: 'sale',
          referenceId: saleId,
        ));

        await costLayerService.restoreLayers(
          productId: item.productId,
          quantity: item.quantity,
        );
      }

      await _db.into(_db.outboxEvent).insert(_outboxService.createEvent(
        eventType: 'sale_voided',
        aggregateType: 'sale',
        aggregateId: saleId,
        payload: {'refNo': sale.refNo},
      ));
    });
  }

  Future<List<SaleData>> getSales() async {
    return (_db.select(_db.sale)..orderBy([(s) => OrderingTerm(expression: s.createdAt, mode: OrderingMode.desc)])).get();
  }

  Future<SaleData?> getSale(String id) async {
    return (_db.select(_db.sale)..where((s) => s.id.equals(id))).getSingleOrNull();
  }

  Future<List<SaleItemData>> getSaleItems(String saleId) async {
    return (_db.select(_db.saleItem)..where((si) => si.saleId.equals(saleId))).get();
  }
}
