import '../../../core/database/database.dart';
import '../../../core/utils/money.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/outbox_service.dart';
import '../../inventory/application/stock_service.dart';
import '../../products/application/product_service.dart';
import '../../receiving/application/receiving_service.dart';
import '../../sales/application/sale_service.dart';
import 'dashboard_period.dart';

/// A unit-aware quantity aggregate (e.g. `20 pcs`, `10 kg`, `7 L`).
///
/// Quantities are never summed across different units — only quantities sharing
/// a symbol are aggregated.
class UnitQuantity {
  final String unitSymbol;
  final double quantity;

  const UnitQuantity({required this.unitSymbol, required this.quantity});

  String get display {
    final qty = _formatQty(quantity);
    return '$qty $unitSymbol';
  }
}

String _formatQty(double q) {
  if (q % 1 == 0) return q.toStringAsFixed(0);
  return q.toString();
}

/// A single chronological activity entry shown on the dashboard.
class RecentActivityItem {
  final DateTime timestamp;
  final String type; // sale | receiving | adjustment
  final String title;
  final String subtitle;
  final String? id;

  const RecentActivityItem({
    required this.timestamp,
    required this.type,
    required this.title,
    required this.subtitle,
    this.id,
  });
}

/// Unit-aware quantity summary, grouped by unit symbol.
class UnitQuantities {
  final List<UnitQuantity> quantities;

  const UnitQuantities(this.quantities);

  bool get isEmpty => quantities.isEmpty;

  String get compact => quantities.map((q) => q.display).join(' · ');
}

/// The aggregate activity summary for a selected date range.
class StoreActivitySummary {
  final DateRange range;

  // Sales
  final int saleCount;
  final int revenue;
  final int cogs;
  final UnitQuantities quantitySold;

  // Receiving
  final int receivingCount;
  final int receivedValue;
  final UnitQuantities quantityReceived;

  // Adjustments
  final int adjustmentCount;

  // Chronological activity (within the range)
  final List<RecentActivityItem> recentActivity;

  const StoreActivitySummary({
    required this.range,
    required this.saleCount,
    required this.revenue,
    required this.cogs,
    required this.quantitySold,
    required this.receivingCount,
    required this.receivedValue,
    required this.quantityReceived,
    required this.adjustmentCount,
    required this.recentActivity,
  });

  int get profit => revenue - cogs;
}

/// Computes the dashboard activity summary from persisted business
/// transactions (sales, receiving, stock adjustments).
///
/// This is strictly date-range based and contains no "today" logic. The outbox
/// is intentionally NOT used as a reporting source.
class ActivitySummaryService {
  final ProductService _productService;
  final SaleService _saleService;
  final ReceivingService _receivingService;
  final StockService _stockService;

  ActivitySummaryService(AppDatabase db)
      : _productService = ProductService(db),
        _saleService = SaleService(
          db,
          OutboxService(db),
          ProductService(db),
          AuthService(db),
        ),
        _receivingService = ReceivingService(
          db,
          OutboxService(db),
          ProductService(db),
          AuthService(db),
        ),
        _stockService = StockService(
          db,
          OutboxService(db),
          AuthService(db),
        );

  Future<StoreActivitySummary> getSummary({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final activeSales = (await _saleService.getSales())
        .where((s) => s.saleStatus == 'active')
        .where((s) => _inRange(s.createdAt, startDate, endDate))
        .toList();

    final receivings = (await _receivingService.getReceivings())
        .where((r) => _inRange(r.createdAt, startDate, endDate))
        .toList();

    final adjustments = (await _stockService.getAdjustments())
        .where((a) => _inRange(a.createdAt, startDate, endDate))
        .toList();

    int revenue = 0;
    int cogs = 0;
    final soldBySymbol = <String, double>{};
    for (final sale in activeSales) {
      revenue += sale.totalAmount;
      final items = await _saleService.getSaleItems(sale.id);
      for (final item in items) {
        soldBySymbol[item.unitSymbol] = (soldBySymbol[item.unitSymbol] ?? 0) + item.quantity;
        cogs += item.cogs;
      }
    }

    // Receiving value and quantity, unit-aware.
    int receivedValue = 0;
    final receivedBySymbol = <String, double>{};
    for (final r in receivings) {
      final items = await _receivingService.getReceivingItems(r.id);
      for (final item in items) {
        receivedValue += (item.costPrice * item.quantity).round();
        receivedBySymbol[item.unitSymbol] = (receivedBySymbol[item.unitSymbol] ?? 0) + item.quantity;
      }
    }

    final recentActivity = await _buildRecentActivity(
      sales: activeSales,
      receivings: receivings,
      adjustments: adjustments,
    );

    return StoreActivitySummary(
      range: DateRange(startDate: startDate, endDate: endDate),
      saleCount: activeSales.length,
      revenue: revenue,
      cogs: cogs,
      quantitySold: _toUnitQuantities(soldBySymbol),
      receivingCount: receivings.length,
      receivedValue: receivedValue,
      quantityReceived: _toUnitQuantities(receivedBySymbol),
      adjustmentCount: adjustments.length,
      recentActivity: recentActivity,
    );
  }

  Future<List<RecentActivityItem>> _buildRecentActivity({
    required List<SaleData> sales,
    required List<ReceivingData> receivings,
    required List<StockAdjustmentData> adjustments,
  }) async {
    final items = <RecentActivityItem>[];

    for (final sale in sales) {
      final saleItems = await _saleService.getSaleItems(sale.id);
      final detail = saleItems
          .take(3)
          .map((si) => '${si.productName} — ${_formatQty(si.quantity)} ${si.unitSymbol}')
          .join(', ');
      items.add(RecentActivityItem(
        timestamp: sale.createdAt,
        type: 'sale',
        title: 'Sale · ${formatEtb(sale.totalAmount)}',
        subtitle: detail.isEmpty ? sale.refNo : detail,
        id: sale.id,
      ));
    }

    for (final r in receivings) {
      final rItems = await _receivingService.getReceivingItems(r.id);
      final totalCost = rItems.fold<int>(0, (sum, ri) => sum + (ri.costPrice * ri.quantity).round());
      final detail = rItems
          .take(3)
          .map((ri) => '${ri.productName} — ${_formatQty(ri.quantity)} ${ri.unitSymbol}')
          .join(', ');
      items.add(RecentActivityItem(
        timestamp: r.createdAt,
        type: 'receiving',
        title: 'Received · ${formatEtb(totalCost)}',
        subtitle: detail.isEmpty ? r.refNo : detail,
        id: r.id,
      ));
    }

    for (final a in adjustments) {
      final product = await _productService.getProduct(a.productId);
      items.add(RecentActivityItem(
        timestamp: a.createdAt,
        type: 'adjustment',
        title: 'Adjustment',
        subtitle: a.reason.isEmpty ? (product?.name ?? 'Product') : a.reason,
      ));
    }

    items.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return items;
  }

  UnitQuantities _toUnitQuantities(Map<String, double> bySymbol) {
    final list = bySymbol.entries
        .map((e) => UnitQuantity(unitSymbol: e.key, quantity: e.value))
        .toList();
    list.sort((a, b) => a.unitSymbol.compareTo(b.unitSymbol));
    return UnitQuantities(list);
  }

  bool _inRange(DateTime dt, DateTime start, DateTime end) {
    return !dt.isBefore(start) && !dt.isAfter(end);
  }
}
