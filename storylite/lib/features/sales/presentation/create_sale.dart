import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/database/database.dart';
import '../../../core/services/counterparty_service.dart';
import '../../../core/services/outbox_service.dart';
import '../../../core/services/session_provider.dart';
import '../../../core/utils/money.dart';
import '../../../core/utils/quantity.dart';
import '../../../core/widgets/counterparty_field.dart';
import '../../products/application/product_service.dart';
import '../application/sale_service.dart';

/// Point-of-sale style sale entry for StoryLite.
///
/// Products are added directly from an inline quantity stepper (no dialogs).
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
  List<ProductWithStock> _allProducts = [];
  List<ProductWithStock> _frequent = [];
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
    final db = context.read<AppDatabase>();
    final results = await CounterpartyService(db).searchCustomers(query);
    return results.map((c) => c.name).toList();
  }

  Future<void> _load() async {
    _cart.clear();
    setState(() => _loading = true);
    final db = context.read<AppDatabase>();
    final productService = ProductService(db);

    final results = await Future.wait([
      productService.getProductsWithStock(),
      productService.getFrequentlySoldProducts(),
    ]);

    if (!mounted) return;
    setState(() {
      _allProducts = results[0];
      _frequent = results[1];
      _loading = false;
    });
  }

  List<ProductWithStock> get _visibleProducts {
    final q = _search.trim().toLowerCase();
    if (q.isEmpty) return _allProducts;
    return _allProducts.where((p) {
      return p.product.name.toLowerCase().contains(q);
    }).toList();
  }

  ProductWithStock? _productById(String productId) {
    for (final p in _allProducts) {
      if (p.product.id == productId) return p;
    }
    return null;
  }

  int _unitPriceOf(ProductWithStock item) =>
      _cart.unitPriceOf(item.product.id, item.product.sellingPrice);

  int _lineTotal(ProductWithStock item) =>
      _cart.quantityOf(item.product.id) * _unitPriceOf(item);

  int _grandTotal() {
    int total = 0;
    for (final id in _cart.productIds) {
      final item = _productById(id);
      if (item != null) total += _lineTotal(item);
    }
    return total;
  }

  String _unitBreakdown() {
    return formatUnitQuantities([
      for (final id in _cart.productIds)
        if (_productById(id) case final item? when _cart.quantityOf(id) > 0)
          (item.unitSymbol, _cart.quantityOf(id).toDouble()),
    ]);
  }

  bool _canIncrement(ProductWithStock item) {
    final onHand = item.quantityOnHand;
    if (onHand <= 0) return false;
    return _cart.quantityOf(item.product.id) < onHand;
  }

  void _increment(ProductWithStock item) {
    if (_canIncrement(item)) _cart.add(item.product.id);
  }

  void _decrement(ProductWithStock item) {
    _cart.decrement(item.product.id);
  }

  Future<void> _completeSale() async {
    final items = <SaleItemInput>[];
    for (final id in _cart.productIds) {
      final item = _productById(id);
      if (item == null) continue;
      final qty = _cart.quantityOf(id).toDouble();
      if (qty <= 0) continue;
      final override = _cart.overridePriceOf(id);
      items.add(SaleItemInput(
        productId: id,
        quantity: qty,
        overrideUnitPrice: override > 0 ? override : null,
      ));
    }

    if (items.isEmpty) return;

    final customer = _customerController.text.trim();
    if (_paymentMethod.value == 'credit' && customer.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Choose a customer for a credit sale')),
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

      _cart.clear();
      if (!mounted) return;
      Navigator.of(context).pop(); // close checkout sheet
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result.expiredProductNames.isEmpty
                ? 'Sale completed'
                : 'Sale completed. Warning: sold expired stock of '
                    '${result.expiredProductNames.join(', ')}',
          ),
        ),
      );
      context.pop();
    } catch (e) {
      if (mounted) {
        _submitting.value = false;
        Navigator.of(context).pop(); // close checkout sheet
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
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
          productById: _productById,
          lineTotal: _lineTotal,
          grandTotal: _grandTotal,
          submitting: _submitting,
          onIncrement: _increment,
          onDecrement: _decrement,
          onEditQuantity: _openQuantityEntry,
          onComplete: _completeSale,
          customerController: _customerController,
          searchCustomers: _searchCustomers,
          paymentMethod: _paymentMethod,
        );
      },
    );
  }

  /// Opens a focused numeric sheet to set an exact quantity (and price, if the
  /// product allows it). Opened by tapping the middle quantity number.
  void _openQuantityEntry(ProductWithStock item) {
    final already = _cart.quantityOf(item.product.id);
    final override = _cart.overridePriceOf(item.product.id);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      enableDrag: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      showDragHandle: true,
      builder: (sheetContext) {
        return _QuantitySheet(
          item: item,
          initialQuantity: already,
          initialPrice: override,
          onConfirm: (qty) {
            _cart.setQuantity(item.product.id, qty);
            Navigator.of(sheetContext).pop();
          },
          onConfirmPrice: (price) {
            _cart.setOverridePrice(item.product.id, price);
          },
        );
      },
    );
  }

  /// Focused price-only sheet for products that allow a price override. It sets
  /// the per-line unit price and ensures the product is in the cart.
  void _openPriceEntry(ProductWithStock item) {
    final override = _cart.overridePriceOf(item.product.id);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      enableDrag: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      showDragHandle: true,
      builder: (sheetContext) {
        return _PriceSheet(
          item: item,
          initialPrice: override > 0 ? override : item.product.sellingPrice,
          initialQuantity: _cart.quantityOf(item.product.id),
          onConfirm: (price) {
            _cart.setOverridePrice(item.product.id, price);
            if (_cart.quantityOf(item.product.id) <= 0 && item.quantityOnHand > 0) {
              _cart.setQuantity(item.product.id, 1);
            }
            Navigator.of(sheetContext).pop();
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _cart,
      builder: (context, _) {
        final cartHasItems = _cart.isNotEmpty;
        return Column(
          children: [
            _buildSearchBar(),
            Expanded(child: _buildBody()),
            if (cartHasItems)
              _StickyCartBar(
                productCount: _cart.productIds.length,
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
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: TextField(
        onChanged: (v) => setState(() => _search = v),
        decoration: InputDecoration(
          hintText: 'Search product name or code (SKU)',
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

    final visible = _visibleProducts;
    final searching = _search.trim().isNotEmpty;

    return CustomScrollView(
      slivers: [
        if (!searching && _frequent.isNotEmpty)
          SliverToBoxAdapter(child: _buildFrequentSection()),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Text(
              searching ? 'Search results (${visible.length})' : 'All Products',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ),
        if (visible.isEmpty)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: Text('No products found')),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.only(bottom: 16),
            sliver: SliverList.builder(
              itemCount: visible.length,
              itemBuilder: (context, index) =>
                  RepaintBoundary(child: _buildProductRow(visible[index])),
            ),
          ),
      ],
    );
  }

  Widget _buildFrequentSection() {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Text(
            'Frequently Sold',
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
                child: _ProductCard(
                  item: item,
                  qty: _cart.quantityOf(item.product.id),
                  overridePrice: _cart.overridePriceOf(item.product.id),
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

  Widget _buildProductRow(ProductWithStock item) {
    final p = item.product;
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
        'Stock: ${item.quantityOnHand.toInt()} ${item.unitSymbol}'
        '   ${formatEtb(p.sellingPrice)}',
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
}

/// Holds the in-progress cart and notifies listeners (main screen + checkout
/// sheet) of changes so totals update in real time across the sheet boundary.
class _CartController extends ChangeNotifier {
  final Map<String, int> _quantities = {};
  final Map<String, int> _overrides = {}; // productId -> override unit price (minor units)

  bool get isNotEmpty => _quantities.isNotEmpty;
  int get itemCount => _quantities.values.fold(0, (sum, q) => sum + q);
  List<String> get productIds => _quantities.keys.toList(growable: false);

  int quantityOf(String productId) => _quantities[productId] ?? 0;

  /// Override unit price for the line, or 0 if none was set.
  int overridePriceOf(String productId) => _overrides[productId] ?? 0;

  /// The unit price a sale line should use: override if set, else product price.
  int unitPriceOf(String productId, int sellingPrice) =>
      overridePriceOf(productId) > 0 ? overridePriceOf(productId) : sellingPrice;

  void setOverridePrice(String productId, int price) {
    if (price <= 0) {
      _overrides.remove(productId);
    } else {
      _overrides[productId] = price;
    }
    notifyListeners();
  }

  void add(String productId) {
    _quantities[productId] = (_quantities[productId] ?? 0) + 1;
    notifyListeners();
  }

  /// Sets an exact quantity (e.g. from manual numeric entry). Zero removes it.
  void setQuantity(String productId, int qty) {
    if (qty <= 0) {
      _quantities.remove(productId);
      _overrides.remove(productId);
    } else {
      _quantities[productId] = qty;
    }
    notifyListeners();
  }

  void decrement(String productId) {
    final current = _quantities[productId];
    if (current == null) return;
    if (current <= 1) {
      _quantities.remove(productId);
      _overrides.remove(productId);
    } else {
      _quantities[productId] = current - 1;
    }
    notifyListeners();
  }

  void remove(String productId) {
    final changed = _quantities.remove(productId) != null ||
        _overrides.remove(productId) != null;
    if (changed) notifyListeners();
  }

  void clear() {
    _quantities.clear();
    _overrides.clear();
    notifyListeners();
  }
}

/// Focused numeric sheet to set an exact sale quantity (and, for products that
/// allow it, a per-line unit price). Opened by tapping the middle number or the
/// price.
class _QuantitySheet extends StatefulWidget {
  final ProductWithStock item;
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

  bool get _canOverride => widget.item.product.allowPriceOverride;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.initialQuantity > 0 ? '${widget.initialQuantity}' : '',
    );
    final defaultPrice =
        widget.initialPrice > 0 ? widget.initialPrice : widget.item.product.sellingPrice;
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
        const SnackBar(content: Text('Enter a valid quantity')),
      );
      return;
    }
    widget.onConfirm(parsed);
    if (_canOverride) {
      final price = double.tryParse(_priceController.text.trim());
      if (price == null || price < 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Enter a valid price')),
        );
        return;
      }
      final override = toMinorUnits(price);
      // Only stage an override if it differs from the product's list price.
      widget.onConfirmPrice(override == widget.item.product.sellingPrice ? 0 : override);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
              widget.item.product.name,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Center(
            child: Text(
              'Stock: ${widget.item.quantityOnHand.toInt()} ${widget.item.unitSymbol}   '
              '${formatEtb(widget.item.product.sellingPrice)}',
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
              labelText: 'Quantity (${widget.item.unitSymbol})',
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
              decoration: const InputDecoration(
                labelText: 'Unit Price (ETB)',
                prefixIcon: Icon(Icons.attach_money),
              ),
              onSubmitted: (_) => _submit(),
            ),
          ],
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _submit,
            icon: const Icon(Icons.check),
            label: const Text('Set'),
          ),
        ],
      ),
    );
  }
}

/// Focused price-only sheet for products that allow a price override.
class _PriceSheet extends StatefulWidget {
  final ProductWithStock item;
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
        const SnackBar(content: Text('Enter a valid price')),
      );
      return;
    }
    widget.onConfirm(toMinorUnits(price));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
              widget.item.product.name,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Center(
            child: Text(
              'List price: ${formatEtb(widget.item.product.sellingPrice)}',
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
            decoration: const InputDecoration(
              labelText: 'Unit Price (ETB)',
              prefixIcon: Icon(Icons.attach_money),
            ),
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _submit,
            icon: const Icon(Icons.check),
            label: const Text('Set Price'),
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

/// Frequently-sold product card shown in the horizontal quick-add strip.
class _ProductCard extends StatelessWidget {
  final ProductWithStock item;
  final int qty;
  final int overridePrice;
  final bool canIncrement;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onEdit;
  final VoidCallback onEditPrice;

  const _ProductCard({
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
    final canOverride = item.product.allowPriceOverride;
    final displayPrice = overridePrice > 0 ? overridePrice : item.product.sellingPrice;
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
            item.product.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall,
          ),
          const Spacer(),
          Text(
            'Stock: ${item.quantityOnHand.toInt()} ${item.unitSymbol}',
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

/// Trailing controls for a product row: optional price-edit button (shown when
/// the product allows price override) followed by the quantity stepper.
class _PriceEditAndStepper extends StatelessWidget {
  final ProductWithStock item;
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
    if (!item.product.allowPriceOverride) {
      return _QtyStepper(
        qty: qty,
        canIncrement: canIncrement,
        onIncrement: onIncrement,
        onDecrement: onDecrement,
        onEdit: onEditQty,
      );
    }

    final theme = Theme.of(context);
    final displayPrice = overridePrice > 0 ? overridePrice : item.product.sellingPrice;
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
/// receiving bar: "2 Products · 3 kg, 4 pcs" — distinct products plus the
/// unit-grouped quantity breakdown.
class _StickyCartBar extends StatelessWidget {
  final int productCount;
  final String unitBreakdown;
  final int total;
  final VoidCallback onTap;

  const _StickyCartBar({
    required this.productCount,
    required this.unitBreakdown,
    required this.total,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
                        '$productCount Product${productCount == 1 ? '' : 's'}'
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
                        'Complete Sale',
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
  final ProductWithStock? Function(String) productById;
  final int Function(ProductWithStock) lineTotal;
  final int Function() grandTotal;
  final ValueListenable<bool> submitting;
  final ValueChanged<ProductWithStock> onIncrement;
  final ValueChanged<ProductWithStock> onDecrement;
  final ValueChanged<ProductWithStock> onEditQuantity;
  final VoidCallback onComplete;
  final TextEditingController customerController;
  final Future<List<String>> Function(String query) searchCustomers;
  final ValueNotifier<String> paymentMethod;

  const _CheckoutSheet({
    required this.cart,
    required this.productById,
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
    return FractionallySizedBox(
      heightFactor: 0.9,
      child: ListenableBuilder(
        listenable: Listenable.merge([cart, customerController, paymentMethod]),
        builder: (context, _) {
          final ids = cart.productIds;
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
                  'Review sale',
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
                      const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(child: Text('Your cart is empty')),
                      )
                    else
                      for (final id in ids) _buildCartLine(context, id),
                    const SizedBox(height: 16),
                    _SaleSummary(
                      productCount: ids.length,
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
                            ? 'Completing...'
                            : 'Complete Sale'
                                ' (${formatEtb(grandTotalValue)})',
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

  Widget _buildCartLine(BuildContext context, String productId) {
    final item = productById(productId);
    if (item == null) return const SizedBox.shrink();
    final qty = cart.quantityOf(productId);
    final total = lineTotal(item);
    final unitPrice =
        cart.unitPriceOf(item.product.id, item.product.sellingPrice);
    final overridden = cart.overridePriceOf(productId) > 0;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
      title: Text(item.product.name),
      subtitle: Text(
        '${formatEtb(unitPrice)} each${overridden ? ' (override)' : ''}'
        '  |  Total ${formatEtb(total)}',
      ),
      leading: _QtyStepper(
        qty: qty,
        unit: item.unitSymbol,
        canIncrement:
            cart.quantityOf(productId) < item.quantityOnHand,
        onIncrement: () => onIncrement(item),
        onDecrement: () => onDecrement(item),
        onEdit: () => onEditQuantity(item),
      ),
      trailing: IconButton(
        icon: const Icon(Icons.delete_outline),
        color: Theme.of(context).brightness == Brightness.dark
            ? Colors.red.shade300
            : Colors.red.shade400,
        onPressed: () => cart.remove(productId),
      ),
    );
  }
}

class _SaleSummary extends StatelessWidget {
  final int productCount;
  final int total;

  const _SaleSummary({
    required this.productCount,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _SummaryRow(label: 'Products', value: '$productCount'),
            const SizedBox(height: 8),
            const Divider(height: 1),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total',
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
    final isCredit = paymentMethod == 'credit';
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Additional options',
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(
                value: 'cash',
                label: Text('Cash'),
                icon: Icon(Icons.payments_outlined),
              ),
              ButtonSegment(
                value: 'credit',
                label: Text('Credit'),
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
                isCredit ? 'Customer (required)' : 'Customer (optional)',
            prefixIcon: Icons.person_outline,
            loadSuggestions: searchCustomers,
            errorText: isCredit && customerController.text.trim().isEmpty
                ? 'Pick a customer to record the credit'
                : null,
          ),
          const SizedBox(height: 12),
          Text(
            isCredit
                ? 'The amount will be added to this customer\'s balance.'
                : 'Discount and notes arrive soon.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
