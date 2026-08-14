import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../app/route_observer.dart';
import '../../../core/database/database.dart';
import '../../../core/utils/qty_format.dart';
import '../../products/application/product_service.dart';

class StockListScreen extends StatefulWidget {
  const StockListScreen({super.key});

  @override
  State<StockListScreen> createState() => _StockListScreenState();
}

class _StockListScreenState extends State<StockListScreen> with RouteAware {
  List<ProductWithStock> _products = [];
  bool _loading = true;
  String _search = '';
  RouteObserver<ModalRoute>? _routeObserver;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _routeObserver = routeObserver;
    _routeObserver?.subscribe(this, ModalRoute.of(context)!);
  }

  @override
  void dispose() {
    _routeObserver?.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPopNext() {
    _loadStock();
  }

  @override
  void initState() {
    super.initState();
    _loadStock();
  }

  Future<void> _loadStock() async {
    final db = context.read<AppDatabase>();
    final productService = ProductService(db);
    final products = await productService.getProductsWithStock(
      search: _search.isEmpty ? null : _search,
    );
    if (mounted) {
      setState(() {
        _products = products;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Column(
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
                  setState(() {
                    _search = v;
                    _loading = true;
                  });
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
                        final isLowStock =
                            p.lowStockThreshold != null &&
                            item.quantityOnHand <= p.lowStockThreshold!;

                        final isDark =
                            Theme.of(context).brightness == Brightness.dark;
                        final stockColor = isLowStock
                            ? (isDark
                                  ? Colors.orange.shade300
                                  : Colors.orange.shade700)
                            : (isDark
                                  ? Colors.green.shade300
                                  : Colors.green.shade700);
                        final stockBg = isLowStock
                            ? (isDark
                                  ? Colors.orange.shade900.withValues(
                                      alpha: 0.4,
                                    )
                                  : Colors.orange.shade100)
                            : (isDark
                                  ? Colors.green.shade900.withValues(alpha: 0.4)
                                  : Colors.green.shade100);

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
                              formatQty(item.quantityOnHand),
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
                            onPressed: () =>
                                context.push('/stock/adjust/${p.id}'),
                          ),
                          onTap: () => context.push('/stock/batches/${p.id}'),
                        );
                      },
                    ),
            ),
          ],
        ),
        Positioned(
          right: 16,
          bottom: 16,
          child: FloatingActionButton.extended(
            heroTag: 'count-stock-fab',
            onPressed: () => context.push('/stock/count'),
            icon: const Icon(Icons.playlist_add_check),
            label: const Text('Count Stock'),
          ),
        ),
      ],
    );
  }
}
