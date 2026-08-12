import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:uuid/uuid.dart';

import 'package:storylite/core/database/database.dart';
import 'package:storylite/core/services/auth_service.dart';
import 'package:storylite/core/services/counterparty_service.dart';
import 'package:storylite/core/services/outbox_service.dart';
import 'package:storylite/features/products/application/product_service.dart';
import 'package:storylite/features/receiving/application/receiving_service.dart';
import 'package:storylite/features/sales/application/sale_service.dart';

const _uuid = Uuid();

void main() {
  late AppDatabase db;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  group('CounterpartyService lookups', () {
    test('resolveOrCreateSupplier creates and returns a new supplier', () async {
      final service = CounterpartyService(db);
      final supplier = await service.resolveOrCreateSupplier('  Acme Traders  ');

      expect(supplier.name, 'Acme Traders');
      final rows = await (db.select(db.supplier)).get();
      expect(rows, hasLength(1));
      expect(rows.single.id, supplier.id);
    });

    test('resolveOrCreateSupplier reuses an existing name case-insensitively',
        () async {
      await db.into(db.supplier).insert(SupplierCompanion.insert(
            id: _uuid.v7(),
            name: 'Acme Traders',
          ));

      final service = CounterpartyService(db);
      final supplier = await service.resolveOrCreateSupplier('acme traders');

      final rows = await (db.select(db.supplier)).get();
      expect(rows, hasLength(1));
      expect(rows.single.id, supplier.id);
    });

    test('resolveOrCreateSupplier does not duplicate an accented name',
        () async {
      final service = CounterpartyService(db);
      final first = await service.resolveOrCreateSupplier('Étienne Traders');
      final second = await service.resolveOrCreateSupplier('Étienne Traders');

      expect(second.id, first.id);
      final rows = await (db.select(db.supplier)).get();
      expect(rows, hasLength(1));
    });

    test('resolveOrCreateCustomer creates and returns a new customer',
        () async {
      final service = CounterpartyService(db);
      final customer = await service.resolveOrCreateCustomer('Meklit');

      expect(customer.name, 'Meklit');
      final rows = await (db.select(db.customer)).get();
      expect(rows, hasLength(1));
      expect(rows.single.id, customer.id);
    });

    test('resolveOrCreate throws on empty or whitespace names', () async {
      final service = CounterpartyService(db);
      expect(
        () => service.resolveOrCreateSupplier('   '),
        throwsA(isA<ArgumentError>()),
      );
      expect(
        () => service.resolveOrCreateCustomer(''),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('searchSuppliers returns case-insensitive substring matches',
        () async {
      await db.into(db.supplier).insert(SupplierCompanion.insert(
            id: _uuid.v7(),
            name: 'Acme Traders',
          ));
      await db.into(db.supplier).insert(SupplierCompanion.insert(
            id: _uuid.v7(),
            name: 'Tulu Farms',
          ));

      final service = CounterpartyService(db);
      final results = await service.searchSuppliers('acme');
      expect(results.map((s) => s.name), ['Acme Traders']);

      final empty = await service.searchSuppliers('');
      expect(empty, isEmpty);
    });

    test('searchCustomers returns case-insensitive substring matches',
        () async {
      await db.into(db.customer).insert(CustomerCompanion.insert(
            id: _uuid.v7(),
            name: 'Meklit',
          ));

      final service = CounterpartyService(db);
      final results = await service.searchCustomers('mek');
      expect(results.map((c) => c.name), ['Meklit']);
    });
  });

  group('ReceivingService supplier capture', () {
    test('new supplier name creates a supplier row and links supplierId',
        () async {
      await _seedReceivingData(db);

      final service = _receivingService(db);
      final receipt = await service.receiveItems(
        operatorId: 'op1',
        items: [_receivingInput('p1', 10, 800)],
        supplier: '  Acme Traders  ',
      );

      final suppliers = await (db.select(db.supplier)).get();
      expect(suppliers, hasLength(1));
      expect(suppliers.single.name, 'Acme Traders');

      final stored =
          await (db.select(db.receiving)..where((r) => r.id.equals(receipt.id)))
              .getSingle();
      expect(stored.supplierId, suppliers.single.id);
      expect(stored.notes, isNull);
    });

    test('existing supplier name is reused without duplication', () async {
      await _seedReceivingData(db);
      final existing = await db.into(db.supplier).insertReturning(
            SupplierCompanion.insert(id: _uuid.v7(), name: 'Acme Traders'),
          );

      final service = _receivingService(db);
      await service.receiveItems(
        operatorId: 'op1',
        items: [_receivingInput('p1', 10, 800)],
        supplier: 'acme traders',
      );

      final suppliers = await (db.select(db.supplier)).get();
      expect(suppliers, hasLength(1));
      expect(suppliers.single.id, existing.id);

      final stored = await (db.select(db.receiving)).getSingle();
      expect(stored.supplierId, existing.id);
    });

    test('no supplier name leaves supplierId null and creates no supplier row',
        () async {
      await _seedReceivingData(db);

      final service = _receivingService(db);
      await service.receiveItems(
        operatorId: 'op1',
        items: [_receivingInput('p1', 10, 800)],
      );

      final suppliers = await (db.select(db.supplier)).get();
      expect(suppliers, isEmpty);

      final stored = await (db.select(db.receiving)).getSingle();
      expect(stored.supplierId, isNull);
    });

    test('notes are stored as entered without a supplier line', () async {
      await _seedReceivingData(db);

      final service = _receivingService(db);
      await service.receiveItems(
        operatorId: 'op1',
        items: [_receivingInput('p1', 10, 800)],
        notes: 'Paid in cash',
        supplier: 'Acme Traders',
      );

      final stored = await (db.select(db.receiving)).getSingle();
      expect(stored.notes, 'Paid in cash');
      expect(stored.notes, isNot(contains('Supplier')));
    });
  });

  group('SaleService customer capture', () {
    test('new customer name creates a customer row and links customerId',
        () async {
      await _seedSaleData(db);

      final service = _saleService(db);
      final result = await service.createSale(
        operatorId: 'op1',
        items: [_saleInput('p1', 1)],
        customer: '  Meklit  ',
      );

      final customers = await (db.select(db.customer)).get();
      expect(customers, hasLength(1));
      expect(customers.single.name, 'Meklit');

      final stored =
          await (db.select(db.sale)..where((s) => s.id.equals(result.sale.id)))
              .getSingle();
      expect(stored.customerId, customers.single.id);
    });

    test('existing customer name is reused without duplication', () async {
      await _seedSaleData(db);
      final existing = await db.into(db.customer).insertReturning(
            CustomerCompanion.insert(id: _uuid.v7(), name: 'Meklit'),
          );

      final service = _saleService(db);
      await service.createSale(
        operatorId: 'op1',
        items: [_saleInput('p1', 1)],
        customer: 'meklit',
      );

      final customers = await (db.select(db.customer)).get();
      expect(customers, hasLength(1));
      expect(customers.single.id, existing.id);

      final stored = await (db.select(db.sale)).getSingle();
      expect(stored.customerId, existing.id);
    });

    test('no customer name leaves customerId null and creates no customer row',
        () async {
      await _seedSaleData(db);

      final service = _saleService(db);
      await service.createSale(
        operatorId: 'op1',
        items: [_saleInput('p1', 1)],
      );

      final customers = await (db.select(db.customer)).get();
      expect(customers, isEmpty);

      final stored = await (db.select(db.sale)).getSingle();
      expect(stored.customerId, isNull);
    });
  });
}

ReceivingService _receivingService(AppDatabase db) {
  final outbox = OutboxService(db);
  final products = ProductService(db);
  return ReceivingService(db, outbox, products, AuthService(db));
}

SaleService _saleService(AppDatabase db) {
  final outbox = OutboxService(db);
  final products = ProductService(db);
  return SaleService(db, outbox, products, AuthService(db));
}

ReceivingInput _receivingInput(String productId, double qty, int cost) {
  return ReceivingInput(
    productId: productId,
    unitId: 'u1',
    quantity: qty,
    costPrice: cost,
  );
}

SaleItemInput _saleInput(String productId, int qty) {
  return SaleItemInput(productId: productId, quantity: qty.toDouble());
}

Future<void> _seedReceivingData(AppDatabase db) async {
  await db.into(db.unit).insert(UnitCompanion.insert(
        id: 'u1',
        name: 'Kilogram',
        symbol: 'kg',
        allowsDecimals: const Value(false),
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
        quantityOnHand: 23,
      ));
}

Future<void> _seedSaleData(AppDatabase db) async {
  await db.into(db.unit).insert(UnitCompanion.insert(
        id: 'u1',
        name: 'Kilogram',
        symbol: 'kg',
        allowsDecimals: const Value(false),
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
        quantityOnHand: 23,
      ));
  await db.into(db.inventoryCostLayer).insert(InventoryCostLayerCompanion.insert(
        id: 'l1',
        productId: 'p1',
        originalQuantity: 23,
        remainingQuantity: 23,
        unitCost: 3000,
        sourceTransactionId: 'seed',
      ));
  await db.into(db.user).insert(UserCompanion.insert(
        id: 'op1',
        name: 'Operator',
        pinHash: 'x',
        salt: 'y',
        role: 'operator',
      ));
}
