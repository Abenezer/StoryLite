import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';

import 'package:storylite/core/database/database.dart';
import 'package:storylite/features/items/application/csv_import_parser.dart';
import 'package:storylite/features/items/application/csv_import_service.dart';
import 'package:storylite/features/items/application/item_service.dart';

const _header =
    'Name,Category,Unit,Description,Cost Price (ETB),Selling Price (ETB),'
    'Low Stock Threshold,Track Expiry (yes/no),Initial Stock Quantity,'
    'Allow Price Override';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  group('CsvImportParser', () {
    test('parses a template file into items with prices in minor units', () {
      const csv = '$_header\n'
          'Coca Cola,Beverages,Can,Fizzy,25.50,30.00,10,yes,12,yes\n'
          'Sugar,,kg,,100,120,,no,,\n';

      final result = const CsvImportParser().parse(csv);

      expect(result.errors, isEmpty);
      expect(result.items, hasLength(2));

      final cola = result.items[0];
      expect(cola.rowNumber, 2);
      expect(cola.name, 'Coca Cola');
      expect(cola.category, 'Beverages');
      expect(cola.unit, 'Can');
      expect(cola.description, 'Fizzy');
      expect(cola.costPrice, 2550);
      expect(cola.sellingPrice, 3000);
      expect(cola.lowStockThreshold, 10);
      expect(cola.trackExpiry, isTrue);
      expect(cola.initialStock, 12);
      expect(cola.allowPriceOverride, isTrue);

      final sugar = result.items[1];
      expect(sugar.category, isNull);
      expect(sugar.description, isNull);
      expect(sugar.lowStockThreshold, isNull);
      expect(sugar.costPrice, 10000);
      expect(sugar.sellingPrice, 12000);
      expect(sugar.trackExpiry, isFalse);
      expect(sugar.initialStock, 0);
      expect(sugar.allowPriceOverride, isFalse);
    });

    test('blank name/unit and bad money produce row-numbered errors', () {
      const csv = '$_header\n'
          ',Beverages,Can,,25,30,,no,,\n'
          'Bread,,,Sliced,25,30,,no,,\n'
          'Biscuit,Snacks,Pack,,not-a-number,30,,no,,\n'
          'Juice,Beverages,Bottle,,15,20,,no,-5,\n';

      final result = const CsvImportParser().parse(csv);

      expect(result.items, isEmpty);
      expect(result.errors, hasLength(4));
      expect(result.errors[0].rowNumber, 2);
      expect(result.errors[0].reason, contains('Name is required'));
      expect(result.errors[1].rowNumber, 3);
      expect(result.errors[1].reason, contains('Unit is required'));
      expect(result.errors[2].rowNumber, 4);
      expect(result.errors[2].reason,
          contains('Cost Price (ETB) must be a number'));
      expect(result.errors[3].rowNumber, 5);
      expect(result.errors[3].reason,
          contains('Initial Stock Quantity must be a number'));
    });

    test('rejects a foreign header with one file-level error', () {
      const csv = 'Product,Price\n'
          'A,1\n';

      final result = const CsvImportParser().parse(csv);

      expect(result.items, isEmpty);
      expect(result.errors, hasLength(1));
      expect(result.errors.single.rowNumber, 1);
      expect(result.errors.single.reason, contains('Header row not recognized'));
    });

    test('skips fully blank lines', () {
      const csv = '$_header\n'
          '\n'
          'Bread,,kg,,25,30,,no,,\n'
          '\n';

      final result = const CsvImportParser().parse(csv);

      expect(result.errors, isEmpty);
      expect(result.items, hasLength(1));
      expect(result.items.single.name, 'Bread');
    });
  });

  group('CsvImportService', () {
    test('buildPlan classifies create vs update by normalized name', () async {
      final itemService = ItemService(db);
      final unit = await itemService.createUnit(
        name: 'kg',
        symbol: 'kg',
        allowsDecimals: true,
        createdBy: 'op1',
      );
      await itemService.createItem(
        name: 'Coca Cola',
        unitId: unit.id,
        costPrice: 2550,
        sellingPrice: 3000,
        createdBy: 'op1',
      );

      final csv = '$_header\n'
          'CocaCola,,kg,,25,30,,no,,\n'
          'Sugar,,kg,,100,120,,no,,\n';
      final parsed = const CsvImportParser().parse(csv);
      final plan = await CsvImportService(db).buildPlan(parsed.items);

      expect(plan, hasLength(2));
      expect(plan[0].action, CsvImportAction.update);
      expect(plan[1].action, CsvImportAction.create);
    });

    test('commit creates items and auto-creates missing category and unit',
        () async {
      final itemService = ItemService(db);
      final kg = await itemService.createUnit(
        name: 'kg',
        symbol: 'kg',
        allowsDecimals: true,
        createdBy: 'op1',
      );

      final csv = '$_header\n'
          'Sugar,,kg,,100,120,,no,,\n'
          'Coca Cola,Beverages,Can,,25.50,30.00,,yes,,\n';
      final parsed = const CsvImportParser().parse(csv);
      final plan = await CsvImportService(db).buildPlan(parsed.items);

      final before = (await (db.select(db.outboxEvent)).get()).length;
      final summary =
          await CsvImportService(db).commit(plan, createdBy: 'op1');

      expect(summary.created, 2);
      expect(summary.updated, 0);

      final items = await (db.select(db.item)).get();
      expect(items, hasLength(2));

      final sugar = items.singleWhere((i) => i.name == 'Sugar');
      expect(sugar.unitId, kg.id);
      expect(sugar.costPrice, 10000);
      expect(sugar.sellingPrice, 12000);

      final cola = items.singleWhere((i) => i.name == 'Coca Cola');
      final categories = await (db.select(db.itemCategory)).get();
      expect(categories, hasLength(1));
      expect(categories.single.name, 'Beverages');
      expect(cola.categoryId, categories.single.id);

      final units = await (db.select(db.unit)).get();
      expect(units.map((u) => u.name), containsAll(['kg', 'Can']));

      // One outbox event per created item, plus one for the auto-created
      // category and unit.
      final events = await (db.select(db.outboxEvent)).get();
      final added = events.skip(before);
      expect(added.where((e) => e.eventType == 'item_created'), hasLength(2));
      expect(added.where((e) => e.eventType == 'category_created'),
          hasLength(1));
      expect(added.where((e) => e.eventType == 'unit_created'), hasLength(1));
    });

    test('commit books initial stock on a new item', () async {
      final csv = '$_header\n'
          'Flour,,kg,,100,120,,no,10,\n';
      final parsed = const CsvImportParser().parse(csv);
      final plan = await CsvImportService(db).buildPlan(parsed.items);
      final summary =
          await CsvImportService(db).commit(plan, createdBy: 'op1');

      expect(summary.created, 1);

      final items = await (db.select(db.item)).get();
      final item = items.single;

      final onHand = await ItemService(db).getItemsWithStock();
      expect(onHand.single.quantityOnHand, 10);
      expect(onHand.single.item.id, item.id);

      final adjustments = await (db.select(db.stockAdjustment)).get();
      expect(adjustments.single.reason, 'Initial stock');
    });

    test('commit updates an existing item by normalized name and books '
        'imported initial stock as an adjustment', () async {
      final itemService = ItemService(db);
      final unit = await itemService.createUnit(
        name: 'kg',
        symbol: 'kg',
        allowsDecimals: true,
        createdBy: 'op1',
      );
      await itemService.createItem(
        name: 'Sugar',
        unitId: unit.id,
        costPrice: 10000,
        sellingPrice: 12000,
        createdBy: 'op1',
      );

      final csv = '$_header\n'
          'Sugar,,kg,,110,130,,no,5,\n';
      final parsed = const CsvImportParser().parse(csv);
      final plan = await CsvImportService(db).buildPlan(parsed.items);
      final summary =
          await CsvImportService(db).commit(plan, createdBy: 'op1');

      expect(summary.created, 0);
      expect(summary.updated, 1);

      final items = await (db.select(db.item)).get();
      expect(items, hasLength(1));
      expect(items.single.costPrice, 11000);
      expect(items.single.sellingPrice, 13000);

      final onHand = await ItemService(db).getItemsWithStock();
      expect(onHand.single.quantityOnHand, 5);

      final events = await (db.select(db.outboxEvent)).get();
      expect(events.where((e) => e.eventType == 'item_updated'), hasLength(1));
    });

    test('no partial commit on a failing row', () async {
      final itemService = ItemService(db);
      final unit = await itemService.createUnit(
        name: 'kg',
        symbol: 'kg',
        allowsDecimals: true,
        createdBy: 'op1',
      );
      await itemService.createItem(
        name: 'Sugar',
        unitId: unit.id,
        costPrice: 10000,
        sellingPrice: 12000,
        createdBy: 'op1',
      );
      final eventsBefore = (await (db.select(db.outboxEvent)).get()).length;

      final csv = '$_header\n'
          'Sugar,,kg,,110,130,,no,,\n'
          'Boom item,,kg,,1,2,,no,,\n';
      final parsed = const CsvImportParser().parse(csv);
      final plan = await CsvImportService(db).buildPlan(parsed.items);

      final service = CsvImportService(db, itemService: _BoomItemService(db));
      await expectLater(
        service.commit(plan, createdBy: 'op1'),
        throwsA(isA<Exception>()),
      );

      // Nothing was committed: the existing item is unchanged and no new item
      // or outbox event appeared.
      final items = await (db.select(db.item)).get();
      expect(items, hasLength(1));
      expect(items.single.costPrice, 10000);
      expect(items.single.sellingPrice, 12000);

      final events = await (db.select(db.outboxEvent)).get();
      expect(events, hasLength(eventsBefore));

      final onHand = await ItemService(db).getItemsWithStock();
      expect(onHand.single.quantityOnHand, 0);
    });
  });
}

/// ItemService that fails on demand so the import's all-or-nothing transaction
/// can be exercised in a test.
class _BoomItemService extends ItemService {
  _BoomItemService(super.db);

  @override
  Future<ItemData> createItem({
    required String name,
    String? description,
    String? categoryId,
    required String unitId,
    required int costPrice,
    required int sellingPrice,
    bool allowPriceOverride = false,
    int? lowStockThreshold,
    bool hasExpiryDate = false,
    double initialStock = 0,
    required String createdBy,
  }) {
    if (name.contains('Boom')) {
      throw Exception('simulated mid-import failure');
    }
    return super.createItem(
      name: name,
      description: description,
      categoryId: categoryId,
      unitId: unitId,
      costPrice: costPrice,
      sellingPrice: sellingPrice,
      allowPriceOverride: allowPriceOverride,
      lowStockThreshold: lowStockThreshold,
      hasExpiryDate: hasExpiryDate,
      initialStock: initialStock,
      createdBy: createdBy,
    );
  }
}