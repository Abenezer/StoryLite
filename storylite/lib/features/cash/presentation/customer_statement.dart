import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:storylite/l10n/app_localizations.dart';
import 'package:storylite/core/utils/ui_error.dart';
import '../../../core/database/database.dart';
import '../../../core/services/cash_service.dart';
import '../../../core/services/outbox_service.dart';
import '../../../core/services/session_provider.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/utils/money.dart';
import '../../../core/utils/pdf_document.dart';
import '../../../core/utils/qty_format.dart';
import '../../../core/widgets/ref_no_link.dart';
import '../../sales/application/customer_balance_service.dart';
import '../../sales/application/sale_service.dart';

/// Owner-only credit statement for one customer: every credit sale, void,
/// payment, and manual refund in chronological order with a running balance.
class CustomerStatementScreen extends StatefulWidget {
  final String customerId;

  const CustomerStatementScreen({super.key, required this.customerId});

  @override
  State<CustomerStatementScreen> createState() =>
      _CustomerStatementScreenState();
}

class _CustomerStatementScreenState extends State<CustomerStatementScreen> {
  List<CustomerStatementEntry> _entries = [];
  Map<String, List<SaleItemData>> _saleItems = {};
  final Set<String> _expanded = {};
  String _customerName = '';
  bool _loading = true;
  bool _sharingPdf = false;

  String _kindLabel(AppLocalizations l10n, String kind) {
    switch (kind) {
      case 'credit_sale':
        return l10n.creditSale;
      case 'credit_sale_void':
        return l10n.voided;
      case 'payment':
        return l10n.payment;
      case 'refund':
        return l10n.refund;
      default:
        return kind;
    }
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  int get _balance => _entries.isEmpty ? 0 : _entries.last.runningBalance;

  Future<void> _load() async {
    final db = context.read<AppDatabase>();
    final service = CustomerBalanceService(db);
    final entries = await service.getStatement(widget.customerId);
    final customers = await (db.select(
      db.customer,
    )..where((c) => c.id.equals(widget.customerId))).get();

    // Prefetch line items for credit-sale entries so multi-item sales can
    // expand inline to their items.
    final saleService = SaleService(db, OutboxService(db));
    final saleItems = <String, List<SaleItemData>>{};
    for (final e in entries) {
      if (e.saleId == null || saleItems.containsKey(e.saleId)) continue;
      if (e.kind != 'credit_sale' && e.kind != 'credit_sale_void') continue;
      saleItems[e.saleId!] = await saleService.getSaleItems(e.saleId!);
    }

    if (mounted) {
      setState(() {
        _entries = entries;
        _saleItems = saleItems;
        _customerName = customers.isEmpty ? '' : customers.first.name;
        _loading = false;
      });
    }
  }

  void _openEntry(CustomerStatementEntry e) {
    if (e.kind == 'credit_sale' || e.kind == 'credit_sale_void') {
      if (e.saleId != null) context.push('/sales/${e.saleId}');
    } else if (e.cashTransactionId != null) {
      context.push('/cash/transactions/${e.cashTransactionId}');
    }
  }

  bool _isExpandable(CustomerStatementEntry e) =>
      e.kind == 'credit_sale' &&
      e.saleId != null &&
      (_saleItems[e.saleId]?.length ?? 0) > 1;

  void _toggleExpand(CustomerStatementEntry e) {
    final id = e.saleId;
    if (id == null) return;
    setState(() {
      if (_expanded.contains(id)) {
        _expanded.remove(id);
      } else {
        _expanded.add(id);
      }
    });
  }

  /// Opens the settle-balance sheet pre-filled with the outstanding amount.
  /// The amount is editable so a partial settlement is possible.
  Future<void> _settleBalance() async {
    if (_balance <= 0) return;

    final paid = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      enableDrag: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (sheetContext) => _SettleBalanceSheet(
        customerName: _customerName,
        outstanding: _balance,
      ),
    );
    if (paid == null || paid <= 0) return;
    if (!mounted) return;

    try {
      final db = context.read<AppDatabase>();
      final cashService = CashService(db);
      final session = context.read<SessionProvider>();

      await cashService.bookCashTransaction(
        direction: 'in',
        type: 'customer_payment',
        amount: paid,
        customerId: widget.customerId,
        note: AppLocalizations.of(context).settleBalanceFor(_customerName),
        createdBy: session.userId ?? '',
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context).settledAmount(formatEtb(paid)),
            ),
          ),
        );
        _load();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(localizedErrorMessage(AppLocalizations.of(context), e)),
          ),
        );
      }
    }
  }

  PdfDocument _buildPdfDocument() {
    final l10n = AppLocalizations.of(context);
    return PdfDocument(
      title: l10n.customerStatement,
      headerLines: [
        l10n.customerWithName(_customerName),
        l10n.generatedOnDate(formatDateTime(DateTime.now())),
      ],
      columns: [
        PdfColumn(header: l10n.date, flex: 2.2),
        PdfColumn(header: l10n.entry, flex: 1.6),
        PdfColumn(header: l10n.reference, flex: 2.2),
        PdfColumn(header: l10n.amount, flex: 1.3, align: pdfAlignRight),
        PdfColumn(header: l10n.balance, flex: 1.3, align: pdfAlignRight),
      ],
      rows: [
        for (final e in _entries)
          [
            formatDateTime(e.date),
            _kindLabel(l10n, e.kind),
            e.refNo,
            '${e.signedAmount > 0 ? '+' : ''}${formatEtb(e.signedAmount)}',
            formatEtb(e.runningBalance),
          ],
      ],
      footerLines: [l10n.closingBalance(formatEtb(_balance))],
    );
  }

  Future<void> _sharePdf() async {
    setState(() => _sharingPdf = true);
    try {
      final bytes = await buildPdfBytes(_buildPdfDocument());
      await shareOrSavePdf(
        bytes: bytes,
        filename: 'statement-$_customerName.pdf',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).sharePdfFailed('$e')),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _sharingPdf = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_loading) return const Center(child: CircularProgressIndicator());

    final theme = Theme.of(context);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      _customerName,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(l10n.balance, style: const TextStyle(fontSize: 12)),
                      Text(
                        formatEtb(_balance),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      if (_balance > 0) ...[
                        const SizedBox(height: 4),
                        TextButton.icon(
                          onPressed: _settleBalance,
                          icon: const Icon(Icons.check_circle_outline, size: 16),
                          label: Text(l10n.settleBalance),
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: _sharingPdf ? null : _sharePdf,
              icon: _sharingPdf
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.picture_as_pdf_outlined),
              label: Text(l10n.sharePdf),
            ),
          ),
        ),
        Expanded(
          child: _entries.isEmpty
              ? Center(child: Text(l10n.noCustomerActivity))
              : ListView.builder(
                  itemCount: _entries.length,
                  itemBuilder: (context, index) {
                    final e = _entries[index];
                    final isVoid = e.kind == 'credit_sale_void';
                    final color = e.signedAmount > 0
                        ? (isVoid
                              ? theme.colorScheme.onSurfaceVariant
                              : Colors.orange)
                        : Colors.green;
                    final isExpandable = _isExpandable(e);
                    final expanded = isExpandable &&
                        _expanded.contains(e.saleId);

                    return Column(
                      children: [
                        ListTile(
                          dense: true,
                          leading: Icon(
                            e.kind == 'payment'
                                ? Icons.arrow_downward
                                : (e.kind == 'refund'
                                      ? Icons.arrow_upward
                                      : Icons.receipt_long),
                            size: 20,
                            color: color,
                          ),
                          title: Row(
                            children: [
                              Flexible(
                                child: Text(
                                  _kindLabel(l10n, e.kind),
                                  style: const TextStyle(fontSize: 14),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: RefNoLink(
                                  refNo: e.refNo,
                                  onTap: () => _openEntry(e),
                                ),
                              ),
                              if (isExpandable)
                                Icon(
                                  expanded
                                      ? Icons.expand_less
                                      : Icons.expand_more,
                                  size: 18,
                                  color: theme.colorScheme.primary,
                                ),
                            ],
                          ),
                          subtitle: Text(
                            formatDateTime(e.date),
                            style: theme.textTheme.bodySmall,
                          ),
                          trailing: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${e.signedAmount > 0 ? '+' : ''}'
                                '${formatEtb(e.signedAmount)}',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: color,
                                ),
                              ),
                              Text(
                                formatEtb(e.runningBalance),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                          onTap: isExpandable
                              ? () => _toggleExpand(e)
                              : null,
                        ),
                        if (expanded) _buildSaleItems(e.saleId!),
                      ],
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildSaleItems(String saleId) {
    final theme = Theme.of(context);
    final items = _saleItems[saleId] ?? const [];
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 16, 8),
      child: Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest.withAlpha(70),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            for (final item in items)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.itemName,
                        style: theme.textTheme.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      '${formatQty(item.quantity)} ${item.unitSymbol} × '
                      '${formatEtb(item.unitPrice)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      formatEtb(item.subtotal),
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}


/// Pull-up that pre-fills the customer's outstanding balance and lets it be
/// changed to a partial amount. Returns the settled amount in minor units, or
/// null when dismissed. Enforces zero/negative/over-amount validation.
class _SettleBalanceSheet extends StatefulWidget {
  final String customerName;
  final int outstanding; // minor units

  const _SettleBalanceSheet({
    required this.customerName,
    required this.outstanding,
  });

  @override
  State<_SettleBalanceSheet> createState() => _SettleBalanceSheetState();
}

class _SettleBalanceSheetState extends State<_SettleBalanceSheet> {
  late final TextEditingController _controller;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: fromMinorUnits(widget.outstanding).toStringAsFixed(2),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final amount = double.tryParse(_controller.text.trim());
    if (amount == null || amount <= 0) {
      setState(
        () => _error = AppLocalizations.of(context).amountGreaterThanZero,
      );
      return;
    }
    final minor = toMinorUnits(amount);
    if (minor > widget.outstanding) {
      setState(
        () => _error = AppLocalizations.of(
          context,
        ).cannotSettleMore(formatEtb(widget.outstanding)),
      );
      return;
    }
    Navigator.of(context).pop(minor);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Text(
              l10n.settleBalance,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Center(
            child: Text(
              '${widget.customerName} · ${l10n.outstandingAmount(formatEtb(widget.outstanding))}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _controller,
            autofocus: true,
            textAlign: TextAlign.center,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
            decoration: InputDecoration(
              labelText: l10n.amountEtb,
              prefixIcon: const Icon(Icons.attach_money),
              errorText: _error,
            ),
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _submit,
            icon: const Icon(Icons.check),
            label: Text(l10n.confirmPayment),
          ),
        ],
      ),
    );
  }
}
