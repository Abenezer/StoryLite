import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';

import 'package:storylite/core/database/database.dart';
import 'package:storylite/core/services/auth_service.dart';
import 'package:storylite/core/services/counterparty_service.dart';
import 'package:storylite/core/services/outbox_service.dart';
import 'package:storylite/features/inventory/application/stock_service.dart';
import 'package:storylite/features/products/application/product_service.dart';
import 'package:storylite/features/receiving/application/receiving_service.dart';
import 'package:storylite/features/sales/application/sale_service.dart';

void main() {
  late AppDatabase db;
  late AuthService auth;
  late OutboxService outbox;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    auth = AuthService(db);
    outbox = OutboxService(db);
    await _seed(db);
  });

  tearDown(() async {
    await db.close();
  });

  Future<Map<String, dynamic>> lastPayload(String eventType) async {
    final rows = await (db.select(db.outboxEvent)
          ..where((e) => e.eventType.equals(eventType)))
        .get();
    expect(rows, hasLength(1));
    return jsonDecode(rows.single.payload) as Map<String, dynamic>;
  }

  Future<void> expectAuditEnvelope(
    String eventType,
    String aggregateType, {
    String? actorId,
    String? actorName,
    String? refNo,
  }) async {
    final rows = await (db.select(db.outboxEvent)
          ..where((e) => e.eventType.equals(eventType)))
        .get();
    expect(rows, hasLength(1));
    final event = rows.single;
    expect(event.aggregateType, aggregateType);
    expect(event.status, 'pending');

    final payload = jsonDecode(event.payload) as Map<String, dynamic>;
    if (actorId != null) expect(payload['actorId'], actorId);
    if (actorName != null) expect(payload['actorName'], actorName);
    if (refNo != null) expect(payload['refNo'], refNo);
    expect(payload['deviceId'], isNotNull);
    return;
  }

  test('sale_created event carries actor, device and total in-transaction',
      () async {
    final saleService = SaleService(db, outbox);

    await saleService.createSale(
      createdBy: 'op1',
      items: [SaleItemInput(productId: 'p1', quantity: 2)],
    );

    await expectAuditEnvelope('sale_created', 'sale',
        actorId: 'op1', actorName: 'Operator One', refNo: 'SALE-1-1');
    final payload = await lastPayload('sale_created');
    expect(payload['detail'], {'totalAmount': 10000});
  });

  test('sale_voided event carries actor and voided total', () async {
    final saleService = SaleService(db, outbox);
    final sale = await saleService.createSale(
      createdBy: 'op1',
      items: [SaleItemInput(productId: 'p1', quantity: 1)],
    );

    await saleService.voidSale(sale.sale.id, createdBy: 'owner1');

    await expectAuditEnvelope('sale_voided', 'sale',
        actorId: 'owner1', actorName: 'Owner', refNo: 'SALE-1-1');
    final payload = await lastPayload('sale_voided');
    expect(payload['detail'], {'totalAmount': 5000});
  });

  test('receiving_created event carries actor, device and total cost',
      () async {
    final receivingService =
        ReceivingService(db, outbox, ProductService(db));

    await receivingService.receiveItems(
      createdBy: 'op1',
      items: [
        ReceivingInput(
          productId: 'p1',
          unitId: 'u1',
          quantity: 10,
          costPrice: 4000,
        ),
      ],
    );

    await expectAuditEnvelope('receiving_created', 'receiving',
        actorId: 'op1', actorName: 'Operator One', refNo: 'REC-1-1');
    final payload = await lastPayload('receiving_created');
    expect(payload['detail'], {'totalCost': 40000});
  });

  test('stock_adjusted event carries actor and before/after quantities',
      () async {
    final stockService = StockService(db, outbox);

    await stockService.adjustStock(
      createdBy: 'op1',
      productId: 'p1',
      quantityChange: -3,
      reason: 'damaged',
    );

    await expectAuditEnvelope('stock_adjusted', 'stock_adjustment',
        actorId: 'op1', actorName: 'Operator One', refNo: 'ADJ-1-1');
    final payload = await lastPayload('stock_adjusted');
    expect(payload['detail'], {
      'previousQuantity': 10.0,
      'newQuantity': 7.0,
      'quantityChange': -3.0,
    });
  });

  test('document events stay pending and the actor name is a snapshot',
      () async {
    final saleService = SaleService(db, outbox);
    await saleService.createSale(
      createdBy: 'op1',
      items: [SaleItemInput(productId: 'p1', quantity: 1)],
    );

    await auth.deleteUser('op1', actingUserId: 'owner1');
    await saleService.createSale(
      createdBy: 'owner1',
      items: [SaleItemInput(productId: 'p1', quantity: 1)],
    );

    final rows = await (db.select(db.outboxEvent)
          ..where((e) => e.eventType.equals('sale_created')))
        .get();
    expect(rows, hasLength(2));
    for (final row in rows) {
      expect(row.status, 'pending');
    }

    final firstPayload = jsonDecode(rows[0].payload) as Map<String, dynamic>;
    expect(firstPayload['actorName'], 'Operator One');
  });

  group('entity events', () {
    test('product_created records the creator and product_updated records price change',
        () async {
      final productService = ProductService(db);

      final product = await productService.createProduct(
        name: 'Pasta',
        unitId: 'u1',
        costPrice: 1500,
        sellingPrice: 2500,
        createdBy: 'op1',
      );
      expect(product.createdBy, 'op1');
      expect(product.createdByName, 'Operator One');

      await productService.updateProduct(
        id: product.id,
        name: 'Pasta',
        unitId: 'u1',
        costPrice: 1800,
        sellingPrice: 3000,
        allowPriceOverride: false,
        createdBy: 'owner1',
      );

      await expectAuditEnvelope('product_created', 'product',
          actorId: 'op1', actorName: 'Operator One');
      await expectAuditEnvelope('product_updated', 'product',
          actorId: 'owner1', actorName: 'Owner');
      final payload = await lastPayload('product_updated');
      expect(payload['detail']['costPrice'], {'from': 1500, 'to': 1800});
      expect(payload['detail']['sellingPrice'], {'from': 2500, 'to': 3000});
    });

    test('toggleActive records isActive before/after', () async {
      final productService = ProductService(db);

      await productService.toggleActive('p1', false, createdBy: 'op1');

      await expectAuditEnvelope('product_updated', 'product',
          actorId: 'op1', actorName: 'Operator One');
      final payload = await lastPayload('product_updated');
      expect(payload['detail']['isActive'], {'from': true, 'to': false});
    });

    test('unit_created and category_created events fire', () async {
      final productService = ProductService(db);

      final unit = await productService.createUnit(
        name: 'Box',
        symbol: 'bx',
        allowsDecimals: false,
        createdBy: 'op1',
      );
      expect(unit.createdBy, 'op1');
      expect(unit.createdByName, 'Operator One');

      final category = await productService.createCategory('Drinks',
          createdBy: 'owner1');
      expect(category.createdBy, 'owner1');
      expect(category.createdByName, 'Owner');

      await expectAuditEnvelope('unit_created', 'unit',
          actorId: 'op1', actorName: 'Operator One');
      await expectAuditEnvelope('category_created', 'product_category',
          actorId: 'owner1', actorName: 'Owner');
    });

    test('user_created during onboarding records the owner as its own creator',
        () async {
      final fresh = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(fresh.close);
      final freshAuth = AuthService(fresh);
      await fresh.into(fresh.settings).insert(SettingsCompanion.insert(
        key: 'deviceId',
        value: '7',
      ));

      final owner = await freshAuth.createUser(
        name: 'Bootstrap Owner',
        pin: '1234',
        role: 'owner',
      );

      final rows = await (fresh.select(fresh.outboxEvent)
            ..where((e) => e.eventType.equals('user_created')))
          .get();
      expect(rows, hasLength(1));
      expect(rows.single.status, 'pending');
      final payload = jsonDecode(rows.single.payload) as Map<String, dynamic>;
      expect(payload['actorId'], owner.id);
      expect(payload['actorName'], 'Bootstrap Owner');
      expect(payload['deviceId'], 7);
    });

    test('user_created by an owner and user_deleted snapshot the target', () async {
      final created = await auth.createUser(
        name: 'Temp Operator',
        pin: '5678',
        role: 'operator',
        actingUserId: 'owner1',
      );

      final createdRows = await (db.select(db.outboxEvent)
            ..where((e) => e.eventType.equals('user_created')))
          .get();
      expect(createdRows, hasLength(1));
      final createdPayload =
          jsonDecode(createdRows.single.payload) as Map<String, dynamic>;
      expect(createdPayload['actorId'], 'owner1');
      expect(createdPayload['actorName'], 'Owner');
      expect(createdPayload['name'], 'Temp Operator');

      await auth.deleteUser(created.id, actingUserId: 'owner1');

      final deletedRows = await (db.select(db.outboxEvent)
            ..where((e) => e.eventType.equals('user_deleted')))
          .get();
      expect(deletedRows, hasLength(1));
      final deletedPayload =
          jsonDecode(deletedRows.single.payload) as Map<String, dynamic>;
      expect(deletedPayload['actorName'], 'Owner');
      expect(deletedPayload['name'], 'Temp Operator');
      expect(deletedPayload['role'], 'operator');
    });

    test('supplier and customer creation captures the document creator', () async {
      final service = CounterpartyService(db);

      final supplier = await service.resolveOrCreateSupplier('Acme',
          createdBy: 'op1');
      expect(supplier.createdBy, 'op1');
      expect(supplier.createdByName, 'Operator One');

      final customer = await service.resolveOrCreateCustomer('Meklit',
          createdBy: 'owner1');
      expect(customer.createdBy, 'owner1');
      expect(customer.createdByName, 'Owner');

      final reused = await service.resolveOrCreateSupplier('acme',
          createdBy: 'owner1');
      expect(reused.id, supplier.id);
    });

    test('on-the-fly product creation during receiving fires product_created',
        () async {
      final receivingService =
          ReceivingService(db, outbox, ProductService(db));

      await receivingService.receiveItems(
        createdBy: 'op1',
        items: [
          ReceivingInput(
            productId: null,
            productName: 'New Item',
            unitId: 'u1',
            quantity: 5,
            costPrice: 2000,
          ),
        ],
      );

      final rows = await (db.select(db.outboxEvent)
            ..where((e) => e.eventType.equals('product_created')))
          .get();
      expect(rows, hasLength(1));
      final payload = jsonDecode(rows.single.payload) as Map<String, dynamic>;
      expect(payload['name'], 'New Item');
      expect(payload['actorName'], 'Operator One');

      final product = await ProductService(db).getProduct(rows.single.aggregateId);
      expect(product!.createdBy, 'op1');
      expect(product.createdByName, 'Operator One');
    });
  });
}

Future<void> _seed(AppDatabase db) async {
  await db.into(db.user).insert(UserCompanion.insert(
    id: 'owner1',
    name: 'Owner',
    pinHash: 'x',
    salt: 'x',
    role: 'owner',
  ));
  await db.into(db.user).insert(UserCompanion.insert(
    id: 'op1',
    name: 'Operator One',
    pinHash: 'x',
    salt: 'x',
    role: 'operator',
  ));

  await db.into(db.settings).insert(SettingsCompanion.insert(
    key: 'deviceId',
    value: '1',
  ));

  await db.into(db.unit).insert(UnitCompanion.insert(
    id: 'u1',
    name: 'Kilogram',
    symbol: 'kg',
  ));
  await db.into(db.product).insert(ProductCompanion.insert(
    id: 'p1',
    name: 'Sugar',
    unitId: 'u1',
    costPrice: 3000,
    sellingPrice: 5000,
  ));
  await db.into(db.stock).insert(StockCompanion.insert(
    productId: 'p1',
    quantityOnHand: 10,
  ));
  await db.into(db.inventoryCostLayer).insert(InventoryCostLayerCompanion.insert(
    id: 'l1',
    productId: 'p1',
    originalQuantity: 10,
    remainingQuantity: 10,
    unitCost: 3000,
    sourceTransactionId: 'seed',
  ));
}
