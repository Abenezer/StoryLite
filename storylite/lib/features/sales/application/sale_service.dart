import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/database.dart';
import '../../../core/services/actor_resolver.dart';
import '../../../core/services/cash_service.dart';
import '../../../core/services/outbox_service.dart';
import '../../../core/services/stock_batch_service.dart';
import '../../../core/services/counterparty_service.dart';
import '../../../core/utils/ref_no.dart';

const _uuid = Uuid();

class SaleItemInput {
  final String itemId;
  final double quantity;
  final int? overrideUnitPrice;

  SaleItemInput({
    required this.itemId,
    required this.quantity,
    this.overrideUnitPrice,
  });
}

class CreateSaleResult {
  final SaleData sale;
  final List<SaleItemData> items;

  /// Distinct item names whose sold stock came (at least partly) from an
  /// already-expired batch. Surfaces the non-blocking expired-stock warning.
  final List<String> expiredItemNames;

  CreateSaleResult({
    required this.sale,
    required this.items,
    this.expiredItemNames = const [],
  });
}

class SaleService {
  final AppDatabase _db;
  final OutboxService _outboxService;
  final ActorResolver _actors;

  SaleService(this._db, this._outboxService) : _actors = ActorResolver(_db);

  Future<CreateSaleResult> createSale({
    required String createdBy,
    required List<SaleItemInput> items,
    String? customer,
    String paymentMethod = 'cash',
  }) async {
    if (paymentMethod != 'cash' && paymentMethod != 'credit') {
      throw ArgumentError.value(
        paymentMethod,
        'paymentMethod',
        'must be "cash" or "credit"',
      );
    }
    final saleId = _uuid.v7();
    CreateSaleResult? result;

    await _db.transaction(() async {
      final batchService = StockBatchService(_db);
      final cashService = CashService(_db);
      final deviceId = await _actors.deviceId();
      final refNo = await generateRefNo(_db, deviceId, 'sale');

      int totalAmount = 0;
      final saleItemCompanions = <SaleItemCompanion>[];
      final ledgerRows = <SaleItemBatchCompanion>[];
      final expiredItemNames = <String>{};

      for (final input in items) {
        final item = await (_db.select(
          _db.item,
        )..where((p) => p.id.equals(input.itemId))).getSingle();

        final unit = await (_db.select(
          _db.unit,
        )..where((u) => u.id.equals(item.unitId))).getSingle();

        final currentStock = await batchService.getQuantityOnHand(
          input.itemId,
        );
        if (currentStock < input.quantity) {
          throw Exception(
            'Insufficient stock for ${item.name}: have $currentStock ${unit.symbol}, need ${input.quantity} ${unit.symbol}',
          );
        }

        int unitPrice = input.overrideUnitPrice ?? item.sellingPrice;

        if (input.overrideUnitPrice != null && !item.allowPriceOverride) {
          unitPrice = item.sellingPrice;
        }

        final subtotal = (unitPrice * input.quantity).round();
        totalAmount += subtotal;

        final consumptions = await batchService.consumeBatches(
          itemId: input.itemId,
          quantity: input.quantity,
        );

        final cogs = consumptions.fold<int>(
          0,
          (sum, c) => sum + c.consumedCost,
        );
        if (consumptions.any((c) => c.expired)) {
          expiredItemNames.add(item.name);
        }

        final saleItemId = _uuid.v7();
        saleItemCompanions.add(
          SaleItemCompanion.insert(
            id: saleItemId,
            saleId: saleId,
            itemId: input.itemId,
            itemName: item.name,
            quantity: input.quantity,
            unitPrice: unitPrice,
            costPrice: item.costPrice,
            subtotal: subtotal,
            cogs: Value(cogs),
            unitId: unit.id,
            unitName: unit.name,
            unitSymbol: unit.symbol,
          ),
        );

        for (final consumption in consumptions) {
          ledgerRows.add(
            SaleItemBatchCompanion.insert(
              saleItemId: saleItemId,
              batchId: consumption.batchId,
              consumedQuantity: consumption.consumedQuantity,
              unitCost: consumption.unitCost,
              consumedCost: consumption.consumedCost,
            ),
          );
        }
      }

      String? customerId;
      if (customer != null && customer.trim().isNotEmpty) {
        customerId = (await CounterpartyService(
          _db,
        ).resolveOrCreateCustomer(customer, createdBy: createdBy)).id;
      }

      await _db
          .into(_db.sale)
          .insert(
            SaleCompanion.insert(
              id: saleId,
              refNo: refNo,
              createdBy: createdBy,
              totalAmount: totalAmount,
              customerId: Value(customerId),
              paymentMethod: Value(paymentMethod),
            ),
          );

      // A cash sale moves money now: book the (in, sale) receipt in the same
      // transaction. A credit sale moves no cash yet — no ledger row (ADR-0011).
      if (paymentMethod == 'cash') {
        await cashService.bookCashTransaction(
          direction: 'in',
          type: 'sale',
          amount: totalAmount,
          saleId: saleId,
          customerId: customerId,
          createdBy: createdBy,
        );
      }

      for (final item in saleItemCompanions) {
        await _db.into(_db.saleItem).insert(item);
      }

      for (final ledgerRow in ledgerRows) {
        await _db.into(_db.saleItemBatch).insert(ledgerRow);
      }

      for (final input in items) {
        await _db
            .into(_db.stockMovement)
            .insert(
              StockMovementCompanion.insert(
                id: _uuid.v7(),
                itemId: input.itemId,
                quantityChange: -input.quantity,
                type: 'sale',
                referenceType: 'sale',
                referenceId: saleId,
              ),
            );
      }

      await _db
          .into(_db.outboxEvent)
          .insert(
            _outboxService.createEvent(
              eventType: 'sale_created',
              aggregateType: 'sale',
              aggregateId: saleId,
              payload: {'refNo': refNo},
              actorId: createdBy,
              actorName: await _actors.actorName(createdBy),
              deviceId: deviceId,
              detail: {'totalAmount': totalAmount},
            ),
          );

      final sale = await ((_db.select(
        _db.sale,
      )..where((s) => s.id.equals(saleId)))).getSingle();
      final saleItems = await (_db.select(
        _db.saleItem,
      )..where((si) => si.saleId.equals(saleId))).get();

      result = CreateSaleResult(
        sale: sale,
        items: saleItems,
        expiredItemNames: expiredItemNames.toList(),
      );
    });

    return result!;
  }

  Future<void> voidSale(String saleId, {required String createdBy}) async {
    await _db.transaction(() async {
      final batchService = StockBatchService(_db);
      final cashService = CashService(_db);
      final deviceId = await _actors.deviceId();

      final sale = await (_db.select(
        _db.sale,
      )..where((s) => s.id.equals(saleId))).getSingle();

      if (sale.saleStatus == 'voided') {
        throw Exception('Sale is already voided');
      }

      await (_db.update(_db.sale)..where((s) => s.id.equals(saleId))).write(
        SaleCompanion(
          saleStatus: const Value('voided'),
          voidedAt: Value(DateTime.now()),
        ),
      );

      // A cash-sale void compensates the drawer with an (out, refund) reversal
      // in the same transaction; voiding a credit sale writes no cash row
      // because the credit sale never moved cash (ADR-0011).
      if (sale.paymentMethod == 'cash') {
        await cashService.bookCashTransaction(
          direction: 'out',
          type: 'refund',
          amount: sale.totalAmount,
          saleId: saleId,
          customerId: sale.customerId,
          createdBy: createdBy,
        );
      }

      final items = await (_db.select(
        _db.saleItem,
      )..where((si) => si.saleId.equals(saleId))).get();

      for (final item in items) {
        await _db
            .into(_db.stockMovement)
            .insert(
              StockMovementCompanion.insert(
                id: _uuid.v7(),
                itemId: item.itemId,
                quantityChange: item.quantity,
                type: 'sale_void',
                referenceType: 'sale',
                referenceId: saleId,
              ),
            );

        // Ledger rows are kept (append-only, ADR-0005) and drive the exact
        // per-batch restore.
        final ledger = await (_db.select(
          _db.saleItemBatch,
        )..where((sib) => sib.saleItemId.equals(item.id))).get();

        await batchService.restoreBatches(
          ledger
              .map(
                (l) => BatchRestore(
                  batchId: l.batchId,
                  quantity: l.consumedQuantity,
                ),
              )
              .toList(),
        );
      }

      await _db
          .into(_db.outboxEvent)
          .insert(
            _outboxService.createEvent(
              eventType: 'sale_voided',
              aggregateType: 'sale',
              aggregateId: saleId,
              payload: {'refNo': sale.refNo},
              actorId: createdBy,
              actorName: await _actors.actorName(createdBy),
              deviceId: deviceId,
              detail: {'totalAmount': sale.totalAmount},
            ),
          );
    });
  }

  Future<List<SaleData>> getSales() async {
    return (_db.select(_db.sale)..orderBy([
          (s) => OrderingTerm(expression: s.createdAt, mode: OrderingMode.desc),
        ]))
        .get();
  }

  Future<SaleData?> getSale(String id) async {
    return (_db.select(
      _db.sale,
    )..where((s) => s.id.equals(id))).getSingleOrNull();
  }

  Future<List<SaleItemData>> getSaleItems(String saleId) async {
    return (_db.select(
      _db.saleItem,
    )..where((si) => si.saleId.equals(saleId))).get();
  }

  /// Aggregated sold-item totals for non-voided sales within a date window,
  /// keyed by the sale's calendar day string (`yyyy-MM-dd`). Each day's list
  /// merges line items by item (summed quantity and revenue) across all active
  /// sales that day. Voided sales are excluded entirely.
  Future<Map<String, List<DayItemRow>>> getDailyItemTotals({
    required DateTime start,
    required DateTime endExclusive,
  }) async {
    final sales = await (_db.select(
      _db.sale,
    )..where((s) =>
        s.saleStatus.isNotValue('voided') &
        s.createdAt.isBiggerOrEqualValue(start) &
        s.createdAt.isSmallerThanValue(endExclusive))).get();

    if (sales.isEmpty) return {};

    final saleIds = sales.map((s) => s.id).toList();
    final items = await (_db.select(_db.saleItem)
      ..where((si) => si.saleId.isIn(saleIds))).get();

    final saleDateById = <String, DateTime>{
      for (final s in sales) s.id: s.createdAt,
    };

    // Merge by (day, itemId).
    final merged = <String, Map<String, DayItemRow>>{};
    for (final it in items) {
      final created = saleDateById[it.saleId];
      if (created == null) continue;
      final dayKey = '${created.year}-${created.month.toString().padLeft(2, '0')}-${created.day.toString().padLeft(2, '0')}';
      final dayMap = merged.putIfAbsent(dayKey, () => {});
      final existing = dayMap[it.itemId];
      if (existing == null) {
        dayMap[it.itemId] = DayItemRow(
          itemId: it.itemId,
          itemName: it.itemName,
          quantity: it.quantity,
          revenue: it.subtotal,
          unitSymbol: it.unitSymbol,
        );
      } else {
        dayMap[it.itemId] = DayItemRow(
          itemId: existing.itemId,
          itemName: existing.itemName,
          quantity: existing.quantity + it.quantity,
          revenue: existing.revenue + it.subtotal,
          unitSymbol: existing.unitSymbol,
        );
      }
    }

    return {
      for (final entry in merged.entries)
        entry.key: entry.value.values.toList()
          ..sort((a, b) => b.revenue.compareTo(a.revenue)),
    };
  }
}

/// A merged per-day sold-item total: one row per item, summed across a day's
/// non-voided sales. Revenue is the sum of line subtotals (Birr minor units).
class DayItemRow {
  final String itemId;
  final String itemName;
  final double quantity;
  final int revenue;
  final String unitSymbol;

  DayItemRow({
    required this.itemId,
    required this.itemName,
    required this.quantity,
    required this.revenue,
    required this.unitSymbol,
  });
}
