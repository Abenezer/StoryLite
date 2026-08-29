import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import '../../../core/utils/money.dart';
import '../../../core/utils/date_format.dart';
import '../../../l10n/app_localizations.dart';
import '../application/activity_summary_service.dart';
import '../application/dashboard_period.dart';

/// Root activity & summary component. Renders the selected date range's
/// overview. Presentation is role-aware:
///   - owner    → store visibility (sales / received / adjustments / quantity)
///   - operator → mental reconciliation (transaction counts + recent activity)
class DashboardActivitySheet extends StatelessWidget {
  final String role;
  final StoreActivitySummary summary;
  final DashboardPeriod period;
  final DateRange? customRange;
  final Future<void> Function(DashboardPeriod, DateRange?) onPeriodChanged;

  const DashboardActivitySheet({
    super.key,
    required this.role,
    required this.summary,
    required this.period,
    required this.customRange,
    required this.onPeriodChanged,
  });

  bool get _isOwner => role == 'owner';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = _isOwner ? l10n.overview : l10n.todaysActivity;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const Spacer(),
            PopupMenuButton<DashboardPeriod>(
              initialValue: period,
              onSelected: (p) => _handlePeriod(context, p),
              itemBuilder: (context) => DashboardPeriod.values
                  .map((p) => PopupMenuItem(
                      value: p, child: Text(dashboardPeriodLabel(l10n, p))))
                  .toList(),
              child: Chip(
                avatar: const Icon(Icons.calendar_today, size: 18),
                label: Text(_periodLabel(l10n)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_isOwner)
          ..._ownerOverview(context)
        else
          ..._operatorOverview(context),
        if (summary.recentActivity.isNotEmpty) ...[
          const SizedBox(height: 24),
          Text(l10n.recentActivity, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: summary.recentActivity.length,
                itemBuilder: (context, index) =>
                    _ActivityTile(item: summary.recentActivity[index]),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _handlePeriod(BuildContext context, DashboardPeriod p) async {
    if (p != DashboardPeriod.custom) {
      await onPeriodChanged(p, customRange);
      return;
    }
    final initial = customRange ??
        DateRange(startDate: DateTime.now(), endDate: DateTime.now());
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 1)),
      initialDateRange:
          DateTimeRange(start: initial.startDate, end: initial.endDate),
    );
    if (picked == null) return;
    await onPeriodChanged(DashboardPeriod.custom,
        DateRange(startDate: picked.start, endDate: picked.end));
  }

  String _periodLabel(AppLocalizations l10n) {
    if (period == DashboardPeriod.custom) {
      return customRange == null
          ? l10n.custom
          : l10n.dateRange(
              formatDate(customRange!.startDate),
              formatDate(customRange!.endDate),
            );
    }
    return dashboardPeriodLabel(l10n, period);
  }

  List<Widget> _ownerOverview(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return [
      _OwnerSalesCard(
        saleCount: summary.saleCount,
        revenue: summary.revenue,
        cogs: summary.cogs,
        profit: summary.profit,
        quantitySold: summary.quantitySold,
        onTap: () => GoRouter.of(context).push('/sales/new'),
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          _OwnerSubCard(
            title: l10n.received,
            icon: Icons.download_done,
            iconColor: Colors.blue,
            primary: l10n.receivingsCount(summary.receivingCount),
            secondary: formatEtb(summary.receivedValue),
            tertiary: summary.quantityReceived.isEmpty ? null : summary.quantityReceived.compact,
            actionLabel: l10n.receiveItems,
            onTap: () => GoRouter.of(context).push('/receiving/new'),
          ),
          const SizedBox(width: 12),
          _OwnerSubCard(
            title: l10n.adjustments,
            icon: Icons.tune,
            iconColor: Colors.orange,
            primary: '${summary.adjustmentCount}',
            secondary: null,
            tertiary: null,
            actionLabel: l10n.adjustStock,
            onTap: () => GoRouter.of(context).push('/stock'),
          ),
        ],
      ),
    ];
  }

  List<Widget> _operatorOverview(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return [
      _SalesHeroCard(
        saleCount: summary.saleCount,
        revenue: summary.revenue,
        quantitySold: summary.quantitySold,
        onTap: () => GoRouter.of(context).push('/sales/new'),
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          _OperatorStatCard(
            icon: Icons.download_done,
            iconColor: Colors.blue,
            label: l10n.received,
            value: '${summary.receivingCount}',
            actionLabel: l10n.receiveItems,
            onTap: () => GoRouter.of(context).push('/receiving/new'),
          ),
          const SizedBox(width: 12),
          _OperatorStatCard(
            icon: Icons.inventory_2,
            iconColor: Colors.orange,
            label: l10n.adjustments,
            value: '${summary.adjustmentCount}',
            actionLabel: l10n.viewStock,
            onTap: () => GoRouter.of(context).push('/stock'),
          ),
        ],
      ),
    ];
  }
}

class _SalesHeroCard extends StatelessWidget {
  final int saleCount;
  final int revenue;
  final UnitQuantities quantitySold;
  final VoidCallback onTap;

  const _SalesHeroCard({
    required this.saleCount,
    required this.revenue,
    required this.quantitySold,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 100,
          child: Row(
            children: [
              Expanded(
                flex: 6,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.point_of_sale, size: 18, color: Colors.green.shade700),
                          const SizedBox(width: 6),
                          Text(l10n.sales,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                                  )),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text('$saleCount',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  )),
                          const SizedBox(width: 12),
                          Text(formatEtb(revenue),
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  )),
                        ],
                      ),
                      if (!quantitySold.isEmpty) ...[
                        const SizedBox(height: 4),
                        Text(quantitySold.compact,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                )),
                      ],
                    ],
                  ),
                ),
              ),
              Expanded(
                flex: 3,
                child: Container(
                  color: Colors.green.withAlpha(30),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.point_of_sale, size: 28, color: Colors.green.shade700),
                      const SizedBox(height: 4),
                      Text(l10n.newSale,
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: Colors.green.shade700,
                                fontWeight: FontWeight.w700,
                              )),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OwnerSalesCard extends StatelessWidget {
  final int saleCount;
  final int revenue;
  final int cogs;
  final int profit;
  final UnitQuantities quantitySold;
  final VoidCallback onTap;

  const _OwnerSalesCard({
    required this.saleCount,
    required this.revenue,
    required this.cogs,
    required this.profit,
    required this.quantitySold,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.point_of_sale, size: 20, color: Colors.green.shade700),
                    const SizedBox(width: 6),
                    Text(l10n.sales,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            )),
                  ],
                ),
                const SizedBox(height: 8),
                Text(l10n.transactions(saleCount),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _AmountBadge(label: l10n.revenue, value: revenue, color: Colors.green),
                    const SizedBox(width: 16),
                    _AmountBadge(label: l10n.cogs, value: cogs, color: Colors.red),
                    const SizedBox(width: 16),
                    _AmountBadge(label: l10n.profit, value: profit, color: Colors.blue),
                  ],
                ),
                if (!quantitySold.isEmpty) ...[
                  const SizedBox(height: 8),
                  Text(quantitySold.compact,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          )),
                ],
              ],
            ),
          ),
          InkWell(
            onTap: onTap,
            child: Container(
              width: double.infinity,
              color: Colors.green.withAlpha(30),
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.point_of_sale, size: 18, color: Colors.green.shade700),
                  const SizedBox(width: 6),
                  Text(l10n.newSale,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: Colors.green.shade700,
                            fontWeight: FontWeight.w700,
                          )),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AmountBadge extends StatelessWidget {
  final String label;
  final int value;
  final Color color;

  const _AmountBadge({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                )),
        Text(formatEtb(value),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                )),
      ],
    );
  }
}

class _OwnerSubCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color iconColor;
  final String primary;
  final String? secondary;
  final String? tertiary;
  final String? actionLabel;
  final VoidCallback? onTap;

  const _OwnerSubCard({
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.primary,
    this.secondary,
    this.tertiary,
    this.actionLabel,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(icon, size: 18, color: iconColor),
                      const SizedBox(width: 6),
                      Text(title,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                              )),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(primary,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          )),
                  if (secondary != null) ...[
                    const SizedBox(height: 4),
                    Text(secondary!,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            )),
                  ],
                  if (tertiary != null) ...[
                    const SizedBox(height: 4),
                    Text(tertiary!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            )),
                  ],
                ],
              ),
            ),
            if (actionLabel != null) ...[
              const Divider(height: 1),
              InkWell(
                onTap: onTap,
                child: Container(
                  width: double.infinity,
                  color: iconColor.withAlpha(20),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icon, size: 16, color: iconColor),
                      const SizedBox(width: 6),
                      Text(actionLabel!,
                          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                color: iconColor,
                                fontWeight: FontWeight.w700,
                              )),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _OperatorStatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final String actionLabel;
  final VoidCallback onTap;

  const _OperatorStatCard({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.actionLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 72,
            child: Row(
              children: [
                Expanded(
                  flex: 5,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 12, top: 10, bottom: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(label,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                )),
                        const SizedBox(height: 2),
                        Text(value,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                )),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  flex: 4,
                  child: Container(
                    color: iconColor.withAlpha(25),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(icon, size: 20, color: iconColor),
                        const SizedBox(height: 1),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(actionLabel,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: iconColor,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 9,
                                  )),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  final RecentActivityItem item;

  const _ActivityTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final icon = switch (item.type) {
      'sale' => Icons.receipt_long,
      'receiving' => Icons.download_done,
      _ => Icons.tune,
    };
    return ListTile(
      dense: true,
      leading: CircleAvatar(
        radius: 18,
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: Icon(icon, size: 18),
      ),
      title: Text(item.title),
      subtitle: item.subtitle.isEmpty
          ? Text(formatTime(item.timestamp))
          : Text('${formatTime(item.timestamp)}  ·  ${item.subtitle}'),
      trailing: const Icon(Icons.chevron_right, size: 18),
      onTap: () => _openDetail(context),
    );
  }

  void _openDetail(BuildContext context) {
    final id = item.id;
    switch (item.type) {
      case 'sale':
        if (id != null) GoRouter.of(context).push('/sales/$id');
        break;
      case 'receiving':
        if (id != null) GoRouter.of(context).push('/receiving/$id');
        break;
      default:
        GoRouter.of(context).push('/stock');
    }
  }
}

