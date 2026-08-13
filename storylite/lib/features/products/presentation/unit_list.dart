import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/database/database.dart';
import '../../../core/services/session_provider.dart';
import '../application/product_service.dart';

class UnitListScreen extends StatefulWidget {
  const UnitListScreen({super.key});

  @override
  State<UnitListScreen> createState() => _UnitListScreenState();
}

class _UnitListScreenState extends State<UnitListScreen> {
  List<UnitData> _units = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadUnits();
  }

  Future<void> _loadUnits() async {
    final db = context.read<AppDatabase>();
    final productService = ProductService(db);
    final units = await productService.getUnits();
    if (mounted) setState(() { _units = units; _loading = false; });
  }

  Future<void> _addUnit() async {
    final nameController = TextEditingController();
    final symbolController = TextEditingController();
    bool allowsDecimals = false;

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('New Unit'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(hintText: 'Unit name (e.g. Box)'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: symbolController,
                decoration: const InputDecoration(hintText: 'Symbol (e.g. bx)'),
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                title: const Text('Allows Decimals'),
                value: allowsDecimals,
                onChanged: (v) => setDialogState(() => allowsDecimals = v),
                contentPadding: EdgeInsets.zero,
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );

    if (result == true && nameController.text.trim().isNotEmpty && symbolController.text.trim().isNotEmpty) {
      final db = context.read<AppDatabase>();
      final productService = ProductService(db);
      await productService.createUnit(
        name: nameController.text.trim(),
        symbol: symbolController.text.trim(),
        allowsDecimals: allowsDecimals,
        createdBy: context.read<SessionProvider>().userId ?? '',
      );
      _loadUnits();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            itemCount: _units.length,
            itemBuilder: (context, index) {
              final unit = _units[index];
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: unit.isPreset
                      ? Theme.of(context).colorScheme.primaryContainer
                      : Theme.of(context).colorScheme.secondaryContainer,
                  child: Text(unit.symbol, style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
                title: Text(unit.name),
                subtitle: Text(unit.isPreset ? 'Built-in' : 'Custom'),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton.icon(
            onPressed: _addUnit,
            icon: const Icon(Icons.add),
            label: const Text('Add Custom Unit'),
          ),
        ),
      ],
    );
  }
}
