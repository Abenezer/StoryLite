import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:storylite/l10n/app_localizations.dart';
import 'package:storylite/core/utils/ui_error.dart';
import '../../../core/database/database.dart';
import '../../../core/services/counterparty_service.dart';
import '../../../core/services/outbox_service.dart';
import '../../../core/services/session_provider.dart';
import '../../../core/utils/breakpoints.dart';
import '../../../core/utils/money.dart';
import '../../../core/utils/quantity.dart';
import '../../../core/widgets/counterparty_field.dart';
import '../../../core/widgets/side_panel.dart';
import '../../items/application/item_service.dart';
import '../application/sale_service.dart';

/// Point-of-sale style sale entry for StoryLite.
///
/// Items are added directly from an inline quantity stepper (no dialogs).
/// A sticky cart bar opens a draggable checkout sheet for review and payment.
class CreateSaleScreen extends StatefulWidget {
  const CreateSaleScreen({super.key});

  @override
  State<CreateSaleScreen> createState() => _CreateSaleScreenState();
}

class _CreateSaleScreenState extends State<CreateSaleScreen> {
  final _cart = _CartController();
  final ValueNotifier<bool> _submitting = ValueNotifier(false);
  final ValueNotifier<String> _paymentMethod = ValueNotifier('cash');
  final TextEditingController _customerController = TextEditingController();
  List<ItemWithStock> _allItems = [];
  List<ItemWithStock> _frequent = [];
  bool _loading = true;
  String _search = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _cart.dispose();
    _submitting.dispose();
    _paymentMethod.dispose();
    _customerController.dispose();
    super.dispose();
  }

  Future<List<String>> _searchCustomers(String query) async {
    if (!mounted) return const [];
    final db = context.read<AppDatabase>();
    final results = await CounterpartyService(db).searchCustomers(query);
    return results.map((c) => c.name).toList();
  }

  Future<void> _load() async {
    _cart.clear();
    setState(() => _loading = true);
    final db = context.read<AppDatabase>();
    final itemService = ItemService(db);

    final results = await Future.wait([
      itemService.getItemsWithStock(),
      itemService.getFrequentlySoldItems(),
    ]);

    if (!mounted) return;
    setState(() {
      _allItems = results[0];
      _frequent = results[1];
      _loading = false;
    });
  }

  List<ItemWithStock> get _visibleItems {
    final q = _search.trim().toLowerCase();
    if (q.isEmpty) return _allItems;
    return _allItems.where((p) {
      return p.item.name.toLowerCase().contains(q);
    }).toList();
  }

  ItemWithStock? _itemById(String itemId) {
    for (final p in _allItems) {
      if (p.item.id == itemId) return p;
    }
    return null;
  }

  int _unitPriceOf(ItemWithStock item) =>
      _cart.unitPriceOf(item.item.id, item.item.sellingPrice);

  int _lineTotal(ItemWithStock item) =>
      _cart.quantityOf(item.item.id) * _unitPriceOf(item);

  int _grandTotal() {
    int total = 0;
    for (final id in _cart.itemIds) {
      final item = _itemById(id);
      if (item != null) total += _lineTotal(item);
    }
    return total;
  }

  String _unitBreakdown() {
    return formatUnitQuantities([
      for (final id in _cart.itemIds)
        if (_itemById(id) case final item? when _cart.quantityOf(id) > 0)
          (item.unitSymbol, _cart.quantityOf(id).toDouble()),
    ]);
  }

  bool _canIncrement(ItemWithStock item) {
    final onHand = item.quantityOnHand;
    if (onHand <= 0) return false;
    return _cart.quantityOf(item.item.id) < onHand;
  }

  void _increment(ItemWithStock item) {
    if (_canIncrement(item)) _cart.add(item.item.id);
  }

  void _decrement(ItemWithStock item) {
    _cart.decrement(item.item.id);
  }

  Future<void> _submitSale({required bool stayOnScreen}) async {
    final items = <SaleItemInput>[];
    for (final id in _cart.itemIds) {
      final item = _itemById(id);
      if (item == null) continue;
      final qty = _cart.quantityOf(id).toDouble();
      if (qty <= 0) continue;
      final override = _cart.overridePriceOf(id);
      items.add(SaleItemInput(
        itemId: id,
        quantity: qty,
        overrideUnitPrice: override > 0 ? override : null,
      ));
    }

    if (items.isEmpty) return;

    final customer = _customerController.text.trim();
    if (_paymentMethod.value == 'credit' && customer.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                AppLocalizations.of(context).chooseCustomerForCreditSale)),
      );
      return;
    }

    _submitting.value = true;
    final session = context.read<SessionProvider>();
    try {
      final db = context.read<AppDatabase>();
      final outboxService = OutboxService(db);
      final saleService = SaleService(db, outboxService);

      final result = await saleService.createSale(
        createdBy: session.userId ?? '',
        items: items,
        customer: customer,
        paymentMethod: _paymentMethod.value,
      );

      if (!mounted) return;
      final message = result.expiredItemNames.isEmpty
          ? AppLocalizations.of(context).saleCompleted
          : AppLocalizations.of(context)
              .saleCompletedExpiredWarning(result.expiredItemNames.join(', '));

      if (stayOnScreen) {
        // Desktop panel flow: reset the cart for the next sale and reload
        // stock so on-hand figures stay accurate.
        _cart.clear();
        _paymentMethod.value = 'cash';
        _customerController.clear();
        _submitting.value = false;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
        _load();
      } else {
        _cart.clear();
        if (!mounted) return;
        Navigator.of(context).pop(); // close checkout sheet
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        _submitting.value = false;
        if (!stayOnScreen) Navigator.of(context).pop(); // close checkout sheet
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(localizedErrorMessage(AppLocalizations.of(context), e))),
        );
      }
    }
  }

  void _openCheckout() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      enableDrag: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      showDragHandle: true,
      builder: (sheetContext) {
        return _CheckoutSheet(
          cart: _cart,
          itemById: _itemById,
          lineTotal: _lineTotal,
          grandTotal: _grandTotal,
          submitting: _submitting,
          onIncrement: _increment,
          onDecrement: _decrement,
          onEditQuantity: _openQuantityEntry,
          onComplete: () => _submitSale(stayOnScreen: false),
          customerController: _customerController,
          searchCustomers: _searchCustomers,
          paymentMethod: _paymentMethod,
        );
      },
    );
  }

  /// Inline qty commit from the desktop cart panel. Returns the canonical
  /// field text: invalid input reverts, over-stock clamps to on-hand.
  String _panelQuantityCommit(ItemWithStock item, String raw) {
    final parsed = int.tryParse(raw.trim());
    if (parsed == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).enterValidQuantity)),
      );
      return '${_cart.quantityOf(item.item.id)}';
    }
    if (parsed <= 0) {
      _cart.remove(item.item.id);
      return '0';
    }
    var qty = parsed;
    if (qty > item.quantityOnHand) {
      qty = item.quantityOnHand.floor();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).onlyCountInStock(
              item.quantityOnHand.toInt(), item.unitSymbol)),
        ),
      );
    }
    if (qty <= 0) {
      _cart.remove(item.item.id);
      return '0';
    }
    _cart.setQuantity(item.item.id, qty);
    return '$qty';
  }

  /// Inline price commit from the desktop cart panel. Clearing the field (or
  /// entering 0, or the list price itself) reverts the line to the list price.
  String _panelPriceCommit(ItemWithStock item, String raw) {
    final text = raw.trim();
    final listPrice = item.item.sellingPrice;
    if (text.isEmpty) {
      _cart.setOverridePrice(item.item.id, 0);
      return _priceDisplay(listPrice);
    }
    final parsed = double.tryParse(text);
    if (parsed == null || parsed < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).enterValidPrice)),
      );
      return _priceDisplay(_cart.unitPriceOf(item.item.id, listPrice));
    }
    final minor = toMinorUnits(parsed);
    if (minor <= 0 || minor == listPrice) {
      _cart.setOverridePrice(item.item.id, 0);
      return _priceDisplay(listPrice);
    }
    _cart.setOverridePrice(item.item.id, minor);
    return _priceDisplay(minor);
  }

  /// Focused numeric entry: bottom sheet on narrow screens, centered dialog
  /// on desktop where sheets feel out of place.
  Future<T?> _showFocusedEntry<T>({required WidgetBuilder builder}) {
    final wide = MediaQuery.sizeOf(context).width >= kDesktopBreakpoint;
    if (wide) {
      return showDialog<T>(
        context: context,
        builder: (dialogContext) => Dialog(child: builder(dialogContext)),
      );
    }
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      enableDrag: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      showDragHandle: true,
      builder: builder,
    );
  }

  /// Opens a focused numeric sheet to set an exact quantity (and price, if the
  /// item allows it). Opened by tapping the middle quantity number.
  void _openQuantityEntry(ItemWithStock item) {
    final already = _cart.quantityOf(item.item.id);
    final override = _cart.overridePriceOf(item.item.id);
    _showFocusedEntry(
      builder: (entryContext) {
        return _QuantitySheet(
          item: item,
          initialQuantity: already,
          initialPrice: override,
          onConfirm: (qty) {
            _cart.setQuantity(item.item.id, qty);
            Navigator.of(entryContext).pop();
          },
          onConfirmPrice: (price) {
            _cart.setOverridePrice(item.item.id, price);
          },
        );
      },
    );
  }

  /// Focused price-only sheet for items that allow a price override. It sets
  /// the per-line unit price and ensures the item is in the cart.
  void _openPriceEntry(ItemWithStock item) {
    final override = _cart.overridePriceOf(item.item.id);
    _showFocusedEntry(
      builder: (entryContext) {
        return _PriceSheet(
          item: item,
          initialPrice: override > 0 ? override : item.item.sellingPrice,
          initialQuantity: _cart.quantityOf(item.item.id),
          onConfirm: (price) {
            _cart.setOverridePrice(item.item.id, price);
            if (_cart.quantityOf(item.item.id) <= 0 && item.quantityOnHand > 0) {
              _cart.setQuantity(item.item.id, 1);
            }
            Navigator.of(entryContext).pop();
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= kDesktopBreakpoint;
    return ListenableBuilder(
      listenable: _cart,
      builder: (context, _) {
        if (wide) {
          return Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    _buildSearchBar(),
                    Expanded(child: _buildBody()),
                  ],
                ),
              ),
              SidePanel(
                child: _SaleCartPanel(
                  cart: _cart,
                  itemById: _itemById,
                  lineTotal: _lineTotal,
                  grandTotal: _grandTotal,
                  submitting: _submitting,
                  paymentMethod: _paymentMethod,
                  customerController: _customerController,
                  searchCustomers: _searchCustomers,
                  onIncrement: _increment,
                  onDecrement: _decrement,
                  onQuantityCommit: _panelQuantityCommit,
                  onPriceCommit: _panelPriceCommit,
                  onRemove: (item) => _cart.remove(item.item.id),
                  onComplete: () => _submitSale(stayOnScreen: true),
                ),
              ),
            ],
          );
        }

        final cartHasItems = _cart.isNotEmpty;
        return Column(
          children: [
            _buildSearchBar(),
            Expanded(child: _buildBody()),
            if (cartHasItems)
              _StickyCartBar(
                cartItemCount: _cart.itemIds.length,
                unitBreakdown: _unitBreakdown(),
                total: _grandTotal(),
                onTap: _openCheckout,
              ),
          ],
        );
      },
    );
  }

  Widget _buildSearchBar() {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: TextField(
        onChanged: (v) => setState(() => _search = v),
        decoration: InputDecoration(
          hintText: l10n.searchItemHint,
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _search.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () => setState(() => _search = ''),
                )
              : null,
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) return const Center(child: CircularProgressIndicator());

    final l10n = AppLocalizations.of(context);
    final visible = _visibleItems;
    final searching = _search.trim().isNotEmpty;

    return CustomScrollView(
      slivers: [
        if (!searching && _frequent.isNotEmpty)
          SliverToBoxAdapter(child: _buildFrequentSection()),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Text(
              searching ? l10n.searchResults(visible.length) : l10n.allItems,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ),
        if (visible.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Center(child: Text(l10n.noItemsFound)),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.only(bottom: 16),
            sliver: SliverList.builder(
              itemCount: visible.length,
              itemBuilder: (context, index) =>
                  RepaintBoundary(child: _buildItemRow(visible[index])),
            ),
          ),
      ],
    );
  }

  Widget _buildFrequentSection() {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Text(
            l10n.frequentlySold,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        SizedBox(
          height: 190,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _frequent.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
                final item = _frequent[index];
                return RepaintBoundary(
                  child: _ItemCard(
                    item: item,
                    qty: _cart.quantityOf(item.item.id),
                    overridePrice: _cart.overridePriceOf(item.item.id),
                  canIncrement: _canIncrement(item),
                  onIncrement: () => _increment(item),
                  onDecrement: () => _decrement(item),
                  onEdit: () => _openQuantityEntry(item),
                  onEditPrice: () => _openPriceEntry(item),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildItemRow(ItemWithStock item) {
    final wide = MediaQuery.sizeOf(context).width >= kDesktopBreakpoint;
    return wide ? _buildWideItemRow(item) : _buildMobileItemRow(item);
  }

  /// Desktop item row: single-line ListTile with the price/qty controls in the
  /// trailing slot, where there is room to breathe.
  Widget _buildWideItemRow(ItemWithStock item) {
    final p = item.item;
    final l10n = AppLocalizations.of(context);
    final qty = _cart.quantityOf(p.id);
    final outOfStock = item.quantityOnHand <= 0;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: CircleAvatar(
        backgroundColor: outOfStock
            ? Theme.of(context).brightness == Brightness.dark
                ? Colors.grey.shade800
                : Colors.grey.shade200
            : Theme.of(context).colorScheme.primaryContainer,
        child: Icon(
          outOfStock ? Icons.block : Icons.inventory_2_outlined,
          color: outOfStock ? Colors.grey : null,
        ),
      ),
      title: Text(
        p.name,
        style: TextStyle(
          color: outOfStock
              ? Theme.of(context).colorScheme.onSurfaceVariant
              : null,
        ),
      ),
      subtitle: Text(
        l10n.stockCountPrice(item.quantityOnHand.toInt(), item.unitSymbol,
            formatEtb(p.sellingPrice)),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: _PriceEditAndStepper(
        item: item,
        qty: qty,
        overridePrice: _cart.overridePriceOf(p.id),
        canIncrement: _canIncrement(item) || qty > 0,
        onIncrement: () => _increment(item),
        onDecrement: () => _decrement(item),
        onEditQty: () => _openQuantityEntry(item),
        onEditPrice: () => _openPriceEntry(item),
      ),
      onTap:
          qty == 0 && item.quantityOnHand > 0 ? () => _increment(item) : null,
    );
  }

  /// Mobile item row: two lines so the name stays readable. The first line
  /// carries the title with the item description as a subtitle; the second
  /// line carries the price/count editing controls beside the stock info.
  Widget _buildMobileItemRow(ItemWithStock item) {
    final p = item.item;
    final l10n = AppLocalizations.of(context);
    final qty = _cart.quantityOf(p.id);
    final outOfStock = item.quantityOnHand <= 0;
    final theme = Theme.of(context);
    final description = p.description;

    return InkWell(
      onTap:
          qty == 0 && item.quantityOnHand > 0 ? () => _increment(item) : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: outOfStock
                      ? theme.brightness == Brightness.dark
                          ? Colors.grey.shade800
                          : Colors.grey.shade200
                      : theme.colorScheme.primaryContainer,
                  child: Icon(
                    outOfStock ? Icons.block : Icons.inventory_2_outlined,
                    color: outOfStock ? Colors.grey : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: outOfStock
                              ? theme.colorScheme.onSurfaceVariant
                              : null,
                        ),
                      ),
                      if (description != null && description.isNotEmpty)
                        Text(
                          description,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.stockCountPrice(item.quantityOnHand.toInt(),
                        item.unitSymbol, formatEtb(p.sellingPrice)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                _PriceEditAndStepper(
                  item: item,
                  qty: qty,
                  overridePrice: _cart.overridePriceOf(p.id),
                  canIncrement: _canIncrement(item) || qty > 0,
                  onIncrement: () => _increment(item),
                  onDecrement: () => _decrement(item),
                  onEditQty: () => _openQuantityEntry(item),
                  onEditPrice: () => _openPriceEntry(item),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Holds the in-progress cart and notifies listeners (main screen + checkout
/// sheet) of changes so totals update in real time across the sheet boundary.
class _CartController extends ChangeNotifier {
  final Map<String, int> _quantities = {};
  final Map<String, int> _overrides = {}; // itemId -> override unit price (minor units)

  bool get isNotEmpty => _quantities.isNotEmpty;
  int get itemCount => _quantities.values.fold(0, (sum, q) => sum + q);
  List<String> get itemIds => _quantities.keys.toList(growable: false);

  int quantityOf(String itemId) => _quantities[itemId] ?? 0;

  /// Override unit price for the line, or 0 if none was set.
  int overridePriceOf(String itemId) => _overrides[itemId] ?? 0;

  /// The unit price a sale line should use: override if set, else item price.
  int unitPriceOf(String itemId, int sellingPrice) =>
      overridePriceOf(itemId) > 0 ? overridePriceOf(itemId) : sellingPrice;

  void setOverridePrice(String itemId, int price) {
    if (price <= 0) {
      _overrides.remove(itemId);
    } else {
      _overrides[itemId] = price;
    }
    notifyListeners();
  }

  void add(String itemId) {
    _quantities[itemId] = (_quantities[itemId] ?? 0) + 1;
    notifyListeners();
  }

  /// Sets an exact quantity (e.g. from manual numeric entry). Zero removes it.
  void setQuantity(String itemId, int qty) {
    if (qty <= 0) {
      _quantities.remove(itemId);
      _overrides.remove(itemId);
    } else {
      _quantities[itemId] = qty;
    }
    notifyListeners();
  }

  void decrement(String itemId) {
    final current = _quantities[itemId];
    if (current == null) return;
    if (current <= 1) {
      _quantities.remove(itemId);
      _overrides.remove(itemId);
    } else {
      _quantities[itemId] = current - 1;
    }
    notifyListeners();
  }

  void remove(String itemId) {
    final changed = _quantities.remove(itemId) != null ||
        _overrides.remove(itemId) != null;
    if (changed) notifyListeners();
  }

  void clear() {
    _quantities.clear();
    _overrides.clear();
    notifyListeners();
  }
}

/// Focused numeric sheet to set an exact sale quantity (and, for items that
/// allow it, a per-line unit price). Opened by tapping the middle number or the
/// price.
class _QuantitySheet extends StatefulWidget {
  final ItemWithStock item;
  final int initialQuantity;
  final int initialPrice; // unit price override already staged (0 = none)
  final ValueChanged<int> onConfirm;
  final ValueChanged<int> onConfirmPrice;

  const _QuantitySheet({
    required this.item,
    required this.initialQuantity,
    required this.initialPrice,
    required this.onConfirm,
    required this.onConfirmPrice,
  });

  @override
  State<_QuantitySheet> createState() => _QuantitySheetState();
}

class _QuantitySheetState extends State<_QuantitySheet> {
  late final TextEditingController _controller;
  late final TextEditingController _priceController;

  bool get _canOverride => widget.item.item.allowPriceOverride;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.initialQuantity > 0 ? '${widget.initialQuantity}' : '',
    );
    final defaultPrice =
        widget.initialPrice > 0 ? widget.initialPrice : widget.item.item.sellingPrice;
    _priceController = TextEditingController(
      text: fromMinorUnits(defaultPrice)
          .toStringAsFixed(2)
          .replaceFirst(RegExp(r'\.?0+$'), ''),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _submit() {
    final parsed = int.tryParse(_controller.text.trim());
    if (parsed == null || parsed <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).enterValidQuantity)),
      );
      return;
    }
    widget.onConfirm(parsed);
    if (_canOverride) {
      final price = double.tryParse(_priceController.text.trim());
      if (price == null || price < 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).enterValidPrice)),
        );
        return;
      }
      final override = toMinorUnits(price);
      // Only stage an override if it differs from the item's list price.
      widget.onConfirmPrice(override == widget.item.item.sellingPrice ? 0 : override);
    }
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
              widget.item.item.name,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Center(
            child: Text(
              l10n.stockCountPrice(
                  widget.item.quantityOnHand.toInt(), widget.item.unitSymbol,
                  formatEtb(widget.item.item.sellingPrice)),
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
            keyboardType: TextInputType.number,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
            decoration: InputDecoration(
              labelText: l10n.quantityWithUnit(widget.item.unitSymbol),
              suffix: Text(widget.item.unitSymbol),
            ),
            onSubmitted: (_) => _submit(),
          ),
          if (_canOverride) ...[
            const SizedBox(height: 16),
            TextField(
              controller: _priceController,
              textAlign: TextAlign.center,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              decoration: InputDecoration(
                labelText: l10n.unitPriceEtb,
                prefixIcon: const Icon(Icons.attach_money),
              ),
              onSubmitted: (_) => _submit(),
            ),
          ],
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _submit,
            icon: const Icon(Icons.check),
            label: Text(l10n.set),
          ),
        ],
      ),
    );
  }
}

/// Focused price-only sheet for items that allow a price override.
class _PriceSheet extends StatefulWidget {
  final ItemWithStock item;
  final int initialPrice;
  final int initialQuantity;
  final ValueChanged<int> onConfirm;

  const _PriceSheet({
    required this.item,
    required this.initialPrice,
    required this.initialQuantity,
    required this.onConfirm,
  });

  @override
  State<_PriceSheet> createState() => _PriceSheetState();
}

class _PriceSheetState extends State<_PriceSheet> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: fromMinorUnits(widget.initialPrice)
          .toStringAsFixed(2)
          .replaceFirst(RegExp(r'\.?0+$'), ''),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final price = double.tryParse(_controller.text.trim());
    if (price == null || price < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).enterValidPrice)),
      );
      return;
    }
    widget.onConfirm(toMinorUnits(price));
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
              widget.item.item.name,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Center(
            child: Text(
              l10n.listPrice(formatEtb(widget.item.item.sellingPrice)),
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
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
            decoration: InputDecoration(
              labelText: l10n.unitPriceEtb,
              prefixIcon: const Icon(Icons.attach_money),
            ),
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _submit,
            icon: const Icon(Icons.check),
            label: Text(l10n.setPrice),
          ),
        ],
      ),
    );
  }
}

/// Inline quantity stepper: shows `[+]` when absent, `[-] qty [+]` when present.
/// Tapping the middle number opens a manual entry sheet via [onEdit].
class _QtyStepper extends StatelessWidget {
  final int qty;
  final bool canIncrement;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onEdit;
  final String unit;

  const _QtyStepper({
    required this.qty,
    required this.canIncrement,
    required this.onIncrement,
    required this.onDecrement,
    required this.onEdit,
    this.unit = '',
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (qty <= 0) {
      return FilledButton(
        onPressed: canIncrement ? onIncrement : null,
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: EdgeInsets.zero,
          shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(8))),
        ),
        child: const Icon(Icons.add),
      );
    }

    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _SquareButton(
            icon: Icons.remove,
            onPressed: onDecrement,
          ),
          InkWell(
            onTap: onEdit,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              constraints: const BoxConstraints(minWidth: 44, minHeight: 48),
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                unit.isEmpty ? '$qty' : '$qty $unit',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onPrimaryContainer,
                ),
              ),
            ),
          ),
          _SquareButton(
            icon: Icons.add,
            onPressed: canIncrement ? onIncrement : null,
          ),
        ],
      ),
    );
  }
}

class _SquareButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;

  const _SquareButton({required this.icon, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 44,
      height: 48,
      child: IconButton(
        icon: Icon(icon),
        onPressed: onPressed,
        color: Theme.of(context).colorScheme.onPrimaryContainer,
      ),
    );
  }
}

/// Frequently-sold item card shown in the horizontal quick-add strip.
class _ItemCard extends StatelessWidget {
  final ItemWithStock item;
  final int qty;
  final int overridePrice;
  final bool canIncrement;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onEdit;
  final VoidCallback onEditPrice;

  const _ItemCard({
    required this.item,
    required this.qty,
    required this.overridePrice,
    required this.canIncrement,
    required this.onIncrement,
    required this.onDecrement,
    required this.onEdit,
    required this.onEditPrice,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final canOverride = item.item.allowPriceOverride;
    final displayPrice = overridePrice > 0 ? overridePrice : item.item.sellingPrice;
    return Container(
      width: 170,
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.item.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall,
          ),
          const Spacer(),
          Text(
            l10n.stockCount(item.quantityOnHand.toInt(), item.unitSymbol),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          canOverride
              ? InkWell(
                  onTap: onEditPrice,
                  borderRadius: BorderRadius.circular(6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        formatEtb(displayPrice),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(Icons.edit, size: 14,
                          color: theme.colorScheme.primary),
                    ],
                  ),
                )
              : Text(
                  formatEtb(displayPrice),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
          const SizedBox(height: 8),
          _QtyStepper(
            qty: qty,
            canIncrement: canIncrement || qty > 0,
            onIncrement: onIncrement,
            onDecrement: onDecrement,
            onEdit: onEdit,
          ),
        ],
      ),
    );
  }
}

/// Trailing controls for an item row: optional price-edit button (shown when
/// the item allows price override) followed by the quantity stepper.
class _PriceEditAndStepper extends StatelessWidget {
  final ItemWithStock item;
  final int qty;
  final int overridePrice;
  final bool canIncrement;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onEditQty;
  final VoidCallback onEditPrice;

  const _PriceEditAndStepper({
    required this.item,
    required this.qty,
    required this.overridePrice,
    required this.canIncrement,
    required this.onIncrement,
    required this.onDecrement,
    required this.onEditQty,
    required this.onEditPrice,
  });

  @override
  Widget build(BuildContext context) {
    if (!item.item.allowPriceOverride) {
      return _QtyStepper(
        qty: qty,
        canIncrement: canIncrement,
        onIncrement: onIncrement,
        onDecrement: onDecrement,
        onEdit: onEditQty,
      );
    }

    final theme = Theme.of(context);
    final displayPrice = overridePrice > 0 ? overridePrice : item.item.sellingPrice;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: onEditPrice,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border.all(color: theme.colorScheme.outlineVariant),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  formatEtb(displayPrice),
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 2),
                Icon(Icons.edit, size: 14, color: theme.colorScheme.primary),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        _QtyStepper(
          qty: qty,
          canIncrement: canIncrement,
          onIncrement: onIncrement,
          onDecrement: onDecrement,
          onEdit: onEditQty,
        ),
      ],
    );
  }
}

/// Sticky bottom bar shown when the cart has at least one item. Reads like the
/// receiving bar: "2 Items · 3 kg, 4 pcs" — distinct items plus the
/// unit-grouped quantity breakdown.
class _StickyCartBar extends StatelessWidget {
  final int cartItemCount;
  final String unitBreakdown;
  final int total;
  final VoidCallback onTap;

  const _StickyCartBar({
    required this.cartItemCount,
    required this.unitBreakdown,
    required this.total,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      top: false,
      child: Material(
        elevation: 8,
        color: theme.colorScheme.primary,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${l10n.itemCount(cartItemCount)}'
                        '${unitBreakdown.isEmpty ? '' : ' · $unitBreakdown'}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onPrimary.withValues(alpha: 0.9),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        formatEtb(total),
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: theme.colorScheme.onPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.onPrimary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check_circle, size: 18, color: theme.colorScheme.primary),
                      const SizedBox(width: 6),
                      Text(
                        l10n.completeSale,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Draggable checkout bottom sheet: cart review, summary, future-ready area,
/// and the Complete Sale action.
class _CheckoutSheet extends StatelessWidget {
  final _CartController cart;
  final ItemWithStock? Function(String) itemById;
  final int Function(ItemWithStock) lineTotal;
  final int Function() grandTotal;
  final ValueListenable<bool> submitting;
  final ValueChanged<ItemWithStock> onIncrement;
  final ValueChanged<ItemWithStock> onDecrement;
  final ValueChanged<ItemWithStock> onEditQuantity;
  final VoidCallback onComplete;
  final TextEditingController customerController;
  final Future<List<String>> Function(String query) searchCustomers;
  final ValueNotifier<String> paymentMethod;

  const _CheckoutSheet({
    required this.cart,
    required this.itemById,
    required this.lineTotal,
    required this.grandTotal,
    required this.submitting,
    required this.onIncrement,
    required this.onDecrement,
    required this.onEditQuantity,
    required this.onComplete,
    required this.customerController,
    required this.searchCustomers,
    required this.paymentMethod,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return FractionallySizedBox(
      heightFactor: 0.9,
      child: ListenableBuilder(
        listenable: Listenable.merge([cart, customerController, paymentMethod]),
        builder: (context, _) {
          final ids = cart.itemIds;
          final grandTotalValue = grandTotal();
          final method = paymentMethod.value;
          final creditWithoutCustomer =
              method == 'credit' && customerController.text.trim().isEmpty;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: Text(
                  l10n.reviewSale,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  children: [
                    if (ids.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: Center(child: Text(l10n.cartEmpty)),
                      )
                    else
                      for (final id in ids) _buildCartLine(context, id),
                    const SizedBox(height: 16),
                    _SaleSummary(
                      cartItemCount: ids.length,
                      total: grandTotalValue,
                    ),
                    _AdditionalOptions(
                      customerController: customerController,
                      searchCustomers: searchCustomers,
                      paymentMethod: method,
                      onPaymentMethodChanged: (selected) =>
                          paymentMethod.value = selected,
                    ),
                  ],
                ),
              ),
              ValueListenableBuilder<bool>(
                valueListenable: submitting,
                builder: (context, isSubmitting, _) {
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                    child: ElevatedButton.icon(
                      onPressed: isSubmitting ||
                              ids.isEmpty ||
                              creditWithoutCustomer
                          ? null
                          : onComplete,
                      icon: isSubmitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child:
                                  CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.point_of_sale),
                      label: Text(
                        isSubmitting
                            ? l10n.completing
                            : '${l10n.completeSale} (${formatEtb(grandTotalValue)})',
                      ),
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCartLine(BuildContext context, String itemId) {
    final item = itemById(itemId);
    if (item == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final qty = cart.quantityOf(itemId);
    final total = lineTotal(item);
    final unitPrice =
        cart.unitPriceOf(item.item.id, item.item.sellingPrice);
    final overridden = cart.overridePriceOf(itemId) > 0;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
      title: Text(item.item.name),
      subtitle: Text(
        '${formatEtb(unitPrice)} ${l10n.each}'
        '${overridden ? ' ${l10n.priceOverride}' : ''}'
        '  |  ${l10n.total} ${formatEtb(total)}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      leading: _QtyStepper(
        qty: qty,
        unit: item.unitSymbol,
        canIncrement:
            cart.quantityOf(itemId) < item.quantityOnHand,
        onIncrement: () => onIncrement(item),
        onDecrement: () => onDecrement(item),
        onEdit: () => onEditQuantity(item),
      ),
      trailing: IconButton(
        icon: const Icon(Icons.delete_outline),
        color: Theme.of(context).brightness == Brightness.dark
            ? Colors.red.shade300
            : Colors.red.shade400,
        onPressed: () => cart.remove(itemId),
      ),
    );
  }
}

class _SaleSummary extends StatelessWidget {
  final int cartItemCount;
  final int total;

  const _SaleSummary({
    required this.cartItemCount,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _SummaryRow(label: l10n.items, value: '$cartItemCount'),
            const SizedBox(height: 8),
            const Divider(height: 1),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.total,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  formatEtb(total),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    );
  }
}

/// Checkout extras: payment method (cash | credit), customer lookup, and a
/// note of future options. A credit sale requires a customer.
class _AdditionalOptions extends StatelessWidget {
  final TextEditingController customerController;
  final Future<List<String>> Function(String query) searchCustomers;
  final String paymentMethod;
  final ValueChanged<String> onPaymentMethodChanged;

  const _AdditionalOptions({
    required this.customerController,
    required this.searchCustomers,
    required this.paymentMethod,
    required this.onPaymentMethodChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final isCredit = paymentMethod == 'credit';
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.additionalOptions,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: [
              ButtonSegment(
                value: 'cash',
                label: Text(l10n.cash),
                icon: Icon(Icons.payments_outlined),
              ),
              ButtonSegment(
                value: 'credit',
                label: Text(l10n.credit),
                icon: Icon(Icons.receipt_long_outlined),
              ),
            ],
            selected: {paymentMethod},
            onSelectionChanged: (selection) =>
                onPaymentMethodChanged(selection.first),
            showSelectedIcon: false,
          ),
          const SizedBox(height: 12),
          CounterpartyField(
            controller: customerController,
            labelText:
                isCredit ? l10n.customerRequired : l10n.customerOptional,
            prefixIcon: Icons.person_outline,
            loadSuggestions: searchCustomers,
            errorText: isCredit && customerController.text.trim().isEmpty
                ? l10n.pickCustomerForCredit
                : null,
          ),
          const SizedBox(height: 12),
          Text(
            isCredit ? l10n.creditBalanceNote : l10n.discountAndNotesSoon,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// Bare Birr figure for an inline price field (no currency prefix).
String _priceDisplay(int minor) =>
    fromMinorUnits(minor).toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');

/// Desktop right-panel checkout: cart lines with inline quantity and price
/// editing, the sale summary, payment options, and the Complete Sale action —
/// the whole flow in one place, no bottom sheet.
class _SaleCartPanel extends StatelessWidget {
  final _CartController cart;
  final ItemWithStock? Function(String) itemById;
  final int Function(ItemWithStock) lineTotal;
  final int Function() grandTotal;
  final ValueListenable<bool> submitting;
  final ValueNotifier<String> paymentMethod;
  final TextEditingController customerController;
  final Future<List<String>> Function(String query) searchCustomers;
  final ValueChanged<ItemWithStock> onIncrement;
  final ValueChanged<ItemWithStock> onDecrement;
  final String Function(ItemWithStock, String) onQuantityCommit;
  final String Function(ItemWithStock, String) onPriceCommit;
  final ValueChanged<ItemWithStock> onRemove;
  final VoidCallback onComplete;

  const _SaleCartPanel({
    required this.cart,
    required this.itemById,
    required this.lineTotal,
    required this.grandTotal,
    required this.submitting,
    required this.paymentMethod,
    required this.customerController,
    required this.searchCustomers,
    required this.onIncrement,
    required this.onDecrement,
    required this.onQuantityCommit,
    required this.onPriceCommit,
    required this.onRemove,
    required this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([cart, customerController, paymentMethod]),
      builder: (context, _) {
        final ids = cart.itemIds;
        final grandTotalValue = grandTotal();
        final method = paymentMethod.value;
        final creditWithoutCustomer =
            method == 'credit' && customerController.text.trim().isEmpty;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                children: [
                  Text(
                    l10n.cart,
                    style: theme.textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  Text(
                    l10n.itemCount(ids.length),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ids.isEmpty
                  ? const _EmptyCartPanel()
                  : ListView(
                      children: [
                        for (final id in ids)
                          if (itemById(id) case final item?)
                            _PanelSaleLine(
                              key: ValueKey(id),
                              item: item,
                              qty: cart.quantityOf(id),
                              unitPrice:
                                  cart.unitPriceOf(id, item.item.sellingPrice),
                              overridden: cart.overridePriceOf(id) > 0,
                              lineTotal: lineTotal(item),
                              canIncrement:
                                  cart.quantityOf(id) < item.quantityOnHand,
                              onIncrement: () => onIncrement(item),
                              onDecrement: () => onDecrement(item),
                              onQuantityCommit: (raw) =>
                                  onQuantityCommit(item, raw),
                              onPriceCommit: (raw) => onPriceCommit(item, raw),
                              onRemove: () => onRemove(item),
                            ),
                        const SizedBox(height: 8),
                        _SaleSummary(
                          cartItemCount: ids.length,
                          total: grandTotalValue,
                        ),
                        _AdditionalOptions(
                          customerController: customerController,
                          searchCustomers: searchCustomers,
                          paymentMethod: method,
                          onPaymentMethodChanged: (selected) =>
                              paymentMethod.value = selected,
                        ),
                      ],
                    ),
            ),
            ValueListenableBuilder<bool>(
              valueListenable: submitting,
              builder: (context, isSubmitting, _) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  child: ElevatedButton.icon(
                    onPressed: isSubmitting ||
                            ids.isEmpty ||
                            creditWithoutCustomer
                        ? null
                        : onComplete,
                    icon: isSubmitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child:
                                CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.point_of_sale),
                    label: Text(
                      isSubmitting
                          ? l10n.completing
                          : '${l10n.completeSale} (${formatEtb(grandTotalValue)})',
                    ),
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}

/// Empty state of the desktop cart panel.
class _EmptyCartPanel extends StatelessWidget {
  const _EmptyCartPanel();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.shopping_cart_outlined,
              size: 48, color: theme.colorScheme.outline),
          const SizedBox(height: 12),
          Text(l10n.cartIsEmpty, style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            l10n.tapItemsToAdd,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// One cart line in the desktop panel: name, inline qty stepper + field,
/// inline price field (when the item allows overrides), and the line total.
class _PanelSaleLine extends StatelessWidget {
  final ItemWithStock item;
  final int qty;
  final int unitPrice;
  final bool overridden;
  final int lineTotal;
  final bool canIncrement;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final String Function(String raw) onQuantityCommit;
  final String Function(String raw) onPriceCommit;
  final VoidCallback onRemove;

  const _PanelSaleLine({
    super.key,
    required this.item,
    required this.qty,
    required this.unitPrice,
    required this.overridden,
    required this.lineTotal,
    required this.canIncrement,
    required this.onIncrement,
    required this.onDecrement,
    required this.onQuantityCommit,
    required this.onPriceCommit,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final canOverride = item.item.allowPriceOverride;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  item.item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, size: 20),
                color: theme.brightness == Brightness.dark
                    ? Colors.red.shade300
                    : Colors.red.shade400,
                tooltip: l10n.remove,
                onPressed: onRemove,
              ),
            ],
          ),
          Row(
            children: [
              PanelIconButton(icon: Icons.remove, onPressed: onDecrement),
              const SizedBox(width: 4),
              PanelNumberField(
                fieldKey: Key('panel-qty-${item.item.id}'),
                value: '$qty',
                onCommit: onQuantityCommit,
                width: 56,
              ),
              const SizedBox(width: 4),
              PanelIconButton(
                icon: Icons.add,
                onPressed: canIncrement ? onIncrement : null,
              ),
              const SizedBox(width: 6),
              Text(
                item.unitSymbol,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const Spacer(),
              Text(
                formatEtb(lineTotal),
                style: theme.textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              if (canOverride) ...[
                PanelNumberField(
                  fieldKey: Key('panel-price-${item.item.id}'),
                  value: _priceDisplay(unitPrice),
                  onCommit: onPriceCommit,
                  width: 100,
                  decimal: true,
                ),
              ] else ...[
                Text(
                  formatEtb(unitPrice),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(width: 6),
              Text(
                '/ ${item.unitSymbol}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              if (overridden) ...[
                const SizedBox(width: 8),
                Text(
                  formatEtb(item.item.sellingPrice),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
