import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';

import 'package:storylite/core/database/database.dart';
import 'package:storylite/core/services/cash_service.dart';

void main() {
  late AppDatabase db;
  late CashService cash;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    cash = CashService(db);
    await db.into(db.settings).insert(SettingsCompanion.insert(
      key: 'deviceId',
      value: '3',
    ));
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> seedUser(String id, String name) async {
    await db.into(db.user).insert(UserCompanion.insert(
      id: id,
      name: name,
      pinHash: 'x',
      salt: 'y',
      role: 'owner',
    ));
  }

  group('bookCashTransaction', () {
    test('books a sale receipt as (in, sale) with CASH refNo', () async {
      await seedUser('u1', 'Owner');

      final row = await cash.bookCashTransaction(
        direction: 'in',
        type: 'sale',
        amount: 10000,
        saleId: 's1',
        createdBy: 'u1',
      );

      expect(row.direction, 'in');
      expect(row.type, 'sale');
      expect(row.amount, 10000);
      expect(row.saleId, 's1');
      expect(row.refNo, 'CASH-3-1');

      final second = await cash.bookCashTransaction(
        direction: 'out',
        type: 'expense',
        amount: 500,
        note: 'rent',
        createdBy: 'u1',
      );
      expect(second.refNo, 'CASH-3-2');
    });

    test('every movement type writes the expected row', () async {
      await seedUser('u1', 'Owner');

      await cash.bookCashTransaction(
          direction: 'in', type: 'customer_payment', amount: 2000, customerId: 'c1', createdBy: 'u1');
      await cash.bookCashTransaction(
          direction: 'out', type: 'expense', amount: 300, note: 'water', createdBy: 'u1');
      await cash.bookCashTransaction(
          direction: 'out', type: 'owner_withdrawal', amount: 1000, createdBy: 'u1');
      await cash.bookCashTransaction(
          direction: 'in', type: 'owner_deposit', amount: 4000, createdBy: 'u1');
      await cash.bookCashTransaction(
          direction: 'out', type: 'refund', amount: 150, customerId: 'c1', createdBy: 'u1');

      final rows = await cash.getLedger();
      expect(rows, hasLength(5));
      expect(rows.map((r) => r.type).toSet(),
          {'customer_payment', 'expense', 'owner_withdrawal', 'owner_deposit', 'refund'});
    });

    test('customer_payment and manual refund require a customer', () async {
      await seedUser('u1', 'Owner');

      expect(
        () => cash.bookCashTransaction(
            direction: 'in', type: 'customer_payment', amount: 100, createdBy: 'u1'),
        throwsArgumentError,
      );
      expect(
        () => cash.bookCashTransaction(
            direction: 'out', type: 'refund', amount: 100, createdBy: 'u1'),
        throwsArgumentError,
      );
    });

    test('amount must be positive', () async {
      await seedUser('u1', 'Owner');
      expect(
        () => cash.bookCashTransaction(
            direction: 'in', type: 'sale', amount: 0, createdBy: 'u1'),
        throwsArgumentError,
      );
    });

    test('writes a cash_transaction_booked outbox event in-transaction', () async {
      await seedUser('u1', 'Owner');

      await cash.bookCashTransaction(
          direction: 'out', type: 'expense', amount: 700, createdBy: 'u1');

      final events = await (db.select(db.outboxEvent)).get();
      expect(events, hasLength(1));
      expect(events.single.eventType, 'cash_transaction_booked');
      expect(events.single.aggregateType, 'cash_transaction');
      expect(events.single.payload, contains('CASH-3-1'));
    });
  });

  group('drawer balance and ledger', () {
    test('drawer balance is sum(in) minus sum(out)', () async {
      await seedUser('u1', 'Owner');
      await cash.bookCashTransaction(direction: 'in', type: 'sale', amount: 5000, saleId: 's1', createdBy: 'u1');
      await cash.bookCashTransaction(direction: 'in', type: 'sale', amount: 3000, saleId: 's2', createdBy: 'u1');
      await cash.bookCashTransaction(direction: 'out', type: 'expense', amount: 1000, createdBy: 'u1');
      await cash.bookCashTransaction(direction: 'out', type: 'owner_withdrawal', amount: 500, createdBy: 'u1');
      await cash.bookCashTransaction(direction: 'in', type: 'owner_deposit', amount: 2000, createdBy: 'u1');

      expect(await cash.getDrawerBalance(), 5000 + 3000 - 1000 - 500 + 2000);
    });

    test('ledgerNet honours the [from, to) window', () async {
      await seedUser('u1', 'Owner');
      // DateTime columns store at second granularity, so seed explicit
      // timestamps to control the window precisely.
      final t0 = DateTime(2026, 1, 1, 9, 0, 0);
      await _insertCash(db,
          refNo: 'CASH-3-1',
          direction: 'in',
          type: 'sale',
          amount: 1000,
          createdAt: t0);
      await _insertCash(db,
          refNo: 'CASH-3-2',
          direction: 'out',
          type: 'expense',
          amount: 400,
          createdAt: t0.add(const Duration(seconds: 10)));
      await _insertCash(db,
          refNo: 'CASH-3-3',
          direction: 'in',
          type: 'owner_deposit',
          amount: 900,
          createdAt: t0.add(const Duration(seconds: 20)));
      await _insertCash(db,
          refNo: 'CASH-3-4',
          direction: 'out',
          type: 'owner_withdrawal',
          amount: 200,
          createdAt: t0.add(const Duration(seconds: 40)));

      // Window [t0+5s, t0+30s): the expense and the deposit only.
      expect(
        await cash.ledgerNet(
          from: t0.add(const Duration(seconds: 5)),
          to: t0.add(const Duration(seconds: 30)),
        ),
        -400 + 900,
      );
      // No lower bound: everything up to t0+30s.
      expect(
        await cash.ledgerNet(to: t0.add(const Duration(seconds: 30))),
        1000 - 400 + 900,
      );
    });

    test('void reversal self-cancels a sale receipt in the window', () async {
      await seedUser('u1', 'Owner');
      await cash.bookCashTransaction(direction: 'in', type: 'sale', amount: 5000, saleId: 's1', createdBy: 'u1');
      await cash.bookCashTransaction(direction: 'out', type: 'refund', amount: 5000, saleId: 's1', createdBy: 'u1');

      expect(await cash.getDrawerBalance(), 0);
    });
  });
}

/// Seeds a cash row directly (tests may write rows; production code must use
/// CashService). Used to place rows at explicit timestamps for window tests.
Future<void> _insertCash(
  AppDatabase db, {
  required String refNo,
  required String direction,
  required String type,
  required int amount,
  required DateTime createdAt,
  String? saleId,
}) async {
  await db.into(db.cashTransaction).insert(CashTransactionCompanion.insert(
        id: _newId(),
        refNo: refNo,
        direction: direction,
        type: type,
        amount: amount,
        saleId: Value(saleId),
        createdAt: Value(createdAt),
        createdBy: 'u1',
      ));
}

String _newId() => 'seed-${DateTime.now().microsecondsSinceEpoch}';
