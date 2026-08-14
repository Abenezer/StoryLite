import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/database/database.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/utils/money.dart';
import '../../sales/application/customer_balance_service.dart';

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
  String _customerName = '';
  bool _loading = true;

  static const _kindLabels = <String, String>{
    'credit_sale': 'Credit sale',
    'credit_sale_void': 'Voided',
    'payment': 'Payment',
    'refund': 'Refund',
  };

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final db = context.read<AppDatabase>();
    final service = CustomerBalanceService(db);
    final entries = await service.getStatement(widget.customerId);
    final customers = await (db.select(
      db.customer,
    )..where((c) => c.id.equals(widget.customerId))).get();
    if (mounted) {
      setState(() {
        _entries = entries;
        _customerName = customers.isEmpty ? '' : customers.first.name;
        _loading = false;
      });
    }
  }

  String _exportText() {
    final buffer = StringBuffer()
      ..writeln('Credit statement')
      ..writeln('Customer: $_customerName')
      ..writeln()
      ..writeln(
        'Date                  Entry          Reference                '
        'Amount      Balance',
      )
      ..writeln(
        '─────────────────────────────────────────────────────────────',
      );
    for (final e in _entries) {
      final kind = _kindLabels[e.kind] ?? e.kind;
      buffer.writeln(
        '${formatDateTime(e.date).padRight(20)} '
        '${kind.padRight(16)} '
        '${e.refNo.padRight(24)} '
        '${formatEtb(e.signedAmount).padLeft(10)} '
        '${formatEtb(e.runningBalance).padLeft(10)}',
      );
    }
    return buffer.toString();
  }

  void _showExport() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Export statement'),
        content: SingleChildScrollView(child: SelectableText(_exportText())),
        actions: [
          TextButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: _exportText()));
              ScaffoldMessenger.of(dialogContext).showSnackBar(
                const SnackBar(
                  content: Text('Statement copied to clipboard'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            child: const Text('Copy'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    final balance = _entries.isEmpty ? 0 : _entries.last.runningBalance;
    final theme = Theme.of(context);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _customerName,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text('Balance', style: TextStyle(fontSize: 12)),
                      Text(
                        formatEtb(balance),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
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
              onPressed: _showExport,
              icon: const Icon(Icons.ios_share),
              label: const Text('Export as text'),
            ),
          ),
        ),
        Expanded(
          child: _entries.isEmpty
              ? const Center(child: Text('No activity for this customer'))
              : ListView.builder(
                  itemCount: _entries.length,
                  itemBuilder: (context, index) {
                    final e = _entries[index];
                    final isVoid = e.kind == 'credit_sale_void';
                    final color = e.signedAmount > 0
                        ? (isVoid
                              ? Theme.of(context).colorScheme.onSurfaceVariant
                              : Colors.orange)
                        : Colors.green;
                    return ListTile(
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
                      title: Text(
                        '${_kindLabels[e.kind] ?? e.kind} · ${e.refNo}',
                        style: const TextStyle(fontSize: 14),
                      ),
                      subtitle: Text(
                        formatDateTime(e.date),
                        style: theme.textTheme.bodySmall,
                      ),
                      trailing: Text(
                        '${e.signedAmount > 0 ? '+' : ''}'
                        '${formatEtb(e.signedAmount)}',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: color,
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
