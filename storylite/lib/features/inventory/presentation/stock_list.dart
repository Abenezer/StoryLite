import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/database/database.dart';
import '../../products/application/product_service.dart';

class StockListScreen extends StatefulWidget {
  const StockListScreen({super.key});

  @override
  State<StockListScreen> createState() => _StockListScreenState();
}

class _StockListScreenState extends State<StockListScreen> {
  List<ProductWithStock> _products = [];
  bool _loading = true;
  String _search = '';

  String _qty(double qty) =>
      qty == qty.roundToDouble() ? qty.toStringAsFixed(0) : qty.toString();

  @override
  void initState() {
    super.initState();
    _loadStock();
  }

  Future<void> _loadStock() async {
    final db = context.read<AppDatabase>();
    final productService = ProductService(db);
    final products = await productService.getProductsWithStock(
        search: _search.isEmpty ? null : _search);
    if (mounted) {
      setState(() { _products = products; _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Search...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _search.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        setState(() => _search = '');
                        _loading = true;
                        _loadStock();
                      },
                    )
                  : null,
            ),
            onChanged: (v) {
              setState(() { _search = v; _loading = true; });
              _loadStock();
            },
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _products.isEmpty
                  ? const Center(child: Text('No products in stock'))
                  : ListView.builder(
                      itemCount: _products.length,
                      itemBuilder: (context, index) {
                        final item = _products[index];
                        final p = item.product;
                        final isLowStock = p.lowStockThreshold != null &&
                            item.quantityOnHand <= p.lowStockThreshold!;

                        final isDark = Theme.of(context).brightness == Brightness.dark;
                        final stockColor = isLowStock
                            ? (isDark ? Colors.orange.shade300 : Colors.orange.shade700)
                            : (isDark ? Colors.green.shade300 : Colors.green.shade700);
                        final stockBg = isLowStock
                            ? (isDark ? Colors.orange.shade900.withValues(alpha: 0.4) : Colors.orange.shade100)
                            : (isDark ? Colors.green.shade900.withValues(alpha: 0.4) : Colors.green.shade100);

                        return ListTile(
                          leading: Container(
                            constraints: const BoxConstraints(minWidth: 48),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: stockBg,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              _qty(item.quantityOnHand),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: stockColor,
                              ),
                            ),
                          ),
                          title: Text(p.name),
                          subtitle: Text(
                            item.openBatchCount == 0
                                ? item.unitSymbol
                                : '${item.unitSymbol} · ${item.openBatchCount} '
                                    '${item.openBatchCount == 1 ? 'batch' : 'batches'}',
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () => context.push('/stock/adjust/${p.id}'),
                          ),
                          onTap: () => context.push('/stock/batches/${p.id}'),
                        );
                      },
                    ),
        ),
      ],
    );
  }
}
