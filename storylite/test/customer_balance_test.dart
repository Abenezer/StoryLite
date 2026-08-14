import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';

import 'package:storylite/core/database/database.dart';
import 'package:storylite/core/services/cash_service.dart';
import 'package:storylite/core/services/outbox_service.dart';
import 'package:storylite/core/services/stock_batch_service.dart';
import 'package:storylite/features/sales/application/customer_balance_service.dart';
import 'package:storylite/features/sales/application/sale_service.dart';

void main() {
  late AppDatabase db;
  late SaleService sales;
  late CashService cash;
  late CustomerBalanceService balances;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    sales = SaleService(db, OutboxService(db));
    cash = CashService(db);
    balances = CustomerBalanceService(db);
    await db.into(db.settings).insert(SettingsCompanion.insert(
      key: 'deviceId',
      value: '1',
    ));
    await _seedUser(db, 'u1', 'Owner', 'owner');
    await _seedProduct(db, id: 'p1', name: 'Sugar', cost: 3000, price: 5000);
    await _seedCustomer(db, 'c1', 'Mulu');
    await _seedCustomer(db, 'c2', 'Kebede');
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> seedStock(double qty) async {
    await db.into(db.stockBatch).insert(StockBatchCompanion.insert(
      id: _newId(),
      productId: 'p1',
      originalQuantity: qty,
      remainingQuantity: qty,
      unitCost: 3000,
      sourceTransactionId: 'seed',
    ));
  }

  Future<String> creditSale({
    required String customerId,
    int qty = 1,
    DateTime? at,
  }) async {
    await seedStock(100);
    final r = await sales.createSale(
      createdBy: 'u1',
      items: [SaleItemInput(productId: 'p1', quantity: qty.toDouble())],
      customer: customerId == 'c1' ? 'Mulu' : 'Kebede',
      paymentMethod: 'credit',
    );
    if (at != null) {
      await (db.update(db.sale)..where((s) => s.id.equals(r.sale.id)))
          .write(SaleCompanion(createdAt: Value(at)));
    }
    return r.sale.id;
  }

  /// Backdates the most recent ledger row to [at].
  Future<void> backdateCash(DateTime at) async {
    final last = await (db.select(db.cashTransaction)
          ..orderBy([(t) => OrderingTerm(expression: t.createdAt)])
          ..limit(1))
        .get();
    if (last.isEmpty) return;
    await (db.update(db.cashTransaction)..where((t) => t.id.equals(last.single.id)))
        .write(CashTransactionCompanion(createdAt: Value(at)));
  }

  group('derived balance', () {
    test('active credit sales − payments + manual refunds', () async {
      await creditSale(customerId: 'c1');
      await creditSale(customerId: 'c1');
      expect(await balances.getBalance('c1'), 10000);

      await cash.bookCashTransaction(
        direction: 'in',
        type: 'customer_payment',
        amount: 3000,
        customerId: 'c1',
        createdBy: 'u1',
      );
      expect(await balances.getBalance('c1'), 7000);

      await cash.bookCashTransaction(
        direction: 'out',
        type: 'refund',
        amount: 500,
        customerId: 'c1',
        createdBy: 'u1',
      );
      expect(await balances.getBalance('c1'), 7500);
    });

    test('voided credit sales drop out of the balance', () async {
      await creditSale(customerId: 'c1');
      final second = await creditSale(customerId: 'c1');

      expect(await balances.getBalance('c1'), 10000);

      await sales.voidSale(second, createdBy: 'u1');
      expect(await balances.getBalance('c1'), 5000);
    });

    test('sale-void refund reversal does not change the credit balance',
        () async {
      // A cash sale to a named customer, then voided.
      await seedStock(100);
      final r = await sales.createSale(
        createdBy: 'u1',
        items: [SaleItemInput(productId: 'p1', quantity: 2)],
        customer: 'Mulu',
      );
      await sales.voidSale(r.sale.id, createdBy: 'u1');

      // The reversal is a refund row with saleId, but it is not a credit event.
      expect(await balances.getBalance('c1'), 0);
      expect(await balances.getStatement('c1'), isEmpty);
    });

    test('balances list aggregates per customer', () async {
      await creditSale(customerId: 'c1', qty: 1);
      await creditSale(customerId: 'c2', qty: 2);
      await cash.bookCashTransaction(
        direction: 'in',
        type: 'customer_payment',
        amount: 2000,
        customerId: 'c1',
        createdBy: 'u1',
      );

      final list = await balances.getBalances();
      final byId = {for (final b in list) b.customerId: b};
      expect(byId['c1']!.balance, 3000);
      expect(byId['c2']!.balance, 10000);
      expect(byId['c1']!.customerName, 'Mulu');
    });
  });

  group('statement', () {
    test('lists credit sales, payments and refunds with running balance',
        () async {
      final t0 = DateTime(2026, 1, 1, 9, 0, 0);
      await creditSale(customerId: 'c1', at: t0);
      await cash.bookCashTransaction(
        direction: 'in',
        type: 'customer_payment',
        amount: 2000,
        customerId: 'c1',
        createdBy: 'u1',
      );
      await backdateCash(t0.add(const Duration(hours: 1)));
      await cash.bookCashTransaction(
        direction: 'out',
        type: 'refund',
        amount: 300,
        customerId: 'c1',
        createdBy: 'u1',
      );
      await backdateCash(t0.add(const Duration(hours: 2)));

      final entries = await balances.getStatement('c1');
      expect(entries.map((e) => e.kind).toList(),
          ['credit_sale', 'payment', 'refund']);
      expect(entries[0].signedAmount, 5000);
      expect(entries[0].runningBalance, 5000);
      expect(entries[1].signedAmount, -2000);
      expect(entries[1].runningBalance, 3000);
      expect(entries[2].signedAmount, 300);
      expect(entries[2].runningBalance, 3300);

      // Final running balance equals the derived balance.
      expect(await balances.getBalance('c1'), 3300);
    });

    test('a voided credit sale appears as a negative entry in order',
        () async {
      final t0 = DateTime(2026, 1, 1, 9, 0, 0);
      final first = await creditSale(customerId: 'c1', at: t0);
      await creditSale(
          customerId: 'c1', at: t0.add(const Duration(days: 1)));

      await sales.voidSale(first, createdBy: 'u1');

      final entries = await balances.getStatement('c1');
      expect(entries.map((e) => e.kind).toList(),
          ['credit_sale', 'credit_sale', 'credit_sale_void']);

      final running = entries.last.runningBalance;
      expect(running, 5000);
      expect(await balances.getBalance('c1'), 5000);
    });
  });
}

Future<void> _seedUser(AppDatabase db, String id, String name, String role) async {
  await db.into(db.user).insert(UserCompanion.insert(
    id: id,
    name: name,
    pinHash: 'x',
    salt: 'y',
    role: role,
  ));
}

Future<void> _seedProduct(AppDatabase db,
    {required String id,
    required String name,
    required int cost,
    required int price}) async {
  final unitId = _newId();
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
    costPrice: cost,
    sellingPrice: price,
  ));
}

Future<void> _seedCustomer(AppDatabase db, String id, String name) async {
  await db.into(db.customer).insert(CustomerCompanion.insert(
    id: id,
    name: name,
  ));
}

String _newId() => 'seed-${DateTime.now().microsecondsSinceEpoch}';
