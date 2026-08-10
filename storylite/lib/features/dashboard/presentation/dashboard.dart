import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/database/database.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/utils/money.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/outbox_service.dart';
import '../../../core/services/session_provider.dart';
import '../../products/application/product_service.dart';
import '../../sales/application/sale_service.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  int _todaySales = 0;
  int _todayRevenue = 0;
  int _todayCost = 0;
  int _zeroPriceProducts = 0;
  List<ProductWithStock> _lowStockProducts = [];
  List<ProductData> _expiringProducts = [];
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
    final expiring = await productService.getExpiringProducts();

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
        _zeroPriceProducts = zeroPriceList.length;
        _lowStockProducts = lowStock;
        _expiringProducts = expiring;
        _recentSales = sales.take(5).toList();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    final session = context.watch<SessionProvider>();
    final isOwner = session.userRole == 'owner';

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (isOwner) ..._buildOwnerSection(context),
        if (!isOwner) ..._buildOperatorSection(context),
        ..._buildAlertsSection(context),
        if (isOwner) ..._buildRecentSales(context),
        if (!isOwner) ..._buildQuickLinks(context),
      ],
    );
  }

  List<Widget> _buildOwnerSection(BuildContext context) {
    final todayProfit = _todayRevenue - _todayCost;

    return [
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
    ];
  }

  List<Widget> _buildOperatorSection(BuildContext context) {
    return [
      _ActionCard(
        icon: Icons.point_of_sale,
        title: 'New Sale',
        subtitle: 'Record a sale',
        color: Colors.green,
        onTap: () => context.push('/sales/new'),
      ),
      const SizedBox(height: 12),
      _ActionCard(
        icon: Icons.download_done,
        title: 'Receive Items',
        subtitle: 'Add stock to inventory',
        color: Colors.blue,
        onTap: () => context.push('/receiving/new'),
      ),
      const SizedBox(height: 12),
      _ActionCard(
        icon: Icons.inventory_2,
        title: 'Check Stock',
        subtitle: 'View current inventory',
        color: Colors.orange,
        onTap: () => context.push('/stock'),
      ),
    ];
  }

  List<Widget> _buildAlertsSection(BuildContext context) {
    final hasAlerts = _lowStockProducts.isNotEmpty || _expiringProducts.isNotEmpty;
    if (!hasAlerts) return [];

    return [
      const SizedBox(height: 24),
      Text('Alerts', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 8),
      if (_lowStockProducts.isNotEmpty)
        Card(
          color: Colors.orange.shade50,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.warning_amber, color: Colors.orange.shade700, size: 20),
                    const SizedBox(width: 8),
                    const Text('Low Stock', style: TextStyle(fontWeight: FontWeight.w600)),
                  ],
                ),
                const SizedBox(height: 8),
                ..._lowStockProducts.take(3).map((p) => ListTile(
                      dense: true,
                      title: Text(p.product.name),
                      trailing: Text(
                        '${p.quantityOnHand} ${p.unitSymbol}',
                        style: TextStyle(color: Colors.orange.shade700),
                      ),
                      onTap: () => context.push('/products/${p.product.id}'),
                    )),
              ],
            ),
          ),
        ),
      if (_expiringProducts.isNotEmpty) ...[
        const SizedBox(height: 12),
        Card(
          color: Colors.red.shade50,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.schedule, color: Colors.red.shade400, size: 20),
                    const SizedBox(width: 8),
                    const Text('Expiring', style: TextStyle(fontWeight: FontWeight.w600)),
                  ],
                ),
                const SizedBox(height: 8),
                ..._expiringProducts.take(5).map((p) {
                  final isExpired = p.expiryDate != null && p.expiryDate!.isBefore(DateTime.now());
                  return ListTile(
                    dense: true,
                    title: Text(p.name),
                    trailing: Text(
                      p.expiryDate != null ? (isExpired ? 'EXPIRED ${formatDate(p.expiryDate!)}' : formatDate(p.expiryDate!)) : '',
                      style: TextStyle(
                        color: isExpired ? Colors.red.shade700 : Colors.red.shade400,
                        fontWeight: isExpired ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                    onTap: () => context.push('/products/${p.id}'),
                  );
                }),
              ],
            ),
          ),
        ),
      ],
    ];
  }

  List<Widget> _buildRecentSales(BuildContext context) {
    return [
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
            subtitle: Text(formatDateTime(sale.createdAt)),
            onTap: () => context.push('/sales/${sale.id}'),
          );
        }),
    ];
  }

  List<Widget> _buildQuickLinks(BuildContext context) {
    return [
      const SizedBox(height: 24),
      Text('Quick Links', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 8),
      ListTile(
        leading: const Icon(Icons.receipt_long),
        title: const Text('Recent Sales'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('/sales'),
      ),
      ListTile(
        leading: const Icon(Icons.category),
        title: const Text('Products'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('/products'),
      ),
    ];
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

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color color;

  const _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: color.withAlpha(30),
                radius: 28,
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(subtitle,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            )),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: Theme.of(context).colorScheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
