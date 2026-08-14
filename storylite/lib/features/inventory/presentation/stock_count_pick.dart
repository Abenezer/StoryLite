import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/database/database.dart';
import '../../../core/services/session_provider.dart';
import '../../../core/utils/qty_format.dart';
import '../../products/application/product_service.dart';
import '../application/stock_count_service.dart';

/// Step 1 of the stock count: pick which products to count. On-hand quantities
/// are shown here only for selection; the blind-count screen that follows
/// hides them so a count is an honest physical recount.
class StockCountPickScreen extends StatefulWidget {
  const StockCountPickScreen({super.key});

  @override
  State<StockCountPickScreen> createState() => _StockCountPickScreenState();
}

class _StockCountPickScreenState extends State<StockCountPickScreen> {
  List<ProductWithStock> _products = [];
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
    final products = await ProductService(db).getProductsWithStock();
    if (mounted) {
      setState(() {
        _products = products;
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
      productIds: _selected.toList(),
      countedBy: session.userId ?? '',
    );

    if (mounted) {
      await context.push('/stock/count/enter/${count.id}');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    final q = _search.trim().toLowerCase();
    final visible = q.isEmpty
        ? _products
        : _products
              .where((p) => p.product.name.toLowerCase().contains(q))
              .toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Search products to count...',
              prefixIcon: const Icon(Icons.search),
            ),
            onChanged: (v) => setState(() => _search = v),
          ),
        ),
        Expanded(
          child: visible.isEmpty
              ? const Center(child: Text('No products in stock'))
              : ListView.builder(
                  itemCount: visible.length,
                  itemBuilder: (context, index) {
                    final item = visible[index];
                    final p = item.product;
                    final checked = _selected.contains(p.id);
                    return CheckboxListTile(
                      value: checked,
                      onChanged: (value) => setState(() {
                        if (value == true) {
                          _selected.add(p.id);
                        } else {
                          _selected.remove(p.id);
                        }
                      }),
                      title: Text(p.name),
                      subtitle: Text(
                        'On hand: ${formatQty(item.quantityOnHand)} ${item.unitSymbol}',
                      ),
                      secondary: Icon(
                        checked
                            ? Icons.check_circle
                            : Icons.radio_button_unchecked,
                        color: checked
                            ? Theme.of(context).colorScheme.primary
                            : null,
                      ),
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
              label: Text('Start Counting (${_selected.length})'),
            ),
          ),
        ),
      ],
    );
  }
}
