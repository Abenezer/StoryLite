import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/database/database.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/outbox_service.dart';
import '../../../core/utils/money.dart';
import '../../products/application/product_service.dart';
import '../application/sale_service.dart';

class SaleListScreen extends StatefulWidget {
  const SaleListScreen({super.key});

  @override
  State<SaleListScreen> createState() => _SaleListScreenState();
}

class _SaleListScreenState extends State<SaleListScreen> {
  List<SaleData> _sales = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadSales();
  }

  Future<void> _loadSales() async {
    final db = context.read<AppDatabase>();
    final productService = ProductService(db);
    final outboxService = OutboxService(db);
    final saleService = SaleService(db, outboxService, productService, AuthService(db));
    final sales = await saleService.getSales();
    if (mounted) setState(() { _sales = sales; _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    if (_sales.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('No sales yet', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text('Create your first sale to get started',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    )),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: _sales.length,
      itemBuilder: (context, index) {
        final sale = _sales[index];
        final isVoided = sale.saleStatus == 'voided';
        final time = '${sale.createdAt.hour.toString().padLeft(2, '0')}:${sale.createdAt.minute.toString().padLeft(2, '0')}';

        return ListTile(
          leading: CircleAvatar(
            backgroundColor: isVoided
                ? Colors.red.shade100
                : Colors.green.shade100,
            child: Icon(
              isVoided ? Icons.cancel : Icons.receipt_long,
              color: isVoided ? Colors.red : Colors.green,
            ),
          ),
          title: Row(
            children: [
              Text(
                formatEtb(sale.totalAmount),
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  decoration: isVoided ? TextDecoration.lineThrough : null,
                ),
              ),
              if (isVoided) ...[
                const SizedBox(width: 8),
                Chip(
                  label: const Text('Voided', style: TextStyle(fontSize: 10)),
                  backgroundColor: Colors.red.shade50,
                  padding: EdgeInsets.zero,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ],
            ],
          ),
          subtitle: Text(time),
          onTap: () => context.push('/sales/${sale.id}'),
        );
      },
    );
  }
}
