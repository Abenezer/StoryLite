import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';

import 'package:storylite/core/database/database.dart';
import 'package:storylite/features/inventory/application/stock_period.dart';

void main() {
  late AppDatabase db;
  late StockPeriodResolver resolver;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    resolver = StockPeriodResolver(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('today starts at local midnight and is open-ended', () async {
    final period = await resolver.resolve(StockPeriodOption.today);
    final now = DateTime.now();
    expect(period.from, DateTime(now.year, now.month, now.day));
    expect(period.to, isNull);
    expect(period.noCountYet, isFalse);
  });

  test('this week starts on Monday', () async {
    final period = await resolver.resolve(StockPeriodOption.thisWeek);
    expect(period.from!.weekday, DateTime.monday);
    expect(period.to, isNull);
  });

  test('this month starts on the 1st', () async {
    final period = await resolver.resolve(StockPeriodOption.thisMonth);
    final now = DateTime.now();
    expect(period.from, DateTime(now.year, now.month, 1));
    expect(period.to, isNull);
  });

  test('custom builds an inclusive whole-day window', () async {
    final period = await resolver.resolve(
      StockPeriodOption.custom,
      customFrom: DateTime(2026, 1, 10, 15, 30),
      customTo: DateTime(2026, 1, 12, 8, 15),
    );
    expect(period.from, DateTime(2026, 1, 10));
    expect(period.to, DateTime(2026, 1, 12, 23, 59, 59, 999));
  });

  test('since last count anchors on the last applied count', () async {
    final applied = DateTime(2026, 2, 1, 10, 30);
    await db.into(db.stockCount).insert(StockCountCompanion.insert(
          id: 'c1',
          refNo: 'STC-1-1',
          countedBy: 'u1',
          appliedAt: Value(applied),
        ));
    await db.into(db.stockCount).insert(StockCountCompanion.insert(
          id: 'c2',
          refNo: 'STC-1-2',
          countedBy: 'u1',
          appliedAt: Value(applied.add(const Duration(days: 5))),
        ));

    final period = await resolver.resolve(StockPeriodOption.sinceLastCount);

    expect(period.from, applied.add(const Duration(days: 5)));
    expect(period.to, isNull);
    expect(period.noCountYet, isFalse);
  });

  test('since last count ignores drafts and falls back to all-time',
      () async {
    await db.into(db.stockCount).insert(StockCountCompanion.insert(
          id: 'c1',
          refNo: 'STC-1-1',
          countedBy: 'u1',
        ));

    final period = await resolver.resolve(StockPeriodOption.sinceLastCount);

    expect(period.from, isNull);
    expect(period.to, isNull);
    expect(period.noCountYet, isTrue);
  });
}
