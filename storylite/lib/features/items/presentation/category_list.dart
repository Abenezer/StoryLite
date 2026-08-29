import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/database/database.dart';
import '../../../core/services/session_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../application/item_service.dart';

class CategoryListScreen extends StatefulWidget {
  const CategoryListScreen({super.key});

  @override
  State<CategoryListScreen> createState() => _CategoryListScreenState();
}

class _CategoryListScreenState extends State<CategoryListScreen> {
  List<ItemCategoryData> _categories = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    final db = context.read<AppDatabase>();
    final itemService = ItemService(db);
    final categories = await itemService.getCategories();
    if (mounted) setState(() { _categories = categories; _loading = false; });
  }

  Future<void> _addCategory() async {
    final nameController = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppLocalizations.of(ctx).newCategory),
        content: TextField(
          controller: nameController,
          decoration: InputDecoration(
              hintText: AppLocalizations.of(ctx).categoryName),
          autofocus: true,
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(AppLocalizations.of(ctx).cancel)),
          TextButton(
            onPressed: () => Navigator.pop(ctx, nameController.text.trim()),
            child: Text(AppLocalizations.of(ctx).add),
          ),
        ],
      ),
    );

    if (name != null && name.isNotEmpty) {
      final db = context.read<AppDatabase>();
      final itemService = ItemService(db);
      await itemService.createCategory(name,
          createdBy: context.read<SessionProvider>().userId ?? '');
      _loadCategories();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    final l10n = AppLocalizations.of(context);

    return Column(
      children: [
        if (_categories.isEmpty)
          Expanded(child: Center(child: Text(l10n.noCategoriesYet)))
        else
          Expanded(
            child: ListView.builder(
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final cat = _categories[index];
                return ListTile(
                  leading: const Icon(Icons.folder_outlined),
                  title: Text(cat.name),
                );
              },
            ),
          ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton.icon(
            onPressed: _addCategory,
            icon: const Icon(Icons.add),
            label: Text(l10n.addCategory),
          ),
        ),
      ],
    );
  }
}
