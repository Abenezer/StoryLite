import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class OperatorDashboard extends StatelessWidget {
  const OperatorDashboard({super.key});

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
