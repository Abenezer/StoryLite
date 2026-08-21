import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/database/database.dart';
import '../../../core/services/session_provider.dart';
import '../../../core/utils/money.dart';
import '../../../l10n/app_localizations.dart';
import '../application/item_service.dart';

class ItemFormScreen extends StatefulWidget {
  final String? itemId;

  /// Pre-fills the name field (e.g. from the items-list "Add item"
  /// action after an empty search).
  final String? initialName;

  const ItemFormScreen({super.key, this.itemId, this.initialName});

  @override
  State<ItemFormScreen> createState() => _ItemFormScreenState();
}

class _ItemFormScreenState extends State<ItemFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _costPriceController = TextEditingController();
  final _sellingPriceController = TextEditingController();
  final _lowStockThresholdController = TextEditingController();
  final _initialStockController = TextEditingController();

  List<ItemCategoryData> _categories = [];
  List<UnitData> _units = [];
  ItemCategoryData? _selectedCategory;
  UnitData? _selectedUnit;
  bool _allowPriceOverride = false;
  bool _hasExpiryDate = false;
  bool _isSubmitting = false;
  bool _isLoading = true;
  ItemData? _existingItem;

  /// Sentinel row for the Category dropdown's "Add new category…" option.
  static final _addNewCategory = ItemCategoryData(
    id: '\u0000add-category',
    name: 'Add new category…',
    sortOrder: -1,
    createdAt: DateTime(2000),
  );

  @override
  void initState() {
    super.initState();
    if (widget.initialName != null && widget.initialName!.isNotEmpty) {
      _nameController.text = widget.initialName!;
    }
    _loadData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _costPriceController.dispose();
    _sellingPriceController.dispose();
    _lowStockThresholdController.dispose();
    _initialStockController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final db = context.read<AppDatabase>();
    final itemService = ItemService(db);

    final categories = await itemService.getCategories();
    final units = await itemService.getUnits();

    if (widget.itemId != null) {
      final item = await itemService.getItem(widget.itemId!);
      if (item != null) {
        _existingItem = item;
        _nameController.text = item.name;
        _descriptionController.text = item.description ?? '';
        _costPriceController.text = fromMinorUnits(item.costPrice).toString();
        _sellingPriceController.text = fromMinorUnits(item.sellingPrice).toString();
        _lowStockThresholdController.text = item.lowStockThreshold?.toString() ?? '';
        _allowPriceOverride = item.allowPriceOverride;
        _hasExpiryDate = item.hasExpiryDate;
        _selectedCategory = categories.where((c) => c.id == item.categoryId).firstOrNull;
        _selectedUnit = units.where((u) => u.id == item.unitId).firstOrNull;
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

  /// Prompts for a category name, creates it on the fly, and selects it so the
  /// item can be filed without leaving the form.
  Future<void> _promptAddCategory() async {
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => const _NewCategoryDialog(),
    );

    if (name == null || name.isEmpty) {
      if (mounted) setState(() => _selectedCategory = null);
      return;
    }

    try {
      final db = context.read<AppDatabase>();
      final itemService = ItemService(db);
      final created = await itemService.createCategory(
        name,
        createdBy: context.read<SessionProvider>().userId ?? '',
      );
      final categories = await itemService.getCategories();
      if (mounted) {
        setState(() {
          _categories = categories;
          _selectedCategory =
              categories.where((c) => c.id == created.id).firstOrNull;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _selectedCategory = null);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final db = context.read<AppDatabase>();
      final itemService = ItemService(db);
      final createdBy = context.read<SessionProvider>().userId ?? '';

      final name = _nameController.text.trim();
      final description = _descriptionController.text.trim();
      final costPrice = toMinorUnits(double.tryParse(_costPriceController.text) ?? 0);
      final sellingPrice = toMinorUnits(double.tryParse(_sellingPriceController.text) ?? 0);
      final lowStockThreshold = _lowStockThresholdController.text.isNotEmpty
          ? int.tryParse(_lowStockThresholdController.text)
          : null;

      if (widget.itemId != null) {
        await itemService.updateItem(
          id: widget.itemId!,
          name: name,
          description: description,
          categoryId: _selectedCategory?.id,
          unitId: _selectedUnit!.id,
          costPrice: costPrice,
          sellingPrice: sellingPrice,
          allowPriceOverride: _allowPriceOverride,
          lowStockThreshold: lowStockThreshold,
          hasExpiryDate: _hasExpiryDate,
          createdBy: createdBy,
        );
      } else {
        final initialStock =
            _initialStockController.text.trim().isEmpty
                ? 0.0
                : double.tryParse(_initialStockController.text.trim()) ?? 0.0;
        await itemService.createItem(
          name: name,
          description: description,
          categoryId: _selectedCategory?.id,
          unitId: _selectedUnit!.id,
          costPrice: costPrice,
          sellingPrice: sellingPrice,
          allowPriceOverride: _allowPriceOverride,
          lowStockThreshold: lowStockThreshold,
          hasExpiryDate: _hasExpiryDate,
          initialStock: initialStock,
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
    if (_existingItem == null) return;
    final db = context.read<AppDatabase>();
    final itemService = ItemService(db);
    final newState = !_existingItem!.isActive;
    await itemService.toggleActive(_existingItem!.id, newState,
        createdBy: context.read<SessionProvider>().userId ?? '');
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(newState ? 'Item activated' : 'Item deactivated')),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());

    final isEditing = widget.itemId != null;
    final creatorName = _existingItem?.createdByName;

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
            decoration: const InputDecoration(labelText: 'Item Name'),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _descriptionController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Description',
              hintText: 'Optional',
            ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<ItemCategoryData?>(
            initialValue: _selectedCategory,
            decoration: const InputDecoration(labelText: 'Category'),
            items: [
              const DropdownMenuItem<ItemCategoryData?>(
                value: null,
                child: Text('None'),
              ),
              ..._categories.map((c) => DropdownMenuItem<ItemCategoryData?>(
                    value: c,
                    child: Text(c.name),
                  )),
              DropdownMenuItem<ItemCategoryData?>(
                value: _addNewCategory,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.add, size: 18),
                    SizedBox(width: 8),
                    Text('Add new category…'),
                  ],
                ),
              ),
            ],
            onChanged: (v) {
              if (v?.id == _addNewCategory.id) {
                _promptAddCategory();
              } else {
                setState(() => _selectedCategory = v);
              }
            },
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
          if (!isEditing) ...[
            TextFormField(
              controller: _initialStockController,
              decoration: const InputDecoration(
                labelText: 'Initial Stock (quantity)',
                hintText: 'Optional — opens a stock batch at cost',
              ),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return null;
                final value = double.tryParse(v);
                if (value == null) return 'Enter a valid number';
                if (value < 0) return 'Must be zero or more';
                return null;
              },
            ),
            const SizedBox(height: 16),
          ],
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
          SwitchListTile(
            title: const Text('Track Expiry Date'),
            subtitle: const Text(
                'Ask for an expiry date when this item is received'),
            value: _hasExpiryDate,
            onChanged: (v) => setState(() => _hasExpiryDate = v),
            contentPadding: EdgeInsets.zero,
          ),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: _isSubmitting ? null : _submit,
            child: _isSubmitting
                ? const SizedBox(
                    width: 20, height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(isEditing ? 'Update Item' : 'Create Item'),
          ),
          if (isEditing) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _toggleActive,
              icon: Icon(
                _existingItem?.isActive == true ? Icons.block : Icons.check_circle,
                color: _existingItem?.isActive == true ? Colors.red : Colors.green,
              ),
              label: Text(
                _existingItem?.isActive == true ? 'Deactivate Item' : 'Activate Item',
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: _existingItem?.isActive == true ? Colors.red : Colors.green,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Owns its own text controller so it can be disposed only once the dialog's
/// exit animation has fully removed the route (disposing a controller while
/// the dialog still animates out throws).
class _NewCategoryDialog extends StatefulWidget {
  const _NewCategoryDialog();

  @override
  State<_NewCategoryDialog> createState() => _NewCategoryDialogState();
}

class _NewCategoryDialogState extends State<_NewCategoryDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New category'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: const InputDecoration(labelText: 'Category name'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, _controller.text.trim()),
          child: const Text('Create'),
        ),
      ],
    );
  }
}
