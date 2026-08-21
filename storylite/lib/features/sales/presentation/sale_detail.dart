import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/database/database.dart';
import '../../../core/services/activity_service.dart';
import '../../../core/services/counterparty_service.dart';
import '../../../core/services/outbox_service.dart';
import '../../../core/services/session_provider.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/utils/money.dart';
import '../../../core/utils/pdf_document.dart';
import '../../../core/utils/qty_format.dart';
import '../../../core/utils/quantity.dart';
import '../../../l10n/app_localizations.dart';
import '../application/sale_service.dart';

class SaleDetailScreen extends StatefulWidget {
  final String saleId;

  const SaleDetailScreen({super.key, required this.saleId});

  @override
  State<SaleDetailScreen> createState() => _SaleDetailScreenState();
}

class _SaleDetailScreenState extends State<SaleDetailScreen> {
  SaleData? _sale;
  List<SaleItemData> _items = [];
  String? _customerName;
  String? _creatorName;
  String? _storeName;
  bool _loading = true;
  bool _isVoiding = false;
  bool _sharingPdf = false;

  @override
  void initState() {
    super.initState();
    _loadSale();
  }

  Future<void> _loadSale() async {
    final db = context.read<AppDatabase>();
    final outboxService = OutboxService(db);
    final saleService = SaleService(db, outboxService);

    final sale = await saleService.getSale(widget.saleId);
    final items = await saleService.getSaleItems(widget.saleId);
    final customerId = sale?.customerId;
    final customerName = customerId == null
        ? null
        : await CounterpartyService(db).getCustomer(customerId);
    final creatorName = sale == null
        ? null
        : await ActivityService(db).creatorNameFor(
            aggregateType: 'sale',
            aggregateId: sale.id,
          );
    final store = await (db.select(db.store)..limit(1)).getSingleOrNull();

    if (mounted) {
      setState(() {
      _sale = sale;
      _items = items;
      _customerName = customerName?.name;
      _creatorName = creatorName;
      _storeName = store?.name;
      _loading = false;
    });
    }
  }

  Future<void> _voidSale() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Void Sale'),
        content: Text('Void sale ${_sale!.refNo}? Stock will be restored.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Void', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isVoiding = true);

    try {
      final db = context.read<AppDatabase>();
      final outboxService = OutboxService(db);
      final saleService = SaleService(db, outboxService);
      final session = context.read<SessionProvider>();

      await saleService.voidSale(widget.saleId, createdBy: session.userId ?? '');
      await _loadSale();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sale voided, stock restored')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isVoiding = false);
    }
  }

  /// A customer-facing invoice: store header, invoice number, line items and
  /// the total only. Cost, COGS and profit are internal and never appear here.
  PdfDocument _buildInvoicePdf() {
    final isVoided = _sale!.saleStatus == 'voided';
    return PdfDocument(
      title: isVoided ? 'Invoice — VOIDED' : 'Invoice',
      headerLines: [
        if (_storeName != null && _storeName!.isNotEmpty) 'Store: $_storeName',
        'Invoice #: ${_sale!.refNo}',
        'Date: ${formatDateTime(_sale!.createdAt)}',
        if (_customerName != null) 'Customer: $_customerName',
      ],
      columns: const [
        PdfColumn(header: 'Item', flex: 2.4),
        PdfColumn(header: 'Qty', flex: 0.8),
        PdfColumn(header: 'Unit', flex: 0.8),
        PdfColumn(header: 'Unit Price', flex: 1.2, align: pdfAlignRight),
        PdfColumn(header: 'Line Total', flex: 1.2, align: pdfAlignRight),
      ],
      rows: [
        for (final item in _items)
          [
            item.itemName,
            formatQty(item.quantity),
            item.unitSymbol,
            formatEtb(item.unitPrice),
            formatEtb(item.subtotal),
          ],
      ],
      footerLines: [
        'Total: ${formatEtb(_sale!.totalAmount)}',
        if (isVoided)
          'VOIDED on ${formatDateTime(_sale!.voidedAt ?? _sale!.createdAt)}',
      ],
    );
  }

  Future<void> _getInvoice() async {
    setState(() => _sharingPdf = true);
    try {
      final bytes = await buildPdfBytes(_buildInvoicePdf());
      await shareOrSavePdf(
        bytes: bytes,
        filename: 'invoice-${_sale!.refNo}.pdf',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not share PDF: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _sharingPdf = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_sale == null) return const Center(child: Text('Sale not found'));

    final isVoided = _sale!.saleStatus == 'voided';
    final totalCogs = _items.fold<int>(0, (sum, item) => sum + item.cogs);
    final grossProfit = _sale!.totalAmount - totalCogs;
    final quantityTotal = formatUnitQuantities(
      _items.map((item) => (item.unitSymbol, item.quantity)).toList(),
    );
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final voidBg = isDark
        ? Colors.red.shade900.withValues(alpha: 0.35)
        : Colors.red.shade50;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          color: isVoided ? voidBg : theme.colorScheme.primaryContainer.withAlpha(64),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _sale!.refNo,
                style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      decoration: isVoided ? TextDecoration.lineThrough : null,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                formatDateTime(_sale!.createdAt),
                style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
              ),
              if (_customerName != null) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.person_outline,
                      size: 16,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _customerName!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
              if (_creatorName != null) ...[
                const SizedBox(height: 4),
                Text(
                  AppLocalizations.of(context).createdBy(_creatorName!),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Text(
                formatEtb(_sale!.totalAmount),
                style: theme.textTheme.titleLarge?.copyWith(
                      color: isVoided && !isDark ? Colors.red : null,
                    ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: [
                  if (quantityTotal.isNotEmpty)
                    _buildMetricChip(context, 'Items', quantityTotal, Colors.blue, isDark),
                  _buildMetricChip(context, 'COGS', formatEtb(totalCogs), Colors.orange, isDark),
                  _buildMetricChip(context, 'Profit', formatEtb(grossProfit),
                      grossProfit >= 0 ? Colors.green : Colors.red, isDark),
                ],
              ),
              if (isVoided) ...[
                const SizedBox(height: 4),
                Chip(
                  label: const Text('Voided'),
                  backgroundColor: isDark
                      ? Colors.red.shade200
                      : Colors.white,
                  labelStyle: TextStyle(
                    color: isDark ? Colors.red.shade900 : Colors.red,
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
              return ListTile(
                title: Text(item.itemName),
                subtitle: Text(
                  '${item.quantity} ${item.unitSymbol} x ${formatEtb(item.unitPrice)} = ${formatEtb(item.subtotal)}  |  Cost: ${formatEtb(item.cogs)}',
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OutlinedButton.icon(
                onPressed: _sharingPdf ? null : _getInvoice,
                icon: _sharingPdf
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.picture_as_pdf_outlined),
                label: const Text('Get Invoice'),
              ),
              if (!isVoided) ...[
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: _isVoiding ? null : _voidSale,
                  icon: _isVoiding
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : Icon(Icons.cancel, color: isDark ? Colors.red.shade300 : Colors.red),
                  label: const Text('Void Sale'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark
                        ? Colors.red.shade900.withValues(alpha: 0.35)
                        : Colors.red.shade50,
                    foregroundColor: isDark ? Colors.red.shade300 : Colors.red,
                  ),
                ),
              ],
            ],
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
