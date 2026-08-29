import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/database/database.dart';
import '../../../core/services/session_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../application/item_service.dart';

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
    final itemService = ItemService(db);
    final units = await itemService.getUnits();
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
          title: Text(AppLocalizations.of(ctx).newUnit),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                    hintText: AppLocalizations.of(ctx).unitNameHint),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: symbolController,
                decoration: InputDecoration(
                    hintText: AppLocalizations.of(ctx).symbolHint),
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                title: Text(AppLocalizations.of(ctx).allowsDecimals),
                value: allowsDecimals,
                onChanged: (v) => setDialogState(() => allowsDecimals = v),
                contentPadding: EdgeInsets.zero,
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(AppLocalizations.of(ctx).cancel)),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(AppLocalizations.of(ctx).add),
            ),
          ],
        ),
      ),
    );

    if (result == true && nameController.text.trim().isNotEmpty && symbolController.text.trim().isNotEmpty) {
      final db = context.read<AppDatabase>();
      final itemService = ItemService(db);
      await itemService.createUnit(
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

    final l10n = AppLocalizations.of(context);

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
                subtitle: Text(unit.isPreset ? l10n.builtIn : l10n.customUnit),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton.icon(
            onPressed: _addUnit,
            icon: const Icon(Icons.add),
            label: Text(l10n.addCustomUnit),
          ),
        ),
      ],
    );
  }
}
