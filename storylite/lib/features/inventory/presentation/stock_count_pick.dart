import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/database/database.dart';
import '../../../core/services/session_provider.dart';
import '../../../core/utils/qty_format.dart';
import '../../../l10n/app_localizations.dart';
import '../../items/application/item_service.dart';
import '../application/stock_count_service.dart';

/// Step 1 of the stock count: pick which items to count. On-hand quantities
/// are shown here only for selection; the blind-count screen that follows
/// hides them so a count is an honest physical recount.
class StockCountPickScreen extends StatefulWidget {
  const StockCountPickScreen({super.key});

  @override
  State<StockCountPickScreen> createState() => _StockCountPickScreenState();
}

class _StockCountPickScreenState extends State<StockCountPickScreen> {
  List<ItemWithStock> _items = [];
  final Set<String> _selected = {};
  bool _loading = true;
  String _search = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final db = context.read<AppDatabase>();
    final items = await ItemService(db).getItemsWithStock();
    if (mounted) {
      setState(() {
        _items = items;
        _loading = false;
      });
    }
  }

  Future<void> _startCount() async {
    if (_selected.isEmpty) return;

    final db = context.read<AppDatabase>();
    final countsService = StockCountService(db);
    final session = context.read<SessionProvider>();

    final count = await countsService.createCountSession(
      itemIds: _selected.toList(),
      countedBy: session.userId ?? '',
    );

    if (mounted) {
      await context.push('/stock/count/enter/${count.id}');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    final l10n = AppLocalizations.of(context);

    final q = _search.trim().toLowerCase();
    final visible = q.isEmpty
        ? _items
        : _items
              .where((p) => p.item.name.toLowerCase().contains(q))
              .toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            decoration: InputDecoration(
              hintText: l10n.searchItemsToCount,
              prefixIcon: const Icon(Icons.search),
            ),
            onChanged: (v) => setState(() => _search = v),
          ),
        ),
        Expanded(
          child: visible.isEmpty
              ? Center(child: Text(l10n.noItemsInStock))
              : ListView.builder(
                  itemCount: visible.length,
                  itemBuilder: (context, index) {
                    final item = visible[index];
                    final p = item.item;
                    final checked = _selected.contains(p.id);
                    return ListTile(
                      leading: Icon(
                        checked
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,
                        color: checked
                            ? Theme.of(context).colorScheme.primary
                            : null,
                      ),
                      title: Text(p.name),
                      subtitle: Text(
                        l10n.onHandWithUnit(
                          formatQty(item.quantityOnHand),
                          item.unitSymbol,
                        ),
                      ),
                      onTap: () => setState(() {
                        if (checked) {
                          _selected.remove(p.id);
                        } else {
                          _selected.add(p.id);
                        }
                      }),
                    );
                  },
                ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton.icon(
              onPressed: _selected.isEmpty ? null : _startCount,
              icon: const Icon(Icons.playlist_add_check),
              label: Text(l10n.startCounting(_selected.length)),
            ),
          ),
        ),
      ],
    );
  }
}
