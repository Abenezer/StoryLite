import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/database/database.dart';
import '../../../core/services/activity_service.dart';
import '../../../core/services/counterparty_service.dart';
import '../../../core/services/outbox_service.dart';
import '../../../core/services/stock_batch_service.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/utils/money.dart';
import '../../../core/utils/quantity.dart';
import '../../../l10n/app_localizations.dart';
import '../../items/application/item_service.dart';
import '../application/receiving_service.dart';

class ReceivingDetailScreen extends StatefulWidget {
  final String receivingId;

  const ReceivingDetailScreen({super.key, required this.receivingId});

  @override
  State<ReceivingDetailScreen> createState() => _ReceivingDetailScreenState();
}

class _ReceivingDetailScreenState extends State<ReceivingDetailScreen> {
  ReceivingData? _receiving;
  List<ReceivingItemData> _items = [];
  Map<String, DateTime> _itemExpiries = {};
  String? _supplierName;
  String? _creatorName;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadReceiving();
  }

  Future<void> _loadReceiving() async {
    final db = context.read<AppDatabase>();
    final outboxService = OutboxService(db);
    final receivingService =
        ReceivingService(db, outboxService, ItemService(db));

    final items = await receivingService.getReceivingItems(widget.receivingId);
    final header = await receivingService.getReceiving(widget.receivingId);
    final itemExpiries =
        await StockBatchService(db).getExpiriesForReceiving(widget.receivingId);
    final supplierId = header?.supplierId;
    final supplierName = supplierId == null
        ? null
        : await CounterpartyService(db).getSupplier(supplierId);
    final creatorName = header == null
        ? null
        : await ActivityService(db).creatorNameFor(
            aggregateType: 'receiving',
            aggregateId: header.id,
          );

    if (mounted) {
      setState(() {
        _receiving = header;
        _items = items;
        _itemExpiries = itemExpiries;
        _supplierName = supplierName?.name;
        _creatorName = creatorName;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_receiving == null) {
      return Center(child: Text(l10n.receivingNotFound));
    }

    final receiving = _receiving!;
    final date = receiving.receivingDate ?? receiving.createdAt;
    final quantityTotal = formatUnitQuantities(
      _items.map((item) => (item.unitSymbol, item.quantity)).toList(),
    );
    final totalCost = _items.fold<int>(
        0, (sum, item) => sum + (item.costPrice * item.quantity).round());
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          color: Theme.of(context).colorScheme.primaryContainer.withAlpha(64),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                receiving.refNo,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                formatDateTime(date),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              if (_supplierName != null) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.local_shipping_outlined,
                      size: 16,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _supplierName!,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ],
              if (_creatorName != null) ...[
                const SizedBox(height: 4),
                Text(
                  AppLocalizations.of(context).createdBy(_creatorName!),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  if (quantityTotal.isNotEmpty) ...[
                    _buildMetricChip(context, l10n.items, quantityTotal, Colors.blue, isDark),
                    const SizedBox(width: 12),
                  ],
                  _buildMetricChip(context, l10n.cost, formatEtb(totalCost), Colors.teal, isDark),
                ],
              ),
              if (receiving.notes != null && receiving.notes!.trim().isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  receiving.notes!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                      ),
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: _items.length,
            itemBuilder: (context, index) {
              final item = _items[index];
              final expiry = _itemExpiries[item.id];
              return ListTile(
                title: Text(item.itemName),
                subtitle: Text(
                  '${item.quantity} ${item.unitSymbol} x ${formatEtb(item.costPrice)} = ${formatEtb((item.costPrice * item.quantity).round())}',
                ),
                trailing: expiry == null
                    ? null
                    : Text(
                        l10n.expPrefix(formatDate(expiry)),
                        style: TextStyle(
                          fontSize: 12,
                          color: expiry.isBefore(DateTime.now())
                              ? Colors.red
                              : Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildMetricChip(
      BuildContext context, String label, String value, Color color, bool isDark) {
    final bg = color.withValues(alpha: 0.14);
    final border = color.withValues(alpha: 0.4);
    final textColor =
        isDark ? Color.lerp(color, Colors.white, 0.45)! : Color.lerp(color, Colors.black, 0.35)!;
    final valueColor =
        isDark ? Color.lerp(color, Colors.white, 0.15)! : Color.lerp(color, Colors.black, 0.55)!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: border),
      ),
      child: RichText(
        text: TextSpan(
          text: '$label ',
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.w600,
          ),
          children: [
            TextSpan(
              text: value,
              style: TextStyle(
                color: valueColor,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
