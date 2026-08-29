import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:storylite/l10n/app_localizations.dart';
import 'package:storylite/core/utils/ui_error.dart';
import '../../../core/database/database.dart';
import '../../../core/services/cash_count_service.dart';
import '../../../core/services/cash_service.dart';
import '../../../core/services/session_provider.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/utils/money.dart';

/// Owner-only drawer reconciliation (ADR-0011): shows what the ledger says the
/// drawer should hold, records the physically counted cash, and stores an
/// immutable expected/actual/difference snapshot. A count never changes the
/// ledger — it only reports against it.
class CashReconcileScreen extends StatefulWidget {
  const CashReconcileScreen({super.key});

  @override
  State<CashReconcileScreen> createState() => _CashReconcileScreenState();
}

class _CashReconcileScreenState extends State<CashReconcileScreen> {
  final _amountController = TextEditingController();
  List<CashCountData> _counts = [];
  int _expectedCash = 0;
  DateTime? _sinceDate;
  bool _loading = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final db = context.read<AppDatabase>();
    final countsService = CashCountService(db);
    final cashService = CashService(db);

    final counts = await countsService.getCounts();
    final previous = counts.isNotEmpty ? counts.first : null;
    final expected = await cashService.ledgerNet(from: previous?.countDate);
    final since = previous?.countDate;

    if (mounted) {
      setState(() {
        _counts = counts;
        _expectedCash = expected;
        _sinceDate = since;
        _loading = false;
      });
    }
  }

  Future<void> _submit() async {
    final actual = double.tryParse(_amountController.text.trim());
    if (actual == null || actual < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).enterValidCountedAmount),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final db = context.read<AppDatabase>();
      final countsService = CashCountService(db);
      final session = context.read<SessionProvider>();

      await countsService.createCashCount(
        actualCash: toMinorUnits(actual),
        countedBy: session.userId ?? '',
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).countSaved)),
        );
        _amountController.clear();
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
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  String _differenceText(AppLocalizations l10n, CashCountData count) {
    final diff = count.difference;
    if (diff == 0) return l10n.balanced;
    final over = diff > 0;
    return over
        ? l10n.surplusAmount(formatEtb(diff.abs()))
        : l10n.shortAmount(formatEtb(diff.abs()));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_loading) return const Center(child: CircularProgressIndicator());

    final theme = Theme.of(context);
    final difference =
        toMinorUnits(double.tryParse(_amountController.text.trim()) ?? 0) -
        _expectedCash;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.expectedCash, style: theme.textTheme.labelLarge),
                const SizedBox(height: 4),
                Text(
                  formatEtb(_expectedCash),
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _sinceDate == null
                      ? l10n.fromFirstMovement
                      : l10n.sinceLastCountDescription(
                          formatDateTime(_sinceDate!),
                        ),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _amountController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: l10n.cashAvailableEtb,
            prefixIcon: const Icon(Icons.payments_outlined),
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Text(
              l10n.differenceLabel,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              formatEtb(difference),
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: difference == 0
                    ? theme.colorScheme.primary
                    : (difference > 0 ? Colors.green : Colors.red),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: _isSubmitting ? null : _submit,
          icon: _isSubmitting
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.how_to_reg),
          label: Text(l10n.saveCount),
        ),
        const SizedBox(height: 24),
        Text(l10n.pastCounts, style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        if (_counts.isEmpty)
          Text(l10n.noCountsYet)
        else
          ..._counts.map((count) {
            final diffColor = count.difference == 0
                ? null
                : (count.difference > 0 ? Colors.green : Colors.red);
            return ListTile(
              dense: true,
              leading: Icon(
                Icons.fact_check_outlined,
                color: diffColor ?? theme.colorScheme.primary,
              ),
              title: Text(
                '${formatDateTime(count.countDate)}  ·  ${count.refNo}',
                style: theme.textTheme.bodySmall,
              ),
              subtitle: Text(
                l10n.expectedCounted(
                  formatEtb(count.expectedCash),
                  formatEtb(count.actualCash),
                ),
                style: theme.textTheme.bodySmall,
              ),
              trailing: Text(
                _differenceText(l10n, count),
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: diffColor,
                ),
              ),
            );
          }),
      ],
    );
  }
}
