import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:storylite/l10n/app_localizations.dart';
import '../../../core/database/database.dart';
import '../../../core/services/cash_service.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/ref_no_link.dart';
import 'cash_labels.dart';

/// Owner-only cash ledger: every booked movement, newest first, with a derived
/// drawer balance header. No balance is ever stored (ADR-0011).
class CashLedgerScreen extends StatefulWidget {
  const CashLedgerScreen({super.key});

  @override
  State<CashLedgerScreen> createState() => _CashLedgerScreenState();
}

class _CashLedgerScreenState extends State<CashLedgerScreen> {
  List<CashTransactionData> _rows = [];
  int _drawerBalance = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final db = context.read<AppDatabase>();
    final cashService = CashService(db);
    final rows = await cashService.getLedger();
    final balance = await cashService.getDrawerBalance();
    if (mounted) {
      setState(() {
        _rows = rows;
        _drawerBalance = balance;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_loading) return const Center(child: CircularProgressIndicator());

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
                    l10n.cashBalance,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    formatEtb(_drawerBalance),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: _rows.isEmpty
              ? Center(child: Text(l10n.noCashMovementsYet))
              : ListView.builder(
                  itemCount: _rows.length,
                  itemBuilder: (context, index) {
                    final row = _rows[index];
                    final isIn = row.direction == 'in';
                    final color = isIn ? Colors.green : Colors.red;
                    return ListTile(
                      leading: Icon(
                        cashDirectionIcon(isIn: isIn),
                        color: color,
                      ),
                      title: Text(cashTypeLabel(l10n, row.type)),
                      subtitle: Row(
                        children: [
                          Text(
                            formatDateTime(row.createdAt),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(width: 8),
                          RefNoLink(
                            refNo: row.refNo,
                            onTap: () =>
                                context.push('/cash/transactions/${row.id}'),
                          ),
                        ],
                      ),
                      trailing: Text(
                        '${isIn ? '+' : '-'} ${formatEtb(row.amount)}',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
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
