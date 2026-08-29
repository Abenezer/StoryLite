import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/database/database.dart';
import '../../../core/services/stock_batch_service.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/utils/money.dart';
import '../../../core/utils/qty_format.dart';
import '../../../l10n/app_localizations.dart';

/// Batch breakdown for one item: every open stock batch with remaining
/// quantity, unit cost, received date and expiry. On-hand quantity is the sum
/// of the rows (derived, never stored).
class StockBatchesScreen extends StatefulWidget {
  const StockBatchesScreen({super.key, required this.itemId});

  final String itemId;

  @override
  State<StockBatchesScreen> createState() => _StockBatchesScreenState();
}

class _StockBatchesScreenState extends State<StockBatchesScreen> {
  ItemData? _item;
  List<StockBatchData> _batches = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final db = context.read<AppDatabase>();
    final batches = StockBatchService(db);
    final item = await (db.select(
      db.item,
    )..where((p) => p.id.equals(widget.itemId))).getSingleOrNull();
    final openBatches = await batches.getOpenBatches(widget.itemId);
    if (mounted) {
      setState(() {
        _item = item;
        _batches = openBatches;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_item == null) {
      return Center(child: Text(l10n.itemNotFound));
    }

    final totalOnHand = _batches.fold<double>(
      0,
      (sum, b) => sum + b.remainingQuantity,
    );

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Text(_item!.name, style: theme.textTheme.titleLarge),
              ),
              IconButton(
                icon: const Icon(Icons.edit),
                tooltip: AppLocalizations.of(context).adjustStock,
                onPressed: () =>
                    context.push('/stock/adjust/${widget.itemId}'),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            l10n.onHandAcrossBatches(formatQty(totalOnHand), _batches.length),
            style: theme.textTheme.bodyMedium,
          ),
        ),
        Expanded(
          child: _batches.isEmpty
              ? Center(child: Text(l10n.noOpenBatches))
              : ListView.builder(
                  itemCount: _batches.length,
                  itemBuilder: (context, index) {
                    final batch = _batches[index];
                    final isExpired =
                        batch.expiryDate != null &&
                        !batch.expiryDate!.isAfter(DateTime.now());
                    return ListTile(
                      title: Text(
                        l10n.qtyRemaining(formatQty(batch.remainingQuantity)),
                      ),
                      subtitle: Text(
                        [
                          l10n.pricePerUnit(formatEtb(batch.unitCost)),
                          l10n.receivedOnDate(formatDate(batch.receivedAt)),
                          if (batch.expiryDate != null)
                            isExpired
                                ? l10n.expiredItem
                                : l10n.expiresDate(
                                    formatDate(batch.expiryDate!),
                                  ),
                        ].join(' · '),
                      ),
                      trailing: batch.expiryDate != null
                          ? Text(
                              formatDate(batch.expiryDate!),
                              style: TextStyle(
                                color: isExpired
                                    ? theme.colorScheme.error
                                    : theme.colorScheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            )
                          : null,
                    );
                  },
                ),
        ),
      ],
    );
  }
}
