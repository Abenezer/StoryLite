import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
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
        const SnackBar(content: Text('Enter a valid counted amount')),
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
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Count saved')));
        _amountController.clear();
        _load();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  String _differenceText(CashCountData count) {
    final diff = count.difference;
    if (diff == 0) return 'Balanced';
    final over = diff > 0;
    return '${over ? 'Surplus' : 'Short'} ${formatEtb(diff.abs())}';
  }

  @override
  Widget build(BuildContext context) {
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
                Text('Expected cash', style: theme.textTheme.labelLarge),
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
                      ? 'From the store\'s first movement'
                      : 'Since the last count '
                            '(${formatDateTime(_sinceDate!)})\nExpected = money in '
                            'minus money out in that window.',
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
          decoration: const InputDecoration(
            labelText: 'Cash physically counted (ETB)',
            prefixIcon: Icon(Icons.payments_outlined),
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Text(
              'Difference: ',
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
          label: const Text('Save Count'),
        ),
        const SizedBox(height: 24),
        Text('Past counts', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        if (_counts.isEmpty)
          const Text('No counts yet')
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
                'Expected ${formatEtb(count.expectedCash)}  ·  '
                'Counted ${formatEtb(count.actualCash)}',
                style: theme.textTheme.bodySmall,
              ),
              trailing: Text(
                _differenceText(count),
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
