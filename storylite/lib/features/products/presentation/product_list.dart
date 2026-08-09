import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/database/database.dart';
import '../../../core/utils/money.dart';
import '../application/product_service.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  List<ProductWithStock> _products = [];
  bool _loading = true;
  String _search = '';
  DateTime? _lastRefresh;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != null && route.isCurrent) {
      final now = DateTime.now();
      if (_lastRefresh != null && now.difference(_lastRefresh!).inMilliseconds > 500) {
        _refreshProducts();
      }
      _lastRefresh = now;
    }
  }

  Future<void> _refreshProducts() async {
    setState(() => _loading = true);
    await _loadProducts();
  }

  Future<void> _loadProducts() async {
    final db = context.read<AppDatabase>();
    final productService = ProductService(db);
    final products = await productService.getProductsWithStock(search: _search.isEmpty ? null : _search);
    if (mounted) {
      setState(() {
        _products = products;
        _loading = false;
      });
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
              hintText: 'Search products...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _search.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        setState(() => _search = '');
                        _loading = true;
                        _loadProducts();
                      },
                    )
                  : null,
            ),
            onChanged: (v) {
              setState(() {
                _search = v;
                _loading = true;
              });
              _loadProducts();
            },
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _products.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'No products yet',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Products will appear after receiving items',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: _products.length,
                      itemBuilder: (context, index) {
                        final item = _products[index];
                        final p = item.product;
                        final isLowStock = p.lowStockThreshold != null &&
                            item.quantityOnHand <= p.lowStockThreshold!;
                        final isZeroPrice = p.sellingPrice == 0;

                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: isZeroPrice
                                ? Colors.red.shade100
                                : isLowStock
                                    ? Colors.orange.shade100
                                    : Theme.of(context).colorScheme.primaryContainer,
                            child: Icon(
                              isZeroPrice
                                  ? Icons.warning_amber_rounded
                                  : Icons.inventory_2_outlined,
                              color: isZeroPrice
                                  ? Colors.red
                                  : isLowStock
                                      ? Colors.orange
                                      : null,
                            ),
                          ),
                          title: Text(p.name),
                          subtitle: Row(
                            children: [
                              Text('${item.quantityOnHand} ${item.unitSymbol}'),
                              if (p.sellingPrice > 0) ...[
                                const SizedBox(width: 12),
                                Text(
                                  formatEtb(p.sellingPrice),
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          trailing: isZeroPrice
                              ? Chip(
                                  label: const Text('No price', style: TextStyle(fontSize: 11)),
                                  backgroundColor: Colors.red.shade50,
                                  padding: EdgeInsets.zero,
                                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                )
                              : null,
                          onTap: () async {
                            await context.push('/products/${p.id}');
                            if (mounted) _refreshProducts();
                          },
                        );
                      },
                    ),
        ),
      ],
    );
  }
}
