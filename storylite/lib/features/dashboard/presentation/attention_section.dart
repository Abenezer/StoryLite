import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/utils/date_format.dart';
import '../../products/application/product_service.dart';

class ExpiringBatchItem {
  final String productId;
  final String productName;
  final double remainingQuantity;
  final String unitSymbol;
  final DateTime expiryDate;

  const ExpiringBatchItem({
    required this.productId,
    required this.productName,
    required this.remainingQuantity,
    required this.unitSymbol,
    required this.expiryDate,
  });
}

class AttentionSection extends StatefulWidget {
  final List<ProductWithStock> lowStockProducts;
  final List<ExpiringBatchItem> expiringProducts;
  final int zeroPriceProducts;

  const AttentionSection({
    super.key,
    required this.lowStockProducts,
    required this.expiringProducts,
    required this.zeroPriceProducts,
  });

  @override
  State<AttentionSection> createState() => _AttentionSectionState();
}

class _AttentionSectionState extends State<AttentionSection> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final alertCount = widget.lowStockProducts.length +
        widget.expiringProducts.length +
        widget.zeroPriceProducts;

    if (alertCount == 0) return const SizedBox.shrink();

    final isDark = Theme.of(context).brightness == Brightness.dark;

    final redContainer = isDark ? Colors.red.shade900.withValues(alpha: 0.4) : Colors.red.shade50;
    final redStrong = isDark ? Colors.red.shade300 : Colors.red.shade700;

    final hasExpanded = widget.lowStockProducts.isNotEmpty ||
        widget.expiringProducts.isNotEmpty ||
        widget.zeroPriceProducts > 0;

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
                  Text('Attention',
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
          if (widget.zeroPriceProducts > 0)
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
                        '${widget.zeroPriceProducts} products without selling price',
                        style: TextStyle(color: redAccent),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (widget.lowStockProducts.isNotEmpty) ...[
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
                        const Text('Low Stock',
                            style: TextStyle(fontWeight: FontWeight.w600)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ...widget.lowStockProducts.take(3).map(
                          (p) => ListTile(
                            dense: true,
                            title: Text(p.product.name),
                            trailing: Text(
                              '${_fmtQty(p.quantityOnHand)} ${p.unitSymbol}',
                              style: TextStyle(color: orangeStrong),
                            ),
                            onTap: () => context.push('/products/${p.product.id}'),
                          ),
                        ),
                    if (widget.lowStockProducts.length > 3) ...[
                      const SizedBox(height: 4),
                      Text(
                        '${widget.lowStockProducts.length} products need attention',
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
          if (widget.expiringProducts.isNotEmpty) ...[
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
                        const Text('Expiring',
                            style: TextStyle(fontWeight: FontWeight.w600)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ...widget.expiringProducts.take(5).map((b) {
                      final isExpired =
                          b.expiryDate.isBefore(DateTime.now());
                      return ListTile(
                        dense: true,
                        title: Text(b.productName),
                        subtitle: Text(
                            '${_fmtQty(b.remainingQuantity)} ${b.unitSymbol}'),
                        trailing: Text(
                          isExpired
                              ? 'EXPIRED ${formatDate(b.expiryDate)}'
                              : formatDate(b.expiryDate),
                          style: TextStyle(
                            color: isExpired ? redStrong : redMid,
                            fontWeight:
                                isExpired ? FontWeight.w600 : FontWeight.normal,
                          ),
                        ),
                        onTap: () => context.push('/products/${b.productId}'),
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
