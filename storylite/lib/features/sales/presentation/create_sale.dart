import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/database/database.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/outbox_service.dart';
import '../../../core/utils/money.dart';
import '../../products/application/product_service.dart';
import '../application/sale_service.dart';

class CreateSaleScreen extends StatefulWidget {
  const CreateSaleScreen({super.key});

  @override
  State<CreateSaleScreen> createState() => _CreateSaleScreenState();
}

class _CreateSaleScreenState extends State<CreateSaleScreen> {
  final List<_SaleLine> _lines = [];
  List<ProductWithStock> _productsWithStock = [];
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadProducts();
    _addLine();
  }

  Future<void> _loadProducts() async {
    final db = context.read<AppDatabase>();
    final productService = ProductService(db);
    final products = await productService.getProductsWithStock();
    if (mounted) setState(() => _productsWithStock = products);
  }

  void _addLine() {
    final line = _SaleLine();
    line.quantityController.addListener(_onLineChanged);
    line.overridePriceController.addListener(_onLineChanged);
    setState(() {
      _lines.add(line);
    });
  }

  void _removeLine(int index) {
    _lines[index].quantityController.removeListener(_onLineChanged);
    _lines[index].overridePriceController.removeListener(_onLineChanged);
    setState(() {
      _lines.removeAt(index);
    });
  }

  void _onLineChanged() {
    setState(() {});
  }

  @override
  void dispose() {
    for (final line in _lines) {
      line.quantityController.removeListener(_onLineChanged);
      line.overridePriceController.removeListener(_onLineChanged);
      line.quantityController.dispose();
      line.overridePriceController.dispose();
    }
    super.dispose();
  }

  int _total() {
    return _lines.where((l) => l.productId != null && l.quantityController.text.isNotEmpty).fold(0, (sum, line) {
      final quantity = double.tryParse(line.quantityController.text) ?? 0;
      final product = _productsWithStock.where((p) => p.product.id == line.productId).firstOrNull;
      if (product == null) return sum;
      final unitPrice = line.overridePriceController.text.isNotEmpty
          ? toMinorUnits(double.tryParse(line.overridePriceController.text) ?? fromMinorUnits(product.product.sellingPrice))
          : product.product.sellingPrice;
      return sum + (unitPrice * quantity).round();
    });
  }

  Future<void> _submit() async {
    final items = <SaleItemInput>[];
    for (final line in _lines) {
      if (line.productId == null || line.quantityController.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Select a product and enter quantity')),
        );
        return;
      }

      final quantity = double.tryParse(line.quantityController.text);
      if (quantity == null || quantity <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Enter valid quantities')),
        );
        return;
      }

      int? overridePrice;
      if (line.overridePriceController.text.isNotEmpty) {
        final price = double.tryParse(line.overridePriceController.text);
        if (price != null) overridePrice = toMinorUnits(price);
      }

      items.add(SaleItemInput(
        productId: line.productId!,
        quantity: quantity,
        overrideUnitPrice: overridePrice,
      ));
    }

    if (items.isEmpty) return;

    setState(() => _isSubmitting = true);

    try {
      final db = context.read<AppDatabase>();
      final productService = ProductService(db);
      final outboxService = OutboxService(db);
      final saleService = SaleService(db, outboxService, productService, AuthService(db));

      final allUsers = await db.select(db.user).get();
      final operatorId = allUsers.isNotEmpty ? allUsers.first.id : '';

      await saleService.createSale(
        operatorId: operatorId,
        items: items,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sale completed')),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _lines.length,
            itemBuilder: (context, index) {
              final line = _lines[index];
              return _SaleLineCard(
                index: index,
                line: line,
                productsWithStock: _productsWithStock,
                onProductChanged: (productId) {
                  setState(() => line.productId = productId);
                },
                onRemove: _lines.length > 1 ? () => _removeLine(index) : null,
              );
            },
          ),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
          ),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _addLine,
                  icon: const Icon(Icons.add),
                  label: const Text('Add'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  onPressed: _isSubmitting ? null : _submit,
                  icon: _isSubmitting
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.point_of_sale),
                  label: Text('Total: ${formatEtb(_total())}'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SaleLine {
  String? productId;
  final TextEditingController quantityController = TextEditingController();
  final TextEditingController overridePriceController = TextEditingController();
}

class _SaleLineCard extends StatefulWidget {
  final int index;
  final _SaleLine line;
  final List<ProductWithStock> productsWithStock;
  final ValueChanged<String?> onProductChanged;
  final VoidCallback? onRemove;

  const _SaleLineCard({
    required this.index,
    required this.line,
    required this.productsWithStock,
    required this.onProductChanged,
    required this.onRemove,
  });

  @override
  State<_SaleLineCard> createState() => _SaleLineCardState();
}

class _SaleLineCardState extends State<_SaleLineCard> {
  ProductWithStock? get _selectedProduct {
    if (widget.line.productId == null) return null;
    return widget.productsWithStock.where((p) => p.product.id == widget.line.productId).firstOrNull;
  }

  @override
  Widget build(BuildContext context) {
    final product = _selectedProduct;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('Item ${widget.index + 1}', style: Theme.of(context).textTheme.titleSmall),
                const Spacer(),
                if (widget.onRemove != null)
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
                    onPressed: widget.onRemove,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Autocomplete<String>(
              optionsBuilder: (textEditingValue) {
                if (textEditingValue.text.isEmpty) {
                  return widget.productsWithStock.map((p) => p.product.name);
                }
                return widget.productsWithStock
                    .where((p) => p.product.name.toLowerCase().contains(textEditingValue.text.toLowerCase()))
                    .map((p) => p.product.name);
              },
              onSelected: (name) {
                final pws = widget.productsWithStock.where((p) => p.product.name == name).firstOrNull;
                if (pws != null) {
                  widget.onProductChanged(pws.product.id);
                  widget.line.overridePriceController.text = '';
                }
              },
              fieldViewBuilder: (context, controller, focusNode, onSubmitted) {
                return TextFormField(
                  controller: controller,
                  focusNode: focusNode,
                  decoration: const InputDecoration(labelText: 'Product', isDense: true),
                  onFieldSubmitted: (v) => onSubmitted(),
                );
              },
            ),
            if (product != null) ...[
              const SizedBox(height: 6),
              Text(
                'Stock: ${product.quantityOnHand} ${product.unitSymbol} | Price: ${formatEtb(product.product.sellingPrice)}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: widget.line.quantityController,
                      decoration: const InputDecoration(labelText: 'Quantity', isDense: true),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    ),
                  ),
                  if (product.product.allowPriceOverride) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: widget.line.overridePriceController,
                        decoration: InputDecoration(
                          labelText: 'Price (ETB)',
                          hintText: fromMinorUnits(product.product.sellingPrice).toString(),
                          isDense: true,
                        ),
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
