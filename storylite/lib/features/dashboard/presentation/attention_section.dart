import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import '../../../core/utils/date_format.dart';
import '../../../l10n/app_localizations.dart';
import '../../items/application/item_service.dart';

class ExpiringBatchItem {
  final String itemId;
  final String itemName;
  final double remainingQuantity;
  final String unitSymbol;
  final DateTime expiryDate;

  const ExpiringBatchItem({
    required this.itemId,
    required this.itemName,
    required this.remainingQuantity,
    required this.unitSymbol,
    required this.expiryDate,
  });
}

class AttentionSection extends StatefulWidget {
  final List<ItemWithStock> lowStockItems;
  final List<ExpiringBatchItem> expiringItems;
  final int zeroPriceItems;

  const AttentionSection({
    super.key,
    required this.lowStockItems,
    required this.expiringItems,
    required this.zeroPriceItems,
  });

  @override
  State<AttentionSection> createState() => _AttentionSectionState();
}

class _AttentionSectionState extends State<AttentionSection> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final alertCount = widget.lowStockItems.length +
        widget.expiringItems.length +
        widget.zeroPriceItems;

    if (alertCount == 0) return const SizedBox.shrink();

    final isDark = Theme.of(context).brightness == Brightness.dark;

    final redContainer = isDark ? Colors.red.shade900.withValues(alpha: 0.4) : Colors.red.shade50;
    final redStrong = isDark ? Colors.red.shade300 : Colors.red.shade700;

    final hasExpanded = widget.lowStockItems.isNotEmpty ||
        widget.expiringItems.isNotEmpty ||
        widget.zeroPriceItems > 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => setState(() => _expanded = hasExpanded && !_expanded),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              child: Row(
                children: [
                  Icon(Icons.notifications_active_outlined,
                      color: Theme.of(context).colorScheme.primary),
                  const SizedBox(width: 8),
                  Text(l10n.attention,
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: redContainer,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text('$alertCount',
                        style: TextStyle(
                          color: redStrong,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        )),
                  ),
                  const Spacer(),
                  AnimatedRotation(
                    turns: _expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(Icons.keyboard_arrow_down,
                        color: Theme.of(context).colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ),
        ),
        AnimatedCrossFade(
          firstChild: const SizedBox(width: double.infinity, height: 0),
          secondChild: _buildExpandedContent(context),
          crossFadeState:
              _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
          duration: const Duration(milliseconds: 250),
          sizeCurve: Curves.easeInOut,
        ),
      ],
    );
  }

  Widget _buildExpandedContent(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final redContainer =
        isDark ? Colors.red.shade900.withValues(alpha: 0.4) : Colors.red.shade50;
    final redStrong = isDark ? Colors.red.shade300 : Colors.red.shade700;
    final redMid = isDark ? Colors.red.shade200 : Colors.red.shade400;
    final redAccent = isDark ? Colors.red.shade200 : Colors.red;
    final orangeContainer =
        isDark ? Colors.orange.shade900.withValues(alpha: 0.4) : Colors.orange.shade50;
    final orangeStrong = isDark ? Colors.orange.shade300 : Colors.orange.shade700;

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.zeroPriceItems > 0)
            Card(
              color: redContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.warning_amber, color: redAccent),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l10n.itemsWithoutSellingPrice(widget.zeroPriceItems),
                        style: TextStyle(color: redAccent),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (widget.lowStockItems.isNotEmpty) ...[
            const SizedBox(height: 12),
            Card(
              color: orangeContainer,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.warning_amber,
                            color: orangeStrong, size: 20),
                        const SizedBox(width: 8),
                        Text(l10n.lowStock,
                            style: const TextStyle(fontWeight: FontWeight.w600)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ...widget.lowStockItems.take(3).map(
                          (p) => ListTile(
                            dense: true,
                            title: Text(p.item.name),
                            trailing: Text(
                              '${_fmtQty(p.quantityOnHand)} ${p.unitSymbol}',
                              style: TextStyle(color: orangeStrong),
                            ),
                            onTap: () => context.push('/items/${p.item.id}'),
                          ),
                        ),
                    if (widget.lowStockItems.length > 3) ...[
                      const SizedBox(height: 4),
                      Text(
                        l10n.itemsNeedAttention(widget.lowStockItems.length),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
          if (widget.expiringItems.isNotEmpty) ...[
            const SizedBox(height: 12),
            Card(
              color: redContainer,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.schedule,
                            color: redMid, size: 20),
                        const SizedBox(width: 8),
                        Text(l10n.expiring,
                            style: const TextStyle(fontWeight: FontWeight.w600)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ...widget.expiringItems.take(5).map((b) {
                      final isExpired =
                          b.expiryDate.isBefore(DateTime.now());
                      return ListTile(
                        dense: true,
                        title: Text(b.itemName),
                        subtitle: Text(
                            '${_fmtQty(b.remainingQuantity)} ${b.unitSymbol}'),
                        trailing: Text(
                          isExpired
                              ? l10n.expiredOnDate(formatDate(b.expiryDate))
                              : formatDate(b.expiryDate),
                          style: TextStyle(
                            color: isExpired ? redStrong : redMid,
                            fontWeight:
                                isExpired ? FontWeight.w600 : FontWeight.normal,
                          ),
                        ),
                        onTap: () => context.push('/items/${b.itemId}'),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  static String _fmtQty(double q) =>
      q % 1 == 0 ? q.toStringAsFixed(0) : q.toString();
}
