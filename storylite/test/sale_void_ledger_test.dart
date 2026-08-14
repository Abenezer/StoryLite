import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:uuid/uuid.dart';

import 'package:storylite/core/database/database.dart';
import 'package:storylite/core/services/cash_service.dart';
import 'package:storylite/core/services/outbox_service.dart';
import 'package:storylite/core/services/stock_batch_service.dart';
import 'package:storylite/features/sales/application/sale_service.dart';

const _uuid = Uuid();

void main() {
  late AppDatabase db;
  late SaleService saleService;
  late StockBatchService batches;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    saleService = SaleService(db, OutboxService(db));
    batches = StockBatchService(db);
    await db.into(db.settings).insert(SettingsCompanion.insert(
      key: 'deviceId',
      value: '1',
    ));
    await _seedProduct(db, id: 'p1', name: 'Milk', hasExpiryDate: true);
    await _seedProduct(db, id: 'p2', name: 'Sugar');
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> seedUser(String id, String name, String role) async {
    await db.into(db.user).insert(UserCompanion.insert(
      id: id,
      name: name,
      pinHash: 'x',
      salt: 'y',
      role: role,
    ));
  }

  group('SaleItemBatch ledger', () {
    test('writes one ledger row per consumed batch', () async {
      await seedUser('owner1', 'Owner', 'owner');
      await batches.createBatch(
        productId: 'p1',
        quantity: 100,
        unitCost: 4000,
        sourceTransactionId: 'rx-1',
        expiryDate: DateTime(2027, 6, 1),
      );
      await batches.createBatch(
        productId: 'p1',
        quantity: 50,
        unitCost: 4500,
        sourceTransactionId: 'rx-2',
        expiryDate: DateTime(2026, 6, 1),
      );

      final result = await saleService.createSale(
        createdBy: 'owner1',
        items: [SaleItemInput(productId: 'p1', quantity: 120)],
      );

      final ledger = await (db.select(db.saleItemBatch)).get();
      expect(ledger, hasLength(2));

      final saleItem = result.items.single;
      final saleItemLedger =
          ledger.where((l) => l.saleItemId == saleItem.id).toList()
            ..sort((a, b) => a.unitCost.compareTo(b.unitCost));
      expect(saleItemLedger[0].consumedQuantity, 70);
      expect(saleItemLedger[0].unitCost, 4000);
      expect(saleItemLedger[1].consumedQuantity, 50);
      expect(saleItemLedger[1].unitCost, 4500);

      expect(saleItem.cogs, 50 * 4500 + 70 * 4000);
    });

    test('void restores exactly the ledger batches and keeps the rows', () async {
      await seedUser('owner1', 'Owner', 'owner');
      await batches.createBatch(
        productId: 'p1',
        quantity: 100,
        unitCost: 4000,
        sourceTransactionId: 'rx-1',
        expiryDate: DateTime(2027, 6, 1),
      );
      await batches.createBatch(
        productId: 'p1',
        quantity: 50,
        unitCost: 4500,
        sourceTransactionId: 'rx-2',
        expiryDate: DateTime(2026, 6, 1),
      );

      final result = await saleService.createSale(
        createdBy: 'owner1',
        items: [SaleItemInput(productId: 'p1', quantity: 120)],
      );

      expect(await batches.getQuantityOnHand('p1'), 30);

      await saleService.voidSale(result.sale.id, createdBy: 'owner1');

      // Exactly the consumed batches are restored.
      expect(await batches.getQuantityOnHand('p1'), 150);
      final batchesForP1 = await (db.select(db.stockBatch)
            ..where((t) => t.productId.equals('p1')))
          .get();
      expect(batchesForP1, hasLength(2));
      expect(batchesForP1[0].remainingQuantity, 100);
      expect(batchesForP1[1].remainingQuantity, 50);

      // Ledger rows survive the void (append-only, ADR-0005).
      final ledger = await (db.select(db.saleItemBatch)).get();
      expect(ledger, hasLength(2));
    });

    test('void restores cross-batch consumption for a non-expiry product', () async {
      await seedUser('owner1', 'Owner', 'owner');
      await batches.createBatch(
        productId: 'p2',
        quantity: 30,
        unitCost: 5000,
        sourceTransactionId: 'rx-old',
      );
      await batches.createBatch(
        productId: 'p2',
        quantity: 40,
        unitCost: 6000,
        sourceTransactionId: 'rx-new',
      );

      final result = await saleService.createSale(
        createdBy: 'owner1',
        items: [SaleItemInput(productId: 'p2', quantity: 30)],
      );

      expect(await batches.getQuantityOnHand('p2'), 40);

      await saleService.voidSale(result.sale.id, createdBy: 'owner1');

      expect(await batches.getQuantityOnHand('p2'), 70);
      final all = await (db.select(db.stockBatch)
            ..where((t) => t.productId.equals('p2')))
          .get();
      expect(all.first.remainingQuantity, 30);
      expect(all[1].remainingQuantity, 40);
    });
  });

  group('Cash payment method', () {
    test('cash sale books an (in, sale) receipt; void books (out, refund)',
        () async {
      await seedUser('owner1', 'Owner', 'owner');
      await batches.createBatch(
        productId: 'p2',
        quantity: 100,
        unitCost: 4000,
        sourceTransactionId: 'rx-1',
      );

      final result = await saleService.createSale(
        createdBy: 'owner1',
        items: [SaleItemInput(productId: 'p2', quantity: 10)],
      );

      final rows = await (db.select(db.cashTransaction)).get();
      expect(rows, hasLength(1));
      expect(rows.single.direction, 'in');
      expect(rows.single.type, 'sale');
      expect(rows.single.saleId, result.sale.id);
      expect(rows.single.amount, result.sale.totalAmount);
      expect(rows.single.refNo, startsWith('CASH-'));

      await saleService.voidSale(result.sale.id, createdBy: 'owner1');

      final afterVoid = await (db.select(db.cashTransaction)
            ..orderBy([(t) => OrderingTerm(expression: t.createdAt)]))
          .get();
      expect(afterVoid, hasLength(2));
      final reversal = afterVoid.last;
      expect(reversal.direction, 'out');
      expect(reversal.type, 'refund');
      expect(reversal.saleId, result.sale.id);
      expect(reversal.amount, result.sale.totalAmount);

      // The pair self-cancels in the drawer.
      expect(await CashService(db).getDrawerBalance(), 0);
    });

    test('credit sale books no cash row and a void writes none either',
        () async {
      await seedUser('owner1', 'Owner', 'owner');
      await batches.createBatch(
        productId: 'p2',
        quantity: 100,
        unitCost: 4000,
        sourceTransactionId: 'rx-1',
      );

      final result = await saleService.createSale(
        createdBy: 'owner1',
        items: [SaleItemInput(productId: 'p2', quantity: 10)],
        customer: 'Mulu',
        paymentMethod: 'credit',
      );

      expect(await (db.select(db.cashTransaction)).get(), isEmpty);

      await saleService.voidSale(result.sale.id, createdBy: 'owner1');

      expect(await (db.select(db.cashTransaction)).get(), isEmpty);
      expect(await CashService(db).getDrawerBalance(), 0);
    });
  });

  group('Expired stock warning', () {
    test('sale of expired stock surfaces the product name', () async {
      await seedUser('owner1', 'Owner', 'owner');
      await batches.createBatch(
        productId: 'p1',
        quantity: 100,
        unitCost: 4000,
        sourceTransactionId: 'rx-1',
        expiryDate: DateTime(2020, 1, 1),
      );

      final result = await saleService.createSale(
        createdBy: 'owner1',
        items: [SaleItemInput(productId: 'p1', quantity: 10)],
      );

      expect(result.expiredProductNames, contains('Milk'));
    });

    test('fresh stock produces no warning', () async {
      await seedUser('owner1', 'Owner', 'owner');
      await batches.createBatch(
        productId: 'p2',
        quantity: 100,
        unitCost: 4000,
        sourceTransactionId: 'rx-1',
      );

      final result = await saleService.createSale(
        createdBy: 'owner1',
        items: [SaleItemInput(productId: 'p2', quantity: 10)],
      );

      expect(result.expiredProductNames, isEmpty);
    });
  });
}

Future<void> _seedProduct(
  AppDatabase db, {
  required String id,
  required String name,
  bool hasExpiryDate = false,
}) async {
  final unitId = _uuid.v7();
  await db.into(db.unit).insert(UnitCompanion.insert(
    id: unitId,
    name: 'Piece',
    symbol: 'pc',
    allowsDecimals: const Value(false),
  ));
  await db.into(db.product).insert(ProductCompanion.insert(
    id: id,
    name: name,
    unitId: unitId,
    costPrice: 4000,
    sellingPrice: 6000,
    hasExpiryDate: Value(hasExpiryDate),
  ));
}
