import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/database/database.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/utils/ui_error.dart';
import '../application/stock_count_service.dart';

/// Step 2 of the stock count: the blind count. Only item name and unit are
/// shown — the captured system snapshot stays hidden so the person counting
/// records what is physically there, not what the system claims.
class StockCountEnterScreen extends StatefulWidget {
  final String stockCountId;

  const StockCountEnterScreen({super.key, required this.stockCountId});

  @override
  State<StockCountEnterScreen> createState() => _StockCountEnterScreenState();
}

class _StockCountEnterScreenState extends State<StockCountEnterScreen> {
  List<StockCountItemView> _items = [];
  final Map<String, TextEditingController> _controllers = {};
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    final db = context.read<AppDatabase>();
    final items = await StockCountService(
      db,
    ).getCountItems(widget.stockCountId);
    if (mounted) {
      setState(() {
        _items = items;
        _loading = false;
      });
    }
  }

  Future<void> _continueToReview() async {
    setState(() => _saving = true);
    try {
      final db = context.read<AppDatabase>();
      final countsService = StockCountService(db);

      for (final item in _items) {
        final text = (_controllers[item.item.id]?.text ?? '').trim();
        final counted = double.tryParse(text) ?? 0;
        await countsService.recordCountedQty(
          stockCountItemId: item.item.id,
          countedQty: counted,
        );
      }

      if (mounted) {
        context.pushReplacement('/stock/count/review/${widget.stockCountId}');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(localizedErrorMessage(AppLocalizations.of(context), e)),
          ),
        );
      }
    }
  }

  /// Increments/decrements a row's counted quantity by one whole unit,
  /// clamped at zero. Manual typing writes to the same controller, so both
  /// paths keep the single source of truth.
  void _step(TextEditingController controller, int delta) {
    final current = double.tryParse(controller.text.trim()) ?? 0;
    final next = (current + delta).clamp(0, double.infinity);
    controller.text = next == next.roundToDouble()
        ? next.toInt().toString()
        : next.toString();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    final l10n = AppLocalizations.of(context);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Text(
            l10n.countShelfDescription,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _items.length,
            itemBuilder: (context, index) {
              final item = _items[index];
              final controller = _controllers.putIfAbsent(
                item.item.id,
                () => TextEditingController(),
              );
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    _StepButton(
                      icon: Icons.remove,
                      onPressed: () => _step(controller, -1),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextFormField(
                        controller: controller,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: item.itemName,
                          helperText: l10n.countedQuantity(item.unitSymbol),
                          suffixText: item.unitSymbol,
                          prefixIcon:
                              const Icon(Icons.inventory_2_outlined),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _StepButton(
                      icon: Icons.add,
                      onPressed: () => _step(controller, 1),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton.icon(
              onPressed: _saving ? null : _continueToReview,
              icon: _saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.visibility),
              label: Text(l10n.reviewDifferences),
            ),
          ),
        ),
      ],
    );
  }
}

/// A 48px square +/- button beside each blind-count field.
class _StepButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;

  const _StepButton({required this.icon, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 48,
      height: 48,
      child: IconButton.filledTonal(
        onPressed: onPressed,
        icon: Icon(icon, size: 20),
        color: theme.colorScheme.primary,
      ),
    );
  }
}
