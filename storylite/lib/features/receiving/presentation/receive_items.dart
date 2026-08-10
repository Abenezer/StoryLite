import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/database/database.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/outbox_service.dart';
import '../../../core/utils/money.dart';
import '../../products/application/product_service.dart';
import '../application/receiving_service.dart';

class ReceiveItemsScreen extends StatefulWidget {
  const ReceiveItemsScreen({super.key});

  @override
  State<ReceiveItemsScreen> createState() => _ReceiveItemsScreenState();
}

class _ReceiveItemsScreenState extends State<ReceiveItemsScreen> {
  final List<_ReceivingLine> _lines = [];
  List<ProductData> _products = [];
  List<UnitData> _units = [];
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadData();
    _addLine();
  }

  Future<void> _loadData() async {
    final db = context.read<AppDatabase>();
    final productService = ProductService(db);
    final products = await productService.getProducts();
    final units = await productService.getUnits();
    if (mounted) setState(() { _products = products; _units = units; });
  }

  void _addLine() {
    setState(() {
      _lines.add(_ReceivingLine());
    });
  }

  void _removeLine(int index) {
    setState(() {
      _lines.removeAt(index);
    });
  }

  Future<void> _submit() async {
    final items = <ReceivingInput>[];
    for (final line in _lines) {
      if (line.productIdOrNewName == null || line.unitId == null || line.quantityController.text.isEmpty || line.costPriceController.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Complete all fields')),
        );
        return;
      }

      final quantity = double.tryParse(line.quantityController.text);
      final costPrice = double.tryParse(line.costPriceController.text);

      if (quantity == null || quantity <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Enter valid quantities')),
        );
        return;
      }

      if (costPrice == null || costPrice < 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Enter valid cost price')),
        );
        return;
      }

      final existingProduct = line.productIdOrNewName != null
          ? _products.where((p) => p.id == line.productIdOrNewName).firstOrNull
          : null;

      items.add(ReceivingInput(
        productId: existingProduct?.id,
        productName: existingProduct != null ? null : line.productIdOrNewName,
        categoryId: line.categoryId,
        unitId: line.unitId!,
        quantity: quantity,
        costPrice: toMinorUnits(costPrice),
      ));
    }

    if (items.isEmpty) return;

    setState(() => _isSubmitting = true);

    try {
      final db = context.read<AppDatabase>();
      final productService = ProductService(db);
      final outboxService = OutboxService(db);
      final receivingService = ReceivingService(db, outboxService, productService, AuthService(db));

      final user = db.select(db.user)..where((u) => u.role.equals('owner'));
      final operatorId = (await user.getSingleOrNull())?.id ?? '';

      await receivingService.receiveItems(
        operatorId: operatorId,
        items: items,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Items received successfully')),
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
              return _ReceivingLineCard(
                index: index,
                line: line,
                products: _products,
                units: _units,
                onProductChanged: (productId) {
                  setState(() {
                    line.productIdOrNewName = productId;
                    if (productId != null) {
                      final product = _products.where((p) => p.id == productId).firstOrNull;
                      if (product != null) {
                        line.setUnitId(product.unitId);
                        line.costPriceController.text = fromMinorUnits(product.costPrice).toString();
                      }
                    }
                  });
                },
                onNewProductName: (name) {
                  setState(() => line.productIdOrNewName = name);
                },
                onUnitChanged: (unitId) {
                  setState(() => line.unitId = unitId);
                },
                onCategoryChanged: (categoryId) {
                  setState(() => line.categoryId = categoryId);
                },
                onRemove: _lines.length > 1 ? () => _removeLine(index) : null,
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _addLine,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Line'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _isSubmitting ? null : _submit,
                  icon: _isSubmitting
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.download_done),
                  label: const Text('Receive'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ReceivingLine {
  String? productIdOrNewName;
  String? unitId;
  String? categoryId;
  final TextEditingController quantityController = TextEditingController();
  final TextEditingController costPriceController = TextEditingController();

  void setUnitId(String id) => unitId = id;
}

class _ReceivingLineCard extends StatefulWidget {
  final int index;
  final _ReceivingLine line;
  final List<ProductData> products;
  final List<UnitData> units;
  final ValueChanged<String?> onProductChanged;
  final ValueChanged<String> onNewProductName;
  final ValueChanged<String> onUnitChanged;
  final ValueChanged<String?> onCategoryChanged;
  final VoidCallback? onRemove;

  const _ReceivingLineCard({
    required this.index,
    required this.line,
    required this.products,
    required this.units,
    required this.onProductChanged,
    required this.onNewProductName,
    required this.onUnitChanged,
    required this.onCategoryChanged,
    required this.onRemove,
  });

  @override
  State<_ReceivingLineCard> createState() => _ReceivingLineCardState();
}

class _ReceivingLineCardState extends State<_ReceivingLineCard> {
  bool _isNewProduct = false;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('Item ${widget.index + 1}',
                    style: Theme.of(context).textTheme.titleSmall),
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
            Row(
              children: [
                Expanded(
                  child: SwitchListTile(
                    title: const Text('New', style: TextStyle(fontSize: 13)),
                    value: _isNewProduct,
                    onChanged: (v) {
                      setState(() => _isNewProduct = v);
                      if (!v) widget.onProductChanged(null);
                    },
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                  ),
                ),
              ],
            ),
            if (_isNewProduct) ...[
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Product Name',
                  isDense: true,
                ),
                onChanged: widget.onNewProductName,
              ),
              const SizedBox(height: 8),
            ] else ...[
              Autocomplete<String>(
                optionsBuilder: (textEditingValue) {
                  if (textEditingValue.text.isEmpty) {
                    return widget.products.map((p) => p.name);
                  }
                  return widget.products
                      .where((p) => p.name.toLowerCase().contains(textEditingValue.text.toLowerCase()))
                      .map((p) => p.name);
                },
                onSelected: (name) {
                  final product = widget.products.where((p) => p.name == name).firstOrNull;
                  if (product != null) {
                    widget.onProductChanged(product.id);
                  }
                },
                fieldViewBuilder: (context, controller, focusNode, onSubmitted) {
                  return TextFormField(
                    controller: controller,
                    focusNode: focusNode,
                    decoration: const InputDecoration(
                      labelText: 'Search Product',
                      isDense: true,
                    ),
                    onFieldSubmitted: (v) => onSubmitted(),
                  );
                },
              ),
              const SizedBox(height: 8),
            ],
            DropdownButtonFormField<UnitData>(
              initialValue: widget.line.unitId != null
                  ? widget.units.where((u) => u.id == widget.line.unitId).firstOrNull
                  : null,
              decoration: const InputDecoration(labelText: 'Unit', isDense: true),
              items: widget.units.map((u) => DropdownMenuItem(
                    value: u,
                    child: Text('${u.name} (${u.symbol})'),
                  )).toList(),
              onChanged: (u) {
                if (u != null) widget.onUnitChanged(u.id);
              },
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: widget.line.quantityController,
                    decoration: const InputDecoration(
                      labelText: 'Quantity',
                      isDense: true,
                    ),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: widget.line.costPriceController,
                    decoration: const InputDecoration(
                      labelText: 'Cost Price (ETB)',
                      isDense: true,
                    ),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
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
