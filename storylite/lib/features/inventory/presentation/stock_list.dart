import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/database/database.dart';
import '../../../core/services/outbox_service.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/utils/qty_format.dart';
import '../../../l10n/app_localizations.dart';
import '../../items/application/item_service.dart';
import '../application/stock_period.dart';
import '../application/stock_service.dart';

class StockListScreen extends StatefulWidget {
  const StockListScreen({super.key});

  @override
  State<StockListScreen> createState() => _StockListScreenState();
}

class _StockListScreenState extends State<StockListScreen> {
  List<ItemWithStock> _items = [];
  Map<String, MovementFigures> _figures = const {};
  bool _loading = true;
  String _search = '';
  StockPeriodOption _periodOption = StockPeriodOption.sinceLastCount;
  DateTime? _customFrom;
  DateTime? _customTo;
  bool _noCountYet = false;
  DateTime? _lastCountAt;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _customFrom = DateTime(now.year, now.month, 1);
    _customTo = DateTime(now.year, now.month, now.day);
    _loadStock();
  }

  Future<void> _loadStock() async {
    final db = context.read<AppDatabase>();
    final itemService = ItemService(db);
    final stockService = StockService(db, OutboxService(db));
    final period = await StockPeriodResolver(db).resolve(
      _periodOption,
      customFrom: _customFrom,
      customTo: _customTo,
    );
    final items = await itemService.getItemsWithStock(
      search: _search.isEmpty ? null : _search,
    );
    final figures = await stockService.getMovementFigures(
      from: period.from,
      to: period.to,
    );
    if (mounted) {
      setState(() {
        _items = items;
        _figures = figures;
        _noCountYet = period.noCountYet;
        _lastCountAt = period.from;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Stack(
      children: [
        Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: TextField(
                decoration: InputDecoration(
                  hintText: l10n.search,
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _search.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            setState(() => _search = '');
                            _loading = true;
                            _loadStock();
                          },
                        )
                      : null,
                ),
                onChanged: (v) {
                  setState(() {
                    _search = v;
                    _loading = true;
                  });
                  _loadStock();
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(Icons.date_range, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DropdownButton<StockPeriodOption>(
                          value: _periodOption,
                          isExpanded: true,
                          underline: const SizedBox.shrink(),
                          items: [
                            for (final option in StockPeriodOption.values)
                              DropdownMenuItem(
                                value: option,
                                child: Text(_periodLabel(option)),
                              ),
                          ],
                          onChanged: (v) {
                            if (v == null) return;
                            setState(() {
                              _periodOption = v;
                              _loading = true;
                            });
                            _loadStock();
                          },
                        ),
                      ),
                    ],
                  ),
                  if (_periodOption == StockPeriodOption.sinceLastCount) ...[
                    const SizedBox(height: 4),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        _noCountYet
                            ? l10n.noStockCountApplied
                            : _lastCountAt != null
                            ? l10n.sinceLastCount(formatDate(_lastCountAt!))
                            : '',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                  if (_periodOption == StockPeriodOption.custom)
                    _buildCustomRange(),
                ],
              ),
            ),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _items.isEmpty
                  ? Center(child: Text(l10n.noItemsInStock))
                  : LayoutBuilder(builder: (context, constraints) {
                      final columns = _columnsForWidth(
                        constraints.maxWidth,
                      );
                      if (columns == 1) {
                        return ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                          itemCount: _items.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) =>
                              _buildCard(context, _items[index]),
                        );
                      }
                      const spacing = 12.0;
                      final cardWidth =
                          (constraints.maxWidth -
                                  32 -
                                  spacing * (columns - 1)) /
                              columns;
                      return SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                        child: Wrap(
                          spacing: spacing,
                          runSpacing: spacing,
                          children: [
                            for (final entry in _items)
                              SizedBox(
                                width: cardWidth,
                                child: _buildCard(context, entry),
                              ),
                          ],
                        ),
                      );
                    }),
            ),
          ],
        ),
        Positioned(
          right: 16,
          bottom: 16,
          child: FloatingActionButton.extended(
            heroTag: 'count-stock-fab',
            onPressed: () async {
              await context.push('/stock/count');
              if (mounted) _loadStock();
            },
            icon: const Icon(Icons.playlist_add_check),
            label: Text(l10n.countStock),
          ),
        ),
      ],
    );
  }

  Widget _buildCustomRange() {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              icon: const Icon(Icons.calendar_today, size: 18),
              label: Text(formatDate(_customFrom!)),
              onPressed: () => _pickDate(initial: _customFrom!, isFrom: true),
            ),
          ),
          const SizedBox(width: 8),
          Text(AppLocalizations.of(context).to),
          const SizedBox(width: 8),
          Expanded(
            child: OutlinedButton.icon(
              icon: const Icon(Icons.calendar_today, size: 18),
              label: Text(formatDate(_customTo!)),
              onPressed: () => _pickDate(initial: _customTo!, isFrom: false),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickDate({
    required DateTime initial,
    required bool isFrom,
  }) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked == null) return;
    setState(() {
      if (isFrom) {
        _customFrom = picked;
        if (_customTo!.isBefore(picked)) _customTo = picked;
      } else {
        _customTo = picked;
        if (_customFrom!.isAfter(picked)) _customFrom = picked;
      }
      _loading = true;
    });
    _loadStock();
  }

  Widget _buildCard(BuildContext context, ItemWithStock entry) {
    final p = entry.item;
    final theme = Theme.of(context);
    final isLowStock =
        p.lowStockThreshold != null &&
        entry.quantityOnHand <= p.lowStockThreshold!;
    final isDark = theme.brightness == Brightness.dark;
    final stockColor = isLowStock
        ? (isDark ? Colors.orange.shade300 : Colors.orange.shade700)
        : (isDark ? Colors.green.shade300 : Colors.green.shade700);
    final stockBg = isLowStock
        ? (isDark
              ? Colors.orange.shade900.withValues(alpha: 0.4)
              : Colors.orange.shade100)
        : (isDark
              ? Colors.green.shade900.withValues(alpha: 0.4)
              : Colors.green.shade100);

    final figures = _figures[entry.item.id] ??
        const MovementFigures(
          itemId: '',
          sold: 0,
          received: 0,
          adjusted: 0,
        );
    final initial = entry.quantityOnHand +
        figures.sold -
        figures.received -
        figures.adjusted;

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () async {
          await context.push('/stock/batches/${p.id}');
          if (mounted) _loadStock();
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 76,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: stockBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            formatQty(entry.quantityOnHand),
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: stockColor,
                            ),
                          ),
                        ),
                        Text(
                          entry.unitSymbol,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: stockColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.name,
                          style: theme.textTheme.titleMedium,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (entry.openBatchCount > 0) ...[
                          const SizedBox(height: 4),
                          Text(
                            AppLocalizations.of(
                              context,
                            ).batchCount(entry.openBatchCount),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _statCell(
                    label: AppLocalizations.of(context).initial,
                    value: formatQty(initial),
                    valueColor: theme.colorScheme.onSurfaceVariant,
                  ),
                  _statCell(
                    label: AppLocalizations.of(context).sold,
                    value: formatQty(figures.sold),
                  ),
                  _statCell(
                    label: AppLocalizations.of(context).received,
                    value: formatQty(figures.received),
                  ),
                  _statCell(
                    label: AppLocalizations.of(context).adjusted,
                    value: _formatSigned(figures.adjusted),
                    valueColor: _signColor(figures.adjusted),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statCell({
    required String label,
    required String value,
    Color? valueColor,
  }) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }

  String _formatSigned(double v) {
    if (v == 0) return '0';
    return v > 0 ? '+${formatQty(v)}' : '-${formatQty(v.abs())}';
  }

  Color? _signColor(double v) {
    if (v == 0) return null;
    if (v > 0) {
      return Theme.of(context).brightness == Brightness.dark
          ? Colors.green.shade300
          : Colors.green.shade700;
    }
    return Theme.of(context).colorScheme.error;
  }

  int _columnsForWidth(double width) {
    if (width >= 1200) return 4;
    if (width >= 768) return 3;
    return 1;
  }

  String _periodLabel(StockPeriodOption option) {
    switch (option) {
      case StockPeriodOption.sinceLastCount:
        return AppLocalizations.of(context).sinceLastCountTitle;
      case StockPeriodOption.today:
        return AppLocalizations.of(context).today;
      case StockPeriodOption.thisWeek:
        return AppLocalizations.of(context).thisWeek;
      case StockPeriodOption.thisMonth:
        return AppLocalizations.of(context).thisMonth;
      case StockPeriodOption.custom:
        return AppLocalizations.of(context).custom;
    }
  }
}
