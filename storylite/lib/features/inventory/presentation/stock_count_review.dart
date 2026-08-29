import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/database/database.dart';
import '../../../core/services/session_provider.dart';
import '../../../core/utils/qty_format.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/utils/ui_error.dart';
import '../application/stock_count_service.dart';

/// Step 3 of the stock count: review the counted quantities against the hidden
/// system snapshots, then apply the reconciliation. Applying turns every
/// non-zero difference into a signed stock adjustment in one transaction.
class StockCountReviewScreen extends StatefulWidget {
  final String stockCountId;

  const StockCountReviewScreen({super.key, required this.stockCountId});

  @override
  State<StockCountReviewScreen> createState() => _StockCountReviewScreenState();
}

class _StockCountReviewScreenState extends State<StockCountReviewScreen> {
  List<StockCountItemView> _items = [];
  bool _loading = true;
  bool _applying = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final db = context.read<AppDatabase>();
    final items = await StockCountService(
      db,
    ).getCountItems(widget.stockCountId);
    if (mounted) {
      setState(() {
        _items = items;
        _loading = false;
      });
    }
  }

  Future<void> _apply() async {
    setState(() => _applying = true);
    try {
      final db = context.read<AppDatabase>();
      final countsService = StockCountService(db);
      final session = context.read<SessionProvider>();

      await countsService.applyReconciliation(
        widget.stockCountId,
        createdBy: session.userId ?? '',
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).countAppliedToStock),
          ),
        );
        context.go('/stock');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _applying = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(localizedErrorMessage(AppLocalizations.of(context), e)),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final differences = _items.where((i) => i.item.difference != 0).length;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Text(
            differences == 0
                ? l10n.countEverythingMatches
                : l10n.countDifferencesDescription(differences),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [for (final item in _items) _buildRow(context, item)],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton.icon(
              onPressed: _applying ? null : _apply,
              icon: _applying
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check_circle_outline),
              label: Text(differences == 0 ? l10n.closeCount : l10n.applyCount),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRow(BuildContext context, StockCountItemView item) {
    final theme = Theme.of(context);
    final diff = item.item.difference;
    final isDark = theme.brightness == Brightness.dark;
    final diffColor = diff == 0
        ? (isDark ? Colors.green.shade300 : Colors.green.shade700)
        : (isDark ? Colors.red.shade300 : Colors.red.shade700);
    final diffBg = diff == 0
        ? (isDark
              ? Colors.green.shade900.withValues(alpha: 0.35)
              : Colors.green.shade50)
        : (isDark
              ? Colors.red.shade900.withValues(alpha: 0.35)
              : Colors.red.shade50);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(item.itemName, style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    AppLocalizations.of(context).systemQuantity(
                      formatQty(item.item.systemQtySnapshot),
                      item.unitSymbol,
                    ),
                    style: theme.textTheme.bodySmall,
                  ),
                ),
                Expanded(
                  child: Text(
                    AppLocalizations.of(context).countedQuantityLabel(
                      formatQty(item.item.countedQty),
                      item.unitSymbol,
                    ),
                    style: theme.textTheme.bodySmall,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: diffBg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    diff == 0
                        ? AppLocalizations.of(context).match
                        : '${diff > 0 ? '+' : ''}${formatQty(diff)}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: diffColor,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
