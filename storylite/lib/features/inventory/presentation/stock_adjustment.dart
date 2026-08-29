import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/database/database.dart';
import '../../../core/services/outbox_service.dart';
import '../../../core/services/session_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/utils/ui_error.dart';
import '../../items/application/item_service.dart';
import '../application/stock_service.dart';

/// Localizes the machine `StockMovement.type` values for the history list.
String movementTypeLabel(AppLocalizations l10n, String type) {
  switch (type) {
    case 'receiving':
      return l10n.movementReceiving;
    case 'sale':
      return l10n.movementSale;
    case 'sale_void':
      return l10n.movementSaleVoid;
    case 'adjustment':
      return l10n.movementAdjustment;
    default:
      return type;
  }
}

class StockAdjustmentScreen extends StatefulWidget {
  final String itemId;

  const StockAdjustmentScreen({super.key, required this.itemId});

  @override
  State<StockAdjustmentScreen> createState() => _StockAdjustmentScreenState();
}

class _StockAdjustmentScreenState extends State<StockAdjustmentScreen> {
  final _quantityController = TextEditingController();
  final _reasonController = TextEditingController();
  ItemData? _item;
  double _quantityOnHand = 0;
  List<StockMovementData> _movements = [];
  bool _loading = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final db = context.read<AppDatabase>();
    final itemService = ItemService(db);
    final outboxService = OutboxService(db);
    final stockService = StockService(db, outboxService);

    final item = await itemService.getItem(widget.itemId);
    final quantityOnHand = await stockService.getQuantityOnHand(
      widget.itemId,
    );
    final movements = await stockService.getMovements(widget.itemId);

    if (mounted) {
      setState(() {
        _item = item;
        _quantityOnHand = quantityOnHand;
        _movements = movements;
        _loading = false;
      });
    }
  }

  Future<void> _submit() async {
    final qtyText = _quantityController.text.trim();
    if (qtyText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).enterQuantityChange)),
      );
      return;
    }

    final qty = double.tryParse(qtyText);
    if (qty == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).enterValidNumber)),
      );
      return;
    }

    final reason = _reasonController.text.trim();
    if (reason.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).enterReason)),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final db = context.read<AppDatabase>();
      final outboxService = OutboxService(db);
      final stockService = StockService(db, outboxService);
      final session = context.read<SessionProvider>();

      await stockService.adjustStock(
        createdBy: session.userId ?? '',
        itemId: widget.itemId,
        quantityChange: qty,
        reason: reason,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).stockAdjusted)),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(localizedErrorMessage(AppLocalizations.of(context), e))),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    final l10n = AppLocalizations.of(context);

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
                  _item?.name ?? '',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.currentStockCount('$_quantityOnHand'),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _quantityController,
          decoration: InputDecoration(
            labelText: l10n.quantityChange,
            hintText: l10n.quantityChangeHint,
          ),
          keyboardType: const TextInputType.numberWithOptions(
            decimal: true,
            signed: true,
          ),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _reasonController,
          decoration: InputDecoration(
            labelText: l10n.reason,
            hintText: l10n.reasonHint,
          ),
          maxLines: 2,
        ),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: _isSubmitting ? null : _submit,
          child: _isSubmitting
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.adjustStock),
        ),
        const SizedBox(height: 24),
        Text(
          l10n.movementHistory,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        if (_movements.isEmpty)
          Text(l10n.noMovementsYet)
        else
          ..._movements.map((m) {
            final sign = m.quantityChange >= 0 ? '+' : '';
            final color = m.quantityChange >= 0 ? Colors.green : Colors.red;

            return ListTile(
              dense: true,
              leading: Icon(
                m.quantityChange >= 0
                    ? Icons.arrow_upward
                    : Icons.arrow_downward,
                color: color,
              ),
              title: Text(
                  '$sign${m.quantityChange} (${movementTypeLabel(l10n, m.type)})'),
              subtitle: Text(m.createdAt.toString().substring(0, 16)),
            );
          }),
      ],
    );
  }
}
