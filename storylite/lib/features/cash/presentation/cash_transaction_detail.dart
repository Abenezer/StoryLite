import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/database/database.dart';
import '../../../core/services/counterparty_service.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/ref_no_link.dart';
import 'cash_labels.dart';

/// Detail view for one cash ledger row: type, direction, amount, note,
/// customer, date and refNo. Reached by tapping a cash refNo link on the
/// ledger or a customer statement.
class CashTransactionDetailScreen extends StatefulWidget {
  final String cashTransactionId;

  const CashTransactionDetailScreen({
    super.key,
    required this.cashTransactionId,
  });

  @override
  State<CashTransactionDetailScreen> createState() =>
      _CashTransactionDetailScreenState();
}

class _CashTransactionDetailScreenState
    extends State<CashTransactionDetailScreen> {
  CashTransactionData? _row;
  String? _customerName;
  String? _creatorName;

  /// RefNo of the sale this cash row references (SALE-…), when it is a sale
  /// receipt or a sale-void refund reversal.
  String? _referenceSaleRefNo;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final db = context.read<AppDatabase>();
    final row = await (db.select(
      db.cashTransaction,
    )..where((t) => t.id.equals(widget.cashTransactionId))).getSingleOrNull();

    String? customerName;
    String? creatorName;
    String? referenceSaleRefNo;
    if (row != null) {
      if (row.customerId != null) {
        final customer =
            await CounterpartyService(db).getCustomer(row.customerId!);
        customerName = customer?.name;
      }
      if (row.createdBy.isNotEmpty) {
        final creator = await (db.select(db.user)
              ..where((u) => u.id.equals(row.createdBy)))
            .getSingleOrNull();
        creatorName = creator?.name;
      }
      final saleId = row.saleId;
      if (saleId != null) {
        final sale = await (db.select(db.sale)
              ..where((s) => s.id.equals(saleId)))
            .getSingleOrNull();
        referenceSaleRefNo = sale?.refNo;
      }
    }

    if (mounted) {
      setState(() {
        _row = row;
        _customerName = customerName;
        _creatorName = creatorName;
        _referenceSaleRefNo = referenceSaleRefNo;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    final row = _row;
    if (row == null) {
      return const Center(child: Text('Cash transaction not found'));
    }

    final theme = Theme.of(context);
    final isIn = row.direction == 'in';
    final color = isIn ? Colors.green : Colors.red;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  row.refNo,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  formatDateTime(row.createdAt),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(
                      cashDirectionIcon(isIn: isIn),
                      color: color,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${isIn ? 'Money In' : 'Money Out'} · '
                      '${formatEtb(row.amount)}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        _DetailRow(label: 'Type', value: cashTypeLabels[row.type] ?? row.type),
        _DetailRow(label: 'Direction', value: isIn ? 'Money In' : 'Money Out'),
        _DetailRow(label: 'Amount', value: formatEtb(row.amount)),
        if (row.customerId != null)
          _DetailRow(label: 'Customer', value: _customerName ?? '—'),
        if (row.note != null && row.note!.trim().isNotEmpty)
          _DetailRow(label: 'Note', value: row.note!),
        if (_creatorName != null)
          _DetailRow(label: 'Recorded by', value: _creatorName!),
        _DetailRow(label: 'Reference', value: row.refNo),
        if (row.saleId != null && _referenceSaleRefNo != null)
          _DetailRow(
            label: 'Document',
            valueWidget: RefNoLink(
              refNo: _referenceSaleRefNo!,
              onTap: () => context.push('/sales/${row.saleId}'),
            ),
          ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  /// When set, replaces [value] with a tappable widget (e.g. a reference link).
  final Widget? valueWidget;

  const _DetailRow({required this.label, this.value = '', this.valueWidget});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: valueWidget ??
                Text(
                  value,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
          ),
        ],
      ),
    );
  }
}
