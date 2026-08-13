import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../app/route_observer.dart';
import '../../../core/database/database.dart';
import '../../../core/services/outbox_service.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/utils/money.dart';
import '../application/sale_service.dart';

class SaleListScreen extends StatefulWidget {
  const SaleListScreen({super.key});

  @override
  State<SaleListScreen> createState() => _SaleListScreenState();
}

class _SaleListScreenState extends State<SaleListScreen> with RouteAware {
  List<SaleData> _sales = [];
  bool _loading = true;
  RouteObserver<ModalRoute>? _routeObserver;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _routeObserver = routeObserver;
    _routeObserver?.subscribe(this, ModalRoute.of(context)!);
  }

  @override
  void dispose() {
    _routeObserver?.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPopNext() {
    _loadSales();
  }

  @override
  void initState() {
    super.initState();
    _loadSales();
  }

  Future<void> _loadSales() async {
    final db = context.read<AppDatabase>();
    final outboxService = OutboxService(db);
    final saleService = SaleService(db, outboxService);
    final sales = await saleService.getSales();
    if (mounted) setState(() { _sales = sales; _loading = false; });
  }

  static String _dayKey(DateTime dt) {
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
  }

  /// Sales grouped by their calendar day, newest day first.
  List<_DayGroup<SaleData>> _groupByDay() {
    final groups = <String, List<SaleData>>{};
    final order = <String>[];
    for (final sale in _sales) {
      final key = _dayKey(sale.createdAt);
      if (!groups.containsKey(key)) {
        groups[key] = [];
        order.add(key);
      }
      groups[key]!.add(sale);
    }
    // Sales are already ordered newest-first; preserve that order per day.
    return order
        .map((key) => _DayGroup(key, groups[key]!))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final Widget content;
    if (_loading) {
      content = const Center(child: CircularProgressIndicator());
    } else if (_sales.isEmpty) {
      content = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('No sales yet', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text('Create your first sale to get started',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    )),
          ],
        ),
      );
    } else {
      final groups = _groupByDay();

      content = ListView(
        children: [
          for (final group in groups) ...[
            _buildDayHeader(context, group),
            for (final sale in group.items) _buildSaleRow(context, sale),
            const Divider(height: 8),
          ],
        ],
      );
    }

    return Stack(
      children: [
        content,
        Positioned(
          right: 16,
          bottom: 16,
          child: FloatingActionButton.extended(
            heroTag: 'new-sale-fab',
            onPressed: () => context.push('/sales/new'),
            icon: const Icon(Icons.add),
            label: const Text('New Sale'),
          ),
        ),
      ],
    );
  }

  Widget _buildDayHeader(BuildContext context, _DayGroup<SaleData> group) {
    final total = group.items.fold<int>(0, (sum, s) => sum + s.totalAmount);
    final date = group.items.first.createdAt;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Row(
        children: [
          Expanded(child: Text(formatDayHeader(context, date), style: const TextStyle(fontWeight: FontWeight.bold))),
          Text(
            '${group.items.length} sale${group.items.length == 1 ? '' : 's'}  ·  ${formatEtb(total)}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildSaleRow(BuildContext context, SaleData sale) {
    final isVoided = sale.saleStatus == 'voided';
    final time = formatTime(sale.createdAt);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: isVoided
            ? (isDark ? Colors.red.shade900.withValues(alpha: 0.45) : Colors.red.shade100)
            : (isDark ? Colors.green.shade900.withValues(alpha: 0.45) : Colors.green.shade100),
        child: Icon(
          isVoided ? Icons.cancel : Icons.receipt_long,
          color: isVoided
              ? (isDark ? Colors.red.shade300 : Colors.red)
              : (isDark ? Colors.green.shade300 : Colors.green),
        ),
      ),      title: Row(
        children: [
          Text(
            formatEtb(sale.totalAmount),
            style: TextStyle(
              fontWeight: FontWeight.w600,
              decoration: isVoided ? TextDecoration.lineThrough : null,
            ),
          ),
          if (isVoided) ...[
            const SizedBox(width: 8),
            Chip(
              label: const Text('Voided', style: TextStyle(fontSize: 10)),
              backgroundColor: Theme.of(context).brightness == Brightness.dark
                  ? Colors.red.shade200
                  : Colors.red.shade50,
              labelStyle: TextStyle(
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.red.shade900
                    : null,
                fontSize: 10,
              ),
              padding: EdgeInsets.zero,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ],
        ],
      ),
      subtitle: Text(time),
      onTap: () => context.push('/sales/${sale.id}'),
    );
  }
}

/// A group of items sharing the same calendar day.
class _DayGroup<T> {
  final String key;
  final List<T> items;

  _DayGroup(this.key, this.items);
}
