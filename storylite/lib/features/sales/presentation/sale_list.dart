import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:storylite/l10n/app_localizations.dart';
import '../../../app/route_observer.dart';
import '../../../core/database/database.dart';
import '../../../core/services/outbox_service.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/utils/money.dart';
import '../../../core/utils/qty_format.dart';
import '../application/sale_service.dart';

enum _SaleView { items, sales }

class SaleListScreen extends StatefulWidget {
  const SaleListScreen({super.key});

  @override
  State<SaleListScreen> createState() => _SaleListScreenState();
}

class _SaleListScreenState extends State<SaleListScreen> with RouteAware {
  static const int _initialDays = 7;
  static const int _olderDaysStep = 7;

  _SaleView _view = _SaleView.items;
  List<SaleData> _sales = [];
  Map<String, List<DayItemRow>> _dailyTotals = {};
  final _saleItems = <String, List<SaleItemData>>{};
  Set<String> _expandedDays = {};
  int _daysVisible = _initialDays;
  bool _showZeroSalesDays = true;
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
    _reload();
  }

  @override
  void initState() {
    super.initState();
    // The initial rolling week is expanded by default; older days land collapsed.
    _expandedDays = {for (final d in _windowDays()) _dayKey(d)};
    _reload();
  }

  static String _dayKey(DateTime dt) {
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
  }

  /// Calendar days of the visible window, newest first.
  List<DateTime> _windowDays() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return List.generate(_daysVisible, (i) => today.subtract(Duration(days: i)));
  }

  (DateTime, DateTime) _windowRange() {
    final days = _windowDays();
    final start = DateTime(days.last.year, days.last.month, days.last.day);
    final today = days.first;
    final endExclusive = DateTime(today.year, today.month, today.day)
        .add(const Duration(days: 1));
    return (start, endExclusive);
  }

  Future<void> _reload() async {
    final db = context.read<AppDatabase>();
    final saleService = SaleService(db, OutboxService(db));
    final sales = await saleService.getSales();
    final totals = await _loadTotals(saleService);
    if (mounted) {
      setState(() {
        _sales = sales;
        _dailyTotals = totals;
        _loading = false;
      });
    }
  }

  Future<Map<String, List<DayItemRow>>> _loadTotals(SaleService saleService) async {
    final (start, endExclusive) = _windowRange();
    return saleService.getDailyItemTotals(
      start: start,
      endExclusive: endExclusive,
    );
  }

  Future<void> _showOlderDays() async {
    setState(() => _daysVisible += _olderDaysStep);
    final db = context.read<AppDatabase>();
    final saleService = SaleService(db, OutboxService(db));
    final totals = await _loadTotals(saleService);
    if (mounted) setState(() => _dailyTotals = totals);
  }

  Future<void> _loadSaleItems(SaleData sale) async {
    if (_saleItems.containsKey(sale.id)) return;
    final db = context.read<AppDatabase>();
    final saleService = SaleService(db, OutboxService(db));
    final items = await saleService.getSaleItems(sale.id);
    if (mounted) setState(() => _saleItems[sale.id] = items);
  }

  void _toggleDay(String key) {
    setState(() {
      if (!_expandedDays.add(key)) _expandedDays.remove(key);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final Widget content;
    if (_loading) {
      content = const Center(child: CircularProgressIndicator());
    } else {
      content = Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: SegmentedButton<_SaleView>(
              segments: [
                ButtonSegment(
                  value: _SaleView.items,
                  icon: Icon(Icons.shopping_basket_outlined),
                  label: Text(l10n.items),
                ),
                ButtonSegment(
                  value: _SaleView.sales,
                  icon: Icon(Icons.receipt_long),
                  label: Text(l10n.sales),
                ),
              ],
              selected: {_view},
              onSelectionChanged: (sel) => setState(() => _view = sel.first),
              showSelectedIcon: false,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                FilterChip(
                  avatar: Icon(
                    _showZeroSalesDays ? Icons.visibility : Icons.visibility_off,
                    size: 18,
                  ),
                  label: Text(l10n.showZeroSalesDays),
                  selected: _showZeroSalesDays,
                  onSelected: (v) => setState(() => _showZeroSalesDays = v),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ),
          Expanded(
            child: _view == _SaleView.items ? _buildItemsList() : _buildSalesList(),
          ),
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
            label: Text(l10n.newSale),
          ),
        ),
      ],
    );
  }

  // ---- Items view: per-day aggregated items ----

  Widget _buildItemsList() {
    final days = _windowDays().where((day) {
      if (_showZeroSalesDays) return true;
      final rows = _dailyTotals[_dayKey(day)] ?? const <DayItemRow>[];
      return rows.isNotEmpty;
    }).toList();
    return ListView(
      padding: const EdgeInsets.only(bottom: 88),
      children: [
        for (final day in days) ...[
          _buildItemsDay(context, day),
          const Divider(height: 8),
        ],
        _buildShowOlder(context),
      ],
    );
  }

  Widget _buildItemsDay(BuildContext context, DateTime day) {
    final l10n = AppLocalizations.of(context);
    final key = _dayKey(day);
    final rows = _dailyTotals[key] ?? const <DayItemRow>[];
    final revenue = rows.fold<int>(0, (sum, r) => sum + r.revenue);
    final expanded = _expandedDays.contains(key);
    return _DayGroup(
      expanded: expanded,
      onToggle: () => _toggleDay(key),
      title: formatDayHeader(context, day),
      summary: l10n.itemsAndRevenue(rows.length, formatEtb(revenue)),
      children: rows.isEmpty
          ? [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Text(
                  l10n.noSales,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ),
            ]
          : [
              for (final row in rows) _buildItemRow(context, row),
            ],
    );
  }

  Widget _buildItemRow(BuildContext context, DayItemRow row) {
    return ListTile(
      dense: true,
      title: Text(row.itemName),
      trailing: Text(
        '${formatQty(row.quantity)} ${row.unitSymbol}  ·  ${formatEtb(row.revenue)}',
        style: Theme.of(context).textTheme.bodyMedium,
      ),
    );
  }

  // ---- Sales view: per-sale documents, each expandable to line items ----

  Widget _buildSalesList() {
    final days = _windowDays().where((day) {
      if (_showZeroSalesDays) return true;
      final key = _dayKey(day);
      return _sales.any((s) => _dayKey(s.createdAt) == key);
    }).toList();
    return ListView(
      padding: const EdgeInsets.only(bottom: 88),
      children: [
        for (final day in days) ...[
          _buildSalesDay(context, day),
          const Divider(height: 8),
        ],
        _buildShowOlder(context),
      ],
    );
  }

  Widget _buildSalesDay(BuildContext context, DateTime day) {
    final l10n = AppLocalizations.of(context);
    final key = _dayKey(day);
    final daySales = _sales
        .where((s) => _dayKey(s.createdAt) == key)
        .toList();
    final total = daySales.fold<int>(0, (sum, s) => sum + s.totalAmount);
    final expanded = _expandedDays.contains(key);

    return _DayGroup(
      expanded: expanded,
      onToggle: () => _toggleDay(key),
      title: formatDayHeader(context, day),
      summary: '${l10n.saleCount(daySales.length)} · ${formatEtb(total)}',
      children: daySales.isEmpty
          ? [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Text(
                  l10n.noSales,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ),
            ]
          : [for (final sale in daySales) _buildSaleRow(context, sale)],
    );
  }

  Widget _buildSaleRow(BuildContext context, SaleData sale) {
    final l10n = AppLocalizations.of(context);
    final isVoided = sale.saleStatus == 'voided';
    final time = formatTime(sale.createdAt);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final expanded = _saleItems.containsKey(sale.id);
    final items = _saleItems[sale.id];

    return Column(
      children: [
        ListTile(
          onTap: () => context.push('/sales/${sale.id}'),
          leading: CircleAvatar(
            backgroundColor: isVoided
                ? (isDark
                    ? Colors.red.shade900.withValues(alpha: 0.45)
                    : Colors.red.shade100)
                : (isDark
                    ? Colors.green.shade900.withValues(alpha: 0.45)
                    : Colors.green.shade100),
            child: Icon(
              isVoided ? Icons.cancel : Icons.receipt_long,
              color: isVoided
                  ? (isDark ? Colors.red.shade300 : Colors.red)
                  : (isDark ? Colors.green.shade300 : Colors.green),
            ),
          ),
          title: Row(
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
                  label: Text(l10n.voided, style: const TextStyle(fontSize: 10)),
                  backgroundColor: isDark ? Colors.red.shade200 : Colors.red.shade50,
                  labelStyle: TextStyle(
                    color: isDark ? Colors.red.shade900 : null,
                    fontSize: 10,
                  ),
                  padding: EdgeInsets.zero,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ],
            ],
          ),
          subtitle: Text(time),
          trailing: IconButton(
            tooltip: expanded ? l10n.hideItems : l10n.showItems,
            icon: Icon(expanded ? Icons.expand_less : Icons.expand_more),
            onPressed: () {
              if (expanded) {
                setState(() => _saleItems.remove(sale.id));
              } else {
                _loadSaleItems(sale);
              }
            },
          ),
        ),
        if (expanded && items != null && items.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, bottom: 8),
            child: Column(
              children: [
                for (final item in items)
                  ListTile(
                    dense: true,
                    contentPadding: const EdgeInsets.only(left: 72),
                    title: Text(item.itemName),
                    subtitle: Text(
                      '${formatQty(item.quantity)} ${item.unitSymbol} x '
                      '${formatEtb(item.unitPrice)} = ${formatEtb(item.subtotal)}',
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildShowOlder(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (start, _) = _windowRange();
    final hasOlder = _sales.any((s) => s.createdAt.isBefore(start));
    if (!hasOlder) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Center(
        child: TextButton.icon(
          onPressed: _showOlderDays,
          icon: const Icon(Icons.expand_more),
          label: Text(l10n.showOlderDays),
        ),
      ),
    );
  }
}

/// A day group header plus its (conditionally rendered) children.
/// Expansion state is owned by the parent for default-open control.
class _DayGroup extends StatelessWidget {
  final bool expanded;
  final VoidCallback onToggle;
  final String title;
  final String summary;
  final List<Widget> children;

  const _DayGroup({
    required this.expanded,
    required this.onToggle,
    required this.title,
    required this.summary,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: onToggle,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: Row(
              children: [
                Icon(
                  expanded ? Icons.expand_less : Icons.expand_more,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Text(
                  summary,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
        ),
        if (expanded) ...children,
      ],
    );
  }
}
