import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/database/database.dart';
import '../../../core/services/cash_service.dart';
import '../../../core/services/counterparty_service.dart';
import '../../../core/services/session_provider.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/counterparty_field.dart';
import 'cash_labels.dart';

/// Manual cash-transaction booking (ADR-0011). Operators and owners record
/// money moving in or out of the drawer: a customer settling a credit, an
/// expense, an owner deposit/withdrawal, a manual refund to a customer, or
/// other. Sale receipts and sale-void reversals are booked automatically and
/// never appear here.
class BookCashTransactionScreen extends StatefulWidget {
  const BookCashTransactionScreen({super.key});

  @override
  State<BookCashTransactionScreen> createState() =>
      _BookCashTransactionScreenState();
}

class _BookCashTransactionScreenState extends State<BookCashTransactionScreen> {
  String _direction = 'in';
  String _type = 'customer_payment';
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  final _customerController = TextEditingController();
  bool _isSubmitting = false;

  static const _inTypes = <String>[
    'customer_payment',
    'owner_deposit',
    'other',
  ];
  static const _outTypes = <String>[
    'expense',
    'owner_withdrawal',
    'refund',
    'other',
  ];

  List<String> get _types => _direction == 'in' ? _inTypes : _outTypes;

  bool get _needsCustomer =>
      _type == 'customer_payment' || (_type == 'refund' && _direction == 'out');

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    _customerController.dispose();
    super.dispose();
  }

  void _setDirection(String direction) {
    setState(() {
      _direction = direction;
      _type = (direction == 'in' ? _inTypes : _outTypes).first;
    });
  }

  Future<List<String>> _searchCustomers(String query) async {
    if (!mounted) return const [];
    final db = context.read<AppDatabase>();
    final results = await CounterpartyService(db).searchCustomers(query);
    return results.map((c) => c.name).toList();
  }

  Future<void> _submit() async {
    final amount = double.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Enter a valid amount')));
      return;
    }

    final customerName = _customerController.text.trim();
    if (_needsCustomer && customerName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pick a customer for this movement')),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final db = context.read<AppDatabase>();
      final cashService = CashService(db);
      final counterparties = CounterpartyService(db);
      final session = context.read<SessionProvider>();

      final customer = customerName.isEmpty
          ? null
          : await counterparties.resolveOrCreateCustomer(
              customerName,
              createdBy: session.userId ?? '',
            );

      await cashService.bookCashTransaction(
        direction: _direction,
        type: _type,
        amount: toMinorUnits(amount),
        customerId: customer?.id,
        note: _noteController.text.trim().isEmpty
            ? null
            : _noteController.text.trim(),
        createdBy: session.userId ?? '',
      );

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Movement recorded')));
        context.pop();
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isIn = _direction == 'in';

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(
              value: 'in',
              label: Text('Money In'),
              icon: Icon(Icons.south_west),
            ),
            ButtonSegment(
              value: 'out',
              label: Text('Money Out'),
              icon: Icon(Icons.north_east),
            ),
          ],
          selected: {_direction},
          onSelectionChanged: (selection) => _setDirection(selection.first),
          showSelectedIcon: false,
        ),
        const SizedBox(height: 20),
        DropdownButtonFormField<String>(
          initialValue: _type,
          decoration: const InputDecoration(
            labelText: 'Type',
            prefixIcon: Icon(Icons.category_outlined),
          ),
          items: [
            for (final type in _types)
              DropdownMenuItem(value: type, child: Text(cashTypeLabels[type]!)),
          ],
          onChanged: (value) {
            if (value != null) setState(() => _type = value);
          },
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _amountController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Amount (ETB)',
            prefixIcon: Icon(Icons.attach_money),
          ),
        ),
        if (_needsCustomer) ...[
          const SizedBox(height: 16),
          CounterpartyField(
            controller: _customerController,
            labelText: 'Customer',
            prefixIcon: Icons.person_outline,
            loadSuggestions: _searchCustomers,
          ),
        ],
        const SizedBox(height: 16),
        TextFormField(
          controller: _noteController,
          decoration: const InputDecoration(
            labelText: 'Note (optional)',
            prefixIcon: Icon(Icons.notes),
          ),
          maxLines: 2,
        ),
        const SizedBox(height: 24),
        ElevatedButton.icon(
          onPressed: _isSubmitting ? null : _submit,
          icon: _isSubmitting
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Icon(cashDirectionIcon(isIn: isIn)),
          label: Text(isIn ? 'Record Money In' : 'Record Money Out'),
        ),
        const SizedBox(height: 16),
        Text(
          'Every movement updates the cash ledger and the cash balance. '
          'Credit payments and manual refunds also adjust the customer\'s '
          'outstanding balance.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
