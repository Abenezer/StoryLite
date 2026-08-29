import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:storylite/l10n/app_localizations.dart';
import '../../../core/database/database.dart';
import '../../../core/utils/money.dart';
import '../../sales/application/customer_balance_service.dart';

/// Owner-only list of customers with their derived credit balances. Balances
/// are always computed from credit sales, payments, and manual refunds — never
/// stored (ADR-0011).
class CustomerBalancesScreen extends StatefulWidget {
  const CustomerBalancesScreen({super.key});

  @override
  State<CustomerBalancesScreen> createState() => _CustomerBalancesScreenState();
}

class _CustomerBalancesScreenState extends State<CustomerBalancesScreen> {
  List<CustomerBalance> _balances = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final db = context.read<AppDatabase>();
    final balances = await CustomerBalanceService(db).getBalances();
    if (mounted) {
      setState(() {
        _balances = balances..sort((a, b) => b.balance.compareTo(a.balance));
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_loading) return const Center(child: CircularProgressIndicator());

    return _balances.isEmpty
        ? Center(child: Text(l10n.noCustomersYet))
        : ListView.builder(
            itemCount: _balances.length,
            itemBuilder: (context, index) {
              final item = _balances[index];
              final isDark = Theme.of(context).brightness == Brightness.dark;
              final color = item.balance > 0
                  ? (isDark ? Colors.orange.shade300 : Colors.orange.shade800)
                  : (isDark ? Colors.green.shade300 : Colors.green.shade700);
              return ListTile(
                title: Text(item.customerName),
                subtitle: Text(
                  item.balance > 0
                      ? l10n.owesAmount(formatEtb(item.balance))
                      : item.balance == 0
                      ? l10n.noOutstandingBalance
                      : l10n.prepaidAmount(formatEtb(-item.balance)),
                ),
                trailing: Text(
                  formatEtb(item.balance),
                  style: TextStyle(fontWeight: FontWeight.bold, color: color),
                ),
                onTap: () => context.push('/cash/statement/${item.customerId}'),
              );
            },
          );
  }
}
