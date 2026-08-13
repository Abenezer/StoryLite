import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/database/database.dart';
import '../../../core/services/session_provider.dart';
import '../../../core/utils/money.dart';
import '../../../l10n/app_localizations.dart';
import '../application/product_service.dart';

class ProductFormScreen extends StatefulWidget {
  final String? productId;

  const ProductFormScreen({super.key, this.productId});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _costPriceController = TextEditingController();
  final _sellingPriceController = TextEditingController();
  final _lowStockThresholdController = TextEditingController();

  List<ProductCategoryData> _categories = [];
  List<UnitData> _units = [];
  ProductCategoryData? _selectedCategory;
  UnitData? _selectedUnit;
  bool _allowPriceOverride = false;
  bool _isSubmitting = false;
  bool _isLoading = true;
  ProductData? _existingProduct;
  DateTime? _expiryDate;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _costPriceController.dispose();
    _sellingPriceController.dispose();
    _lowStockThresholdController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final db = context.read<AppDatabase>();
    final productService = ProductService(db);

    final categories = await productService.getCategories();
    final units = await productService.getUnits();

    if (widget.productId != null) {
      final product = await productService.getProduct(widget.productId!);
      if (product != null) {
        _existingProduct = product;
        _nameController.text = product.name;
        _costPriceController.text = fromMinorUnits(product.costPrice).toString();
        _sellingPriceController.text = fromMinorUnits(product.sellingPrice).toString();
        _lowStockThresholdController.text = product.lowStockThreshold?.toString() ?? '';
        _allowPriceOverride = product.allowPriceOverride;
        _expiryDate = product.expiryDate;
        _selectedCategory = categories.where((c) => c.id == product.categoryId).firstOrNull;
        _selectedUnit = units.where((u) => u.id == product.unitId).firstOrNull;
      }
    }

    if (mounted) {
      setState(() {
        _categories = categories;
        _units = units;
        _isLoading = false;
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final db = context.read<AppDatabase>();
      final productService = ProductService(db);
      final createdBy = context.read<SessionProvider>().userId ?? '';

      final name = _nameController.text.trim();
      final costPrice = toMinorUnits(double.tryParse(_costPriceController.text) ?? 0);
      final sellingPrice = toMinorUnits(double.tryParse(_sellingPriceController.text) ?? 0);
      final lowStockThreshold = _lowStockThresholdController.text.isNotEmpty
          ? int.tryParse(_lowStockThresholdController.text)
          : null;

      if (widget.productId != null) {
        await productService.updateProduct(
          id: widget.productId!,
          name: name,
          categoryId: _selectedCategory?.id,
          unitId: _selectedUnit!.id,
          costPrice: costPrice,
          sellingPrice: sellingPrice,
          allowPriceOverride: _allowPriceOverride,
          lowStockThreshold: lowStockThreshold,
          expiryDate: _expiryDate,
          createdBy: createdBy,
        );
      } else {
        await productService.createProduct(
          name: name,
          categoryId: _selectedCategory?.id,
          unitId: _selectedUnit!.id,
          costPrice: costPrice,
          sellingPrice: sellingPrice,
          allowPriceOverride: _allowPriceOverride,
          lowStockThreshold: lowStockThreshold,
          expiryDate: _expiryDate,
          createdBy: createdBy,
        );
      }

      if (mounted) context.pop();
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

  Future<void> _toggleActive() async {
    if (_existingProduct == null) return;
    final db = context.read<AppDatabase>();
    final productService = ProductService(db);
    final newState = !_existingProduct!.isActive;
    await productService.toggleActive(_existingProduct!.id, newState,
        createdBy: context.read<SessionProvider>().userId ?? '');
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(newState ? 'Product activated' : 'Product deactivated')),
      );
      context.pop();
    }
  }

  Future<void> _pickExpiryDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _expiryDate ?? DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );
    if (picked != null) setState(() => _expiryDate = picked);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());

    final isEditing = widget.productId != null;
    final creatorName = _existingProduct?.createdByName;

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (isEditing && creatorName != null) ...[
            Text(
              AppLocalizations.of(context).createdBy(creatorName),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 8),
          ],
          TextFormField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'Product Name'),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<ProductCategoryData?>(
            initialValue: _selectedCategory,
            decoration: const InputDecoration(labelText: 'Category'),
            items: [
              const DropdownMenuItem<ProductCategoryData?>(
                value: null,
                child: Text('None'),
              ),
              ..._categories.map((c) => DropdownMenuItem<ProductCategoryData?>(
                    value: c,
                    child: Text(c.name),
                  )),
            ],
            onChanged: (v) => setState(() => _selectedCategory = v),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<UnitData>(
            initialValue: _selectedUnit,
            decoration: const InputDecoration(labelText: 'Unit'),
            validator: (v) => v == null ? 'Required' : null,
            items: _units.map((u) => DropdownMenuItem(
                  value: u,
                  child: Text('${u.name} (${u.symbol})'),
                )).toList(),
            onChanged: (v) => setState(() => _selectedUnit = v),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _costPriceController,
            decoration: const InputDecoration(
              labelText: 'Cost Price (ETB)',
              hintText: '0.00',
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Required';
              if (double.tryParse(v) == null) return 'Enter a valid number';
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _sellingPriceController,
            decoration: const InputDecoration(
              labelText: 'Selling Price (ETB)',
              hintText: '0.00',
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Required';
              if (double.tryParse(v) == null) return 'Enter a valid number';
              return null;
            },
          ),
          const SizedBox(height: 16),
          SwitchListTile(
            title: const Text('Allow Price Override'),
            subtitle: const Text('Operator can change price at point of sale'),
            value: _allowPriceOverride,
            onChanged: (v) => setState(() => _allowPriceOverride = v),
            contentPadding: EdgeInsets.zero,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _lowStockThresholdController,
            decoration: const InputDecoration(
              labelText: 'Low Stock Threshold',
              hintText: 'Optional',
            ),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 16),
          ListTile(
            title: const Text('Expiry Date'),
            subtitle: Text(_expiryDate != null
                ? '${_expiryDate!.day}/${_expiryDate!.month}/${_expiryDate!.year}'
                : 'Not set'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_expiryDate != null)
                  IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () => setState(() => _expiryDate = null),
                  ),
                IconButton(
                  icon: const Icon(Icons.calendar_today),
                  onPressed: _pickExpiryDate,
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: _isSubmitting ? null : _submit,
            child: _isSubmitting
                ? const SizedBox(
                    width: 20, height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(isEditing ? 'Update Product' : 'Create Product'),
          ),
          if (isEditing) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _toggleActive,
              icon: Icon(
                _existingProduct?.isActive == true ? Icons.block : Icons.check_circle,
                color: _existingProduct?.isActive == true ? Colors.red : Colors.green,
              ),
              label: Text(
                _existingProduct?.isActive == true ? 'Deactivate Product' : 'Activate Product',
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: _existingProduct?.isActive == true ? Colors.red : Colors.green,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
