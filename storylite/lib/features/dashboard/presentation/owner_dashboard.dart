import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/database/database.dart';
import '../../../core/utils/money.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/outbox_service.dart';
import '../../products/application/product_service.dart';
import '../../sales/application/sale_service.dart';

class OwnerDashboard extends StatefulWidget {
  const OwnerDashboard({super.key});

  @override
  State<OwnerDashboard> createState() => _OwnerDashboardState();
}

class _OwnerDashboardState extends State<OwnerDashboard> {
  int _todaySales = 0;
  int _todayRevenue = 0;
  int _todayCost = 0;
  int _totalProducts = 0;
  int _zeroPriceProducts = 0;
  List<ProductWithStock> _lowStockProducts = [];
  List<SaleData> _recentSales = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    final db = context.read<AppDatabase>();
    final productService = ProductService(db);
    final outboxService = OutboxService(db);
    final authService = AuthService(db);
    final saleService = SaleService(db, outboxService, productService, authService);

    final allProducts = await productService.getProductsWithStock();
    final zeroPriceList = await productService.getZeroPriceProducts();
    final sales = await saleService.getSales();

    final today = DateTime.now();
    final todaySales = sales.where((s) {
      final sDate = s.createdAt;
      return sDate.year == today.year && sDate.month == today.month && sDate.day == today.day;
    }).toList();

    int revenue = 0;
    int cost = 0;
    for (final sale in todaySales) {
      if (sale.saleStatus == 'active') {
        revenue += sale.totalAmount;
        final items = await saleService.getSaleItems(sale.id);
        for (final item in items) {
          cost += item.costPrice * item.quantity.toInt();
        }
      }
    }

    final lowStock = allProducts.where((p) {
      return p.product.lowStockThreshold != null &&
          p.quantityOnHand <= p.product.lowStockThreshold!;
    }).toList();

    if (mounted) {
      setState(() {
        _todaySales = todaySales.where((s) => s.saleStatus == 'active').length;
        _todayRevenue = revenue;
        _todayCost = cost;
        _totalProducts = allProducts.length;
        _zeroPriceProducts = zeroPriceList.length;
        _lowStockProducts = lowStock;
        _recentSales = sales.take(5).toList();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    final todayProfit = _todayRevenue - _todayCost;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Today', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        Row(
          children: [
            _StatCard(label: 'Sales', value: '$_todaySales'),
            const SizedBox(width: 12),
            _StatCard(label: 'Revenue', value: formatEtb(_todayRevenue)),
            const SizedBox(width: 12),
            _StatCard(label: 'Profit', value: formatEtb(todayProfit)),
          ],
        ),
        const SizedBox(height: 24),
        if (_zeroPriceProducts > 0)
          Card(
            color: Colors.red.shade50,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber, color: Colors.red),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '$_zeroPriceProducts products without selling price',
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 16),
        if (_lowStockProducts.isNotEmpty) ...[
          Text('Low Stock', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: _lowStockProducts.map((p) => ListTile(
                    dense: true,
                    title: Text(p.product.name),
                    trailing: Text(
                      '${p.quantityOnHand} ${p.unitSymbol}',
                      style: TextStyle(color: Colors.orange.shade700),
                    ),
                    onTap: () => context.push('/products/${p.product.id}'),
                  )).toList(),
            ),
          ),
          const SizedBox(height: 24),
        ],
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Recent Sales', style: Theme.of(context).textTheme.titleMedium),
            TextButton(onPressed: () => context.push('/sales'), child: const Text('View All')),
          ],
        ),
        if (_recentSales.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text('No sales recorded yet'),
          )
        else
          ..._recentSales.map((sale) {
            final isVoided = sale.saleStatus == 'voided';
            return ListTile(
              leading: CircleAvatar(
                backgroundColor: isVoided ? Colors.red.shade100 : Colors.green.shade100,
                child: Icon(
                  isVoided ? Icons.cancel : Icons.receipt_long,
                  color: isVoided ? Colors.red : Colors.green,
                  size: 20,
                ),
              ),
              title: Text(
                formatEtb(sale.totalAmount),
                style: TextStyle(
                  decoration: isVoided ? TextDecoration.lineThrough : null,
                ),
              ),
              subtitle: Text(
                '${sale.createdAt.hour.toString().padLeft(2, '0')}:${sale.createdAt.minute.toString().padLeft(2, '0')}',
              ),
              onTap: () => context.push('/sales/${sale.id}'),
            );
          }),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;

  const _StatCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      )),
              const SizedBox(height: 4),
              Text(value,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      )),
            ],
          ),
        ),
      ),
    );
  }
}
