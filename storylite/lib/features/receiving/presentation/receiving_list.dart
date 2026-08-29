import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../app/route_observer.dart';
import '../../../core/database/database.dart';
import '../../../core/services/outbox_service.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/utils/money.dart';
import '../../../core/utils/qty_format.dart';
import '../../../l10n/app_localizations.dart';
import '../../items/application/item_service.dart';
import '../application/receiving_service.dart';

enum _ReceivingView { items, receivings }

class ReceivingListScreen extends StatefulWidget {
  const ReceivingListScreen({super.key});

  @override
  State<ReceivingListScreen> createState() => _ReceivingListScreenState();
}

class _ReceivingListScreenState extends State<ReceivingListScreen>
    with RouteAware {
  static const int _initialDays = 7;
  static const int _olderDaysStep = 7;

  _ReceivingView _view = _ReceivingView.items;
  List<ReceivingData> _receivings = [];
  Map<String, List<ReceivingDayItem>> _dailyTotals = {};
  Map<String, List<ReceivingItemData>> _windowItems = {};
  Set<String> _expandedDays = {};
  final _collapsedReceivingIds = <String>{};
  int _daysVisible = _initialDays;
  bool _showZeroReceivingsDays = true;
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

  DateTime _attributedDate(ReceivingData r) => r.receivingDate ?? r.createdAt;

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

  Iterable<ReceivingData> _receivingsInWindow() {
    final (start, endExclusive) = _windowRange();
    return _receivings.where((r) {
      final d = _attributedDate(r);
      final day = DateTime(d.year, d.month, d.day);
      return !day.isBefore(start) && day.isBefore(endExclusive);
    });
  }

  Future<void> _reload() async {
    final db = context.read<AppDatabase>();
    final receivingService =
        ReceivingService(db, OutboxService(db), ItemService(db));

    final receivings = await receivingService.getReceivings();
    final totals = await receivingService.getDailyReceivingItemTotals(
      start: _windowRange().$1,
      endExclusive: _windowRange().$2,
    );
    final ids = _receivingsInWindow().map((r) => r.id).toList();
    final windowItems = await receivingService.getReceivingItemsForIds(ids);

    if (mounted) {
      setState(() {
        _receivings = receivings;
        _dailyTotals = totals;
        _windowItems = windowItems;
        _loading = false;
      });
    }
  }

  Future<void> _showOlderDays() async {
    setState(() => _daysVisible += _olderDaysStep);
    final db = context.read<AppDatabase>();
    final receivingService =
        ReceivingService(db, OutboxService(db), ItemService(db));
    final totals = await receivingService.getDailyReceivingItemTotals(
      start: _windowRange().$1,
      endExclusive: _windowRange().$2,
    );
    final ids = _receivingsInWindow().map((r) => r.id).toList();
    final windowItems = await receivingService.getReceivingItemsForIds(ids);
    if (mounted) {
      setState(() {
        _dailyTotals = totals;
        _windowItems = windowItems;
      });
    }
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
    } else if (_receivings.isEmpty) {
      content = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.noReceivingsYet,
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(l10n.receivedItemsWillAppear,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    )),
          ],
        ),
      );
    } else {
      content = Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: SegmentedButton<_ReceivingView>(
              segments: [
                ButtonSegment(
                  value: _ReceivingView.items,
                  icon: const Icon(Icons.shopping_basket_outlined),
                  label: Text(l10n.items),
                ),
                ButtonSegment(
                  value: _ReceivingView.receivings,
                  icon: const Icon(Icons.inventory_2),
                  label: Text(l10n.receivings),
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
                    _showZeroReceivingsDays
                        ? Icons.visibility
                        : Icons.visibility_off,
                    size: 18,
                  ),
                  label: Text(l10n.showZeroReceivingDays),
                  selected: _showZeroReceivingsDays,
                  onSelected: (v) =>
                      setState(() => _showZeroReceivingsDays = v),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ),
          Expanded(
            child: _view == _ReceivingView.items
                ? _buildItemsList()
                : _buildReceivingsList(),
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
            heroTag: 'new-receiving-fab',
            onPressed: () => context.push('/receiving/new'),
            icon: const Icon(Icons.add),
            label: Text(l10n.newReceiving),
          ),
        ),
      ],
    );
  }

  // ---- Items view: per-day aggregated received items ----

  Widget _buildItemsList() {
    final days = _windowDays().where((day) {
      if (_showZeroReceivingsDays) return true;
      final rows = _dailyTotals[_dayKey(day)] ?? const <ReceivingDayItem>[];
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
    final key = _dayKey(day);
    final rows = _dailyTotals[key] ?? const <ReceivingDayItem>[];
    final value = rows.fold<int>(0, (sum, r) => sum + r.costValue);
    final expanded = _expandedDays.contains(key);
    return _DayGroup(
      expanded: expanded,
      onToggle: () => _toggleDay(key),
      title: formatDayHeader(context, day),
      summary: AppLocalizations.of(context)
          .itemsAndRevenue(rows.length, formatEtb(value)),
      children: rows.isEmpty
          ? [
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Text(
                  AppLocalizations.of(context).noReceiving,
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

  Widget _buildItemRow(BuildContext context, ReceivingDayItem row) {
    return ListTile(
      dense: true,
      title: Text(row.itemName),
      trailing: Text(
        '${formatQty(row.quantity)} ${row.unitSymbol}  ·  ${formatEtb(row.costValue)}',
        style: Theme.of(context).textTheme.bodyMedium,
      ),
    );
  }

  // ---- Receivings view: per-document list, each expandable to line items ----

  Widget _buildReceivingsList() {
    final days = _windowDays().where((day) {
      if (_showZeroReceivingsDays) return true;
      final key = _dayKey(day);
      return _receivings.any((r) => _dayKey(_attributedDate(r)) == key);
    }).toList();
    return ListView(
      padding: const EdgeInsets.only(bottom: 88),
      children: [
        for (final day in days) ...[
          _buildReceivingsDay(context, day),
          const Divider(height: 8),
        ],
        _buildShowOlder(context),
      ],
    );
  }

  Widget _buildReceivingsDay(BuildContext context, DateTime day) {
    final key = _dayKey(day);
    final dayReceivings = _receivings
        .where((r) => _dayKey(_attributedDate(r)) == key)
        .toList();
    final total = dayReceivings.fold<int>(
        0, (sum, r) => sum + _docTotal(r));
    final expanded = _expandedDays.contains(key);

    return _DayGroup(
      expanded: expanded,
      onToggle: () => _toggleDay(key),
      title: formatDayHeader(context, day),
      summary: '${AppLocalizations.of(context).receivingsCount(dayReceivings.length)} · ${formatEtb(total)}',
      children: dayReceivings.isEmpty
          ? [
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Text(
                  AppLocalizations.of(context).noReceiving,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ),
            ]
          : [for (final r in dayReceivings) _buildReceivingRow(context, r)],
    );
  }

  int _docTotal(ReceivingData receiving) {
    final items = _windowItems[receiving.id] ?? const <ReceivingItemData>[];
    return items.fold<int>(0, (sum, it) => sum + (it.costPrice * it.quantity).round());
  }

  Widget _buildReceivingRow(BuildContext context, ReceivingData receiving) {
    final time = formatTime(_attributedDate(receiving));
    final total = _docTotal(receiving);
    final notes = receiving.notes;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final items = _windowItems[receiving.id] ?? const <ReceivingItemData>[];
    final hasItems = items.isNotEmpty;
    final expanded = hasItems && !_collapsedReceivingIds.contains(receiving.id);

    final List<String> lines = [receiving.refNo, time];
    if (notes != null && notes.trim().isNotEmpty) {
      lines.add(notes.replaceAll('\n', ' · '));
    }

    return Column(
      children: [
        ListTile(
          onTap: () => context.push('/receiving/${receiving.id}'),
          leading: CircleAvatar(
            backgroundColor: isDark
                ? Colors.teal.shade900.withValues(alpha: 0.45)
                : Colors.teal.shade100,
            child: Icon(Icons.inventory_2,
                color: isDark ? Colors.teal.shade300 : Colors.teal.shade800),
          ),
          title: Text(
            formatEtb(total),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(lines.join(' · '),
              maxLines: 2, overflow: TextOverflow.ellipsis),
          trailing: IconButton(
            tooltip: expanded
                ? AppLocalizations.of(context).hideItems
                : AppLocalizations.of(context).showItems,
            icon: Icon(expanded ? Icons.expand_less : Icons.expand_more),
            onPressed: () {
              setState(() {
                if (expanded) {
                  _collapsedReceivingIds.add(receiving.id);
                } else {
                  _collapsedReceivingIds.remove(receiving.id);
                }
              });
            },
          ),
        ),
        if (expanded && hasItems)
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
                      '${formatEtb(item.costPrice)}',
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildShowOlder(BuildContext context) {
    final (start, _) = _windowRange();
    final hasOlder = _receivings.any((r) {
      final d = _attributedDate(r);
      final day = DateTime(d.year, d.month, d.day);
      return day.isBefore(start);
    });
    if (!hasOlder) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Center(
        child: TextButton.icon(
          onPressed: _showOlderDays,
          icon: const Icon(Icons.expand_more),
          label: Text(AppLocalizations.of(context).showOlderDays),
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
