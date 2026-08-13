import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/database/database.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/utils/money.dart';
import '../application/product_service.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  List<ProductWithStock> _products = [];
  Map<String, DateTime> _soonestExpiry = {};
  bool _loading = true;
  String _search = '';
  bool _showInactive = false;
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
    final products = await productService.getProductsWithStock(
      search: _search.isEmpty ? null : _search,
      showOnlyInactive: _showInactive,
    );
    final soonestExpiry = await productService.getSoonestOpenExpiryByProduct();
    if (mounted) {
      setState(() {
        _products = products;
        _soonestExpiry = soonestExpiry;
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
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              FilterChip(
                label: const Text('Inactive'),
                selected: _showInactive,
                onSelected: (v) {
                  setState(() {
                    _showInactive = v;
                    _loading = true;
                  });
                  _loadProducts();
                },
              ),
            ],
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
                        final soonestExpiry = _soonestExpiry[p.id];
                        final isExpired = soonestExpiry != null &&
                            soonestExpiry.isBefore(DateTime.now());
                        final isExpiringSoon = soonestExpiry != null &&
                            !isExpired &&
                            soonestExpiry.isBefore(
                                DateTime.now().add(const Duration(days: 7)));
                        final isInactive = !p.isActive;

                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: isInactive
                                ? Theme.of(context).brightness == Brightness.dark
                                    ? Colors.grey.shade800
                                    : Colors.grey.shade100
                                : isExpired
                                    ? Theme.of(context).brightness == Brightness.dark
                                        ? Colors.red.shade900
                                        : Colors.red.shade100
                                    : isExpiringSoon
                                        ? Theme.of(context).brightness == Brightness.dark
                                            ? Colors.amber.shade900
                                            : Colors.amber.shade100
                                        : isZeroPrice
                                            ? Theme.of(context).brightness == Brightness.dark
                                                ? Colors.red.shade900
                                                : Colors.red.shade100
                                            : isLowStock
                                                ? Theme.of(context).brightness == Brightness.dark
                                                    ? Colors.orange.shade900
                                                    : Colors.orange.shade100
                                                : Theme.of(context).colorScheme.primaryContainer,
                            child: Icon(
                              isInactive
                                  ? Icons.block
                                  : isExpired
                                      ? Icons.error_outline
                                      : isExpiringSoon
                                          ? Icons.schedule
                                          : isZeroPrice
                                              ? Icons.warning_amber_rounded
                                              : Icons.inventory_2_outlined,
                              color: isInactive
                                  ? Colors.grey
                                  : isExpired
                                      ? Theme.of(context).brightness == Brightness.dark
                                          ? Colors.red.shade200
                                          : Colors.red
                                      : isExpiringSoon
                                          ? Colors.amber.shade700
                                          : isZeroPrice
                                              ? Colors.red
                                              : isLowStock
                                                  ? Colors.orange
                                                  : null,
                            ),
                          ),
                          title: Text(
                            p.name,
                            style: TextStyle(
                              decoration: isInactive ? TextDecoration.lineThrough : null,
                            ),
                          ),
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
                              if (soonestExpiry != null) ...[
                                const SizedBox(width: 12),
                                Text(
                                  isExpired
                                      ? 'Expired'
                                      : isExpiringSoon
                                          ? 'Expires ${formatDate(soonestExpiry)}'
                                          : 'Exp: ${formatDate(soonestExpiry)}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: isExpired
                                        ? Colors.red
                                        : isExpiringSoon
                                            ? Colors.amber.shade700
                                            : Theme.of(context).colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (isZeroPrice && !isInactive)
                                Chip(
                                  label: const Text('No price', style: TextStyle(fontSize: 11)),
                                  backgroundColor: Theme.of(context).brightness == Brightness.dark
                                      ? Colors.red.shade900
                                      : Colors.red.shade50,
                                  padding: EdgeInsets.zero,
                                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                              if (isInactive)
                                Chip(
                                  label: const Text('Inactive', style: TextStyle(fontSize: 11)),
                                  backgroundColor: Theme.of(context).brightness == Brightness.dark
                                      ? Colors.grey.shade800
                                      : Colors.grey.shade100,
                                  padding: EdgeInsets.zero,
                                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                            ],
                          ),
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
