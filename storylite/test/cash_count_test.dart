import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';

import 'package:storylite/core/database/database.dart';
import 'package:storylite/core/services/cash_count_service.dart';

void main() {
  late AppDatabase db;
  late CashCountService counts;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    counts = CashCountService(db);
    await db.into(db.settings).insert(SettingsCompanion.insert(
      key: 'deviceId',
      value: '1',
    ));
    await db.into(db.user).insert(UserCompanion.insert(
      id: 'u1',
      name: 'Owner',
      pinHash: 'x',
      salt: 'y',
      role: 'owner',
    ));
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> insertCash(
    String refNo,
    String direction,
    String type,
    int amount,
    DateTime at, {
    String? saleId,
  }) async {
    await db.into(db.cashTransaction).insert(CashTransactionCompanion.insert(
      id: _newId(),
      refNo: refNo,
      direction: direction,
      type: type,
      amount: amount,
      saleId: Value(saleId),
      createdAt: Value(at),
      createdBy: 'u1',
    ));
  }

  test('first count sums the whole ledger up to the count date', () async {
    final t0 = DateTime(2026, 1, 1, 9, 0, 0);
    await insertCash('CASH-1-1', 'in', 'sale', 5000, t0);
    await insertCash('CASH-1-2', 'out', 'expense', 1000,
        t0.add(const Duration(hours: 1)));
    await insertCash('CASH-1-3', 'in', 'owner_deposit', 2000,
        t0.add(const Duration(hours: 2)));

    final count = await counts.createCashCount(
      actualCash: 6000,
      countedBy: 'u1',
      countDate: t0.add(const Duration(hours: 3)),
    );

    expect(count.expectedCash, 5000 - 1000 + 2000);
    expect(count.actualCash, 6000);
    expect(count.difference, 0);
    expect(count.refNo, 'COUNT-1-1');
  });

  test('second count bounds the window [previous count → this count)',
      () async {
    final t0 = DateTime(2026, 1, 1, 9, 0, 0);
    await insertCash('CASH-1-1', 'in', 'sale', 1000, t0);
    await counts.createCashCount(
      actualCash: 1000,
      countedBy: 'u1',
      countDate: t0.add(const Duration(hours: 1)),
    );
    await insertCash('CASH-1-2', 'out', 'expense', 400,
        t0.add(const Duration(hours: 2)));
    await insertCash('CASH-1-3', 'in', 'owner_deposit', 900,
        t0.add(const Duration(hours: 3)));

    final second = await counts.createCashCount(
      actualCash: 500,
      countedBy: 'u1',
      countDate: t0.add(const Duration(hours: 4)),
    );

    // Only the movements after the first count count toward the second.
    expect(second.expectedCash, -400 + 900);
    expect(second.actualCash, 500);
    expect(second.difference, 500 - 500);
    expect(second.refNo, 'COUNT-1-2');
  });

  test('void reversals self-cancel inside a count window', () async {
    final t0 = DateTime(2026, 1, 1, 9, 0, 0);
    await insertCash('CASH-1-1', 'in', 'sale', 5000, t0, saleId: 's1');
    await insertCash('CASH-1-2', 'out', 'refund', 5000, t0.add(const Duration(minutes: 5)), saleId: 's1');

    final count = await counts.createCashCount(
      actualCash: 0,
      countedBy: 'u1',
      countDate: t0.add(const Duration(hours: 1)),
    );

    expect(count.expectedCash, 0);
    expect(count.difference, 0);
  });

  test('a count is an immutable snapshot and never writes a cash row',
      () async {
    final t0 = DateTime(2026, 1, 1, 9, 0, 0);
    await insertCash('CASH-1-1', 'in', 'sale', 5000, t0);

    await counts.createCashCount(
      actualCash: 4800,
      countedBy: 'u1',
      countDate: t0.add(const Duration(hours: 1)),
      note: 'end of day',
    );

    final stored = await (db.select(db.cashCount)).getSingle();
    expect(stored.expectedCash, 5000);
    expect(stored.actualCash, 4800);
    expect(stored.difference, -200);
    expect(stored.note, 'end of day');
    expect(stored.countedBy, 'u1');

    // No ledger row was fabricated by the count.
    expect(await (db.select(db.cashTransaction)).get(), hasLength(1));
  });

  test('writes a cash_count_created outbox event in-transaction', () async {
    await counts.createCashCount(actualCash: 0, countedBy: 'u1');

    final events = await (db.select(db.outboxEvent)).get();
    expect(events, hasLength(1));
    expect(events.single.eventType, 'cash_count_created');
    expect(events.single.aggregateType, 'cash_count');
    expect(events.single.payload, contains('COUNT-1-1'));
  });

  test('getCounts lists newest first and getLastCount returns the latest',
      () async {
    final t0 = DateTime(2026, 1, 1, 9, 0, 0);
    await counts.createCashCount(
        actualCash: 100, countedBy: 'u1', countDate: t0);
    await counts.createCashCount(
        actualCash: 200,
        countedBy: 'u1',
        countDate: t0.add(const Duration(hours: 1)));

    final list = await counts.getCounts();
    expect(list, hasLength(2));
    expect(list.first.actualCash, 200);

    final last = await counts.getLastCount();
    expect(last!.actualCash, 200);
  });
}

String _newId() => 'seed-${DateTime.now().microsecondsSinceEpoch}';
