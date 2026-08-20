import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';

import 'package:storylite/core/database/database.dart';
import 'package:storylite/core/services/outbox_service.dart';
import 'package:storylite/features/inventory/application/stock_service.dart';

import 'test_helpers.dart';

void main() {
  late AppDatabase db;
  late StockService stockService;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    stockService = StockService(db, OutboxService(db));
    await db.into(db.item).insert(ItemCompanion.insert(
          id: 'p1',
          name: 'Sugar',
          unitId: 'u1',
          costPrice: 4000,
          sellingPrice: 6000,
        ));
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> seedMovement({
    required double quantityChange,
    required String type,
    required DateTime createdAt,
  }) async {
    await db.into(db.stockMovement).insert(StockMovementCompanion.insert(
          id: seedUuid.v7(),
          itemId: 'p1',
          quantityChange: quantityChange,
          type: type,
          referenceType: 'sale',
          referenceId: 'ref',
          createdAt: Value(createdAt),
        ));
  }

  test('nets sale voids against sales and sums receiving and adjustments',
      () async {
    await seedMovement(
        quantityChange: -10, type: 'sale', createdAt: DateTime(2026, 1, 5));
    await seedMovement(
        quantityChange: 4, type: 'sale_void', createdAt: DateTime(2026, 1, 6));
    await seedMovement(
        quantityChange: 30, type: 'receiving', createdAt: DateTime(2026, 1, 3));
    await seedMovement(
        quantityChange: -2, type: 'adjustment', createdAt: DateTime(2026, 1, 4));

    final figures = await stockService.getMovementFigures(
      from: DateTime(2026, 1, 1),
      to: DateTime(2026, 1, 31, 23, 59, 59, 999),
    );

    final f = figures['p1']!;
    expect(f.sold, 6); // 10 sold, 4 voided → net 6 out
    expect(f.received, 30);
    expect(f.adjusted, -2);
  });

  test('a sale void inside the window with its sale outside nets negative',
      () async {
    await seedMovement(
        quantityChange: -10, type: 'sale', createdAt: DateTime(2025, 12, 1));
    await seedMovement(
        quantityChange: 10, type: 'sale_void', createdAt: DateTime(2026, 1, 5));

    final figures = await stockService.getMovementFigures(
      from: DateTime(2026, 1, 1),
      to: null,
    );

    expect(figures['p1']!.sold, -10);
  });

  test('null bounds mean all time; to bound cuts the window', () async {
    await seedMovement(
        quantityChange: -5, type: 'sale', createdAt: DateTime(2026, 1, 5));
    await seedMovement(
        quantityChange: -5, type: 'sale', createdAt: DateTime(2026, 2, 1));

    final allTime = await stockService.getMovementFigures();
    expect(allTime['p1']!.sold, 10);

    final januaryOnly = await stockService.getMovementFigures(
      from: DateTime(2026, 1, 1),
      to: DateTime(2026, 1, 31, 23, 59, 59, 999),
    );
    expect(januaryOnly['p1']!.sold, 5);
  });

  test('unknown movement types are ignored', () async {
    await seedMovement(
        quantityChange: 99, type: 'something_else', createdAt: DateTime(2026, 1, 5));

    final figures = await stockService.getMovementFigures();
    expect(figures, isEmpty);
  });

  test('items with no movements are absent from the map', () async {
    final figures = await stockService.getMovementFigures();
    expect(figures, isEmpty);
  });
}
