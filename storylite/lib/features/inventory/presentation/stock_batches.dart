import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/database/database.dart';
import '../../../core/services/stock_batch_service.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/utils/money.dart';
import '../../../l10n/app_localizations.dart';

/// Batch breakdown for one product: every open stock batch with remaining
/// quantity, unit cost, received date and expiry. On-hand quantity is the sum
/// of the rows (derived, never stored).
class StockBatchesScreen extends StatefulWidget {
  const StockBatchesScreen({super.key, required this.productId});

  final String productId;

  @override
  State<StockBatchesScreen> createState() => _StockBatchesScreenState();
}

class _StockBatchesScreenState extends State<StockBatchesScreen> {
  ProductData? _product;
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
    final product = await (db.select(db.product)
          ..where((p) => p.id.equals(widget.productId)))
        .getSingleOrNull();
    final openBatches = await batches.getOpenBatches(widget.productId);
    if (mounted) {
      setState(() {
        _product = product;
        _batches = openBatches;
        _loading = false;
      });
    }
  }

  String _qty(double qty) =>
      qty == qty.roundToDouble() ? qty.toStringAsFixed(0) : qty.toString();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_product == null) {
      return const Center(child: Text('Product not found'));
    }

    final totalOnHand =
        _batches.fold<double>(0, (sum, b) => sum + b.remainingQuantity);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  _product!.name,
                  style: theme.textTheme.titleLarge,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit),
                tooltip: AppLocalizations.of(context).adjustStock,
                onPressed: () =>
                    context.push('/stock/adjust/${widget.productId}'),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            '${_qty(totalOnHand)} on hand across ${_batches.length} '
            '${_batches.length == 1 ? 'batch' : 'batches'}',
            style: theme.textTheme.bodyMedium,
          ),
        ),
        Expanded(
          child: _batches.isEmpty
              ? const Center(child: Text('No open batches'))
              : ListView.builder(
                  itemCount: _batches.length,
                  itemBuilder: (context, index) {
                    final batch = _batches[index];
                    final isExpired = batch.expiryDate != null &&
                        !batch.expiryDate!.isAfter(DateTime.now());
                    return ListTile(
                      title: Text('${_qty(batch.remainingQuantity)} remaining'),
                      subtitle: Text(
                        [
                          '${formatEtb(batch.unitCost)} / unit',
                          'Received ${formatDate(batch.receivedAt)}',
                          if (batch.expiryDate != null)
                            '${isExpired ? 'Expired' : 'Expires'} ${formatDate(batch.expiryDate!)}',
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
