import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/database/database.dart';
import '../../../core/utils/date_format.dart';
import '../../products/application/product_service.dart';

class OperatorDashboard extends StatefulWidget {
  const OperatorDashboard({super.key});

  @override
  State<OperatorDashboard> createState() => _OperatorDashboardState();
}

class _OperatorDashboardState extends State<OperatorDashboard> {
  List<ProductWithStock> _lowStock = [];
  List<ProductData> _expiring = [];
  bool _loadingAlerts = true;

  @override
  void initState() {
    super.initState();
    _loadAlerts();
  }

  Future<void> _loadAlerts() async {
    final db = context.read<AppDatabase>();
    final productService = ProductService(db);
    final lowStock = await productService.getLowStockProducts();
    final expiring = await productService.getExpiringProducts();
    if (mounted) {
      setState(() {
        _lowStock = lowStock;
        _expiring = expiring;
        _loadingAlerts = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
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
        if (!_loadingAlerts) ...[
          if (_lowStock.isNotEmpty || _expiring.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text('Alerts', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
          ],
          if (_lowStock.isNotEmpty) ...[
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
                    ..._lowStock.take(3).map((p) => ListTile(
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
          ],
          if (_expiring.isNotEmpty) ...[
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
                        const Text('Expiring Soon', style: TextStyle(fontWeight: FontWeight.w600)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ..._expiring.take(3).map((p) => ListTile(
                          dense: true,
                          title: Text(p.name),
                          trailing: Text(
                            p.expiryDate != null ? formatDate(p.expiryDate!) : '',
                            style: TextStyle(color: Colors.red.shade400),
                          ),
                          onTap: () => context.push('/products/${p.id}'),
                        )),
                  ],
                ),
              ),
            ),
          ],
        ],
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Quick Links', style: Theme.of(context).textTheme.titleMedium),
          ],
        ),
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
      ],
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
