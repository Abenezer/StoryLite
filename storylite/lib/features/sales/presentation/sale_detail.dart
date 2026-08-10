import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/database/database.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/outbox_service.dart';
import '../../../core/utils/money.dart';
import '../../products/application/product_service.dart';
import '../application/sale_service.dart';

class SaleDetailScreen extends StatefulWidget {
  final String saleId;

  const SaleDetailScreen({super.key, required this.saleId});

  @override
  State<SaleDetailScreen> createState() => _SaleDetailScreenState();
}

class _SaleDetailScreenState extends State<SaleDetailScreen> {
  SaleData? _sale;
  List<SaleItemData> _items = [];
  bool _loading = true;
  bool _isVoiding = false;

  @override
  void initState() {
    super.initState();
    _loadSale();
  }

  Future<void> _loadSale() async {
    final db = context.read<AppDatabase>();
    final productService = ProductService(db);
    final outboxService = OutboxService(db);
    final saleService = SaleService(db, outboxService, productService, AuthService(db));

    final sale = await saleService.getSale(widget.saleId);
    final items = await saleService.getSaleItems(widget.saleId);

    if (mounted) setState(() { _sale = sale; _items = items; _loading = false; });
  }

  Future<void> _voidSale() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Void Sale'),
        content: Text('Void sale ${_sale!.refNo}? Stock will be restored.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Void', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isVoiding = true);

    try {
      final db = context.read<AppDatabase>();
      final productService = ProductService(db);
      final outboxService = OutboxService(db);
      final saleService = SaleService(db, outboxService, productService, AuthService(db));

      await saleService.voidSale(widget.saleId);
      await _loadSale();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sale voided, stock restored')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isVoiding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_sale == null) return const Center(child: Text('Sale not found'));

    final isVoided = _sale!.saleStatus == 'voided';
    final totalCogs = _items.fold<int>(0, (sum, item) => sum + item.cogs);
    final grossProfit = _sale!.totalAmount - totalCogs;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          color: isVoided
              ? Colors.red.shade50
              : Theme.of(context).colorScheme.primaryContainer,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _sale!.refNo,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      decoration: isVoided ? TextDecoration.lineThrough : null,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                formatEtb(_sale!.totalAmount),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: isVoided ? Colors.red : null,
                    ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _buildMetricChip(context, 'COGS', formatEtb(totalCogs), Colors.orange),
                  const SizedBox(width: 12),
                  _buildMetricChip(context, 'Profit', formatEtb(grossProfit),
                      grossProfit >= 0 ? Colors.green : Colors.red),
                ],
              ),
              if (isVoided) ...[
                const SizedBox(height: 4),
                const Chip(label: Text('Voided'), backgroundColor: Colors.white),
              ],
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: _items.length,
            itemBuilder: (context, index) {
              final item = _items[index];
              return ListTile(
                title: Text(item.productName),
                subtitle: Text(
                  '${item.quantity} ${item.unitSymbol} x ${formatEtb(item.unitPrice)} = ${formatEtb(item.subtotal)}  |  Cost: ${formatEtb(item.cogs)}',
                ),
              );
            },
          ),
        ),
        if (!isVoided)
          Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton.icon(
              onPressed: _isVoiding ? null : _voidSale,
              icon: _isVoiding
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.cancel, color: Colors.red),
              label: const Text('Void Sale'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade50,
                foregroundColor: Colors.red,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildMetricChip(BuildContext context, String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(6),
      ),
      child: RichText(
        text: TextSpan(
          style: Theme.of(context).textTheme.bodySmall,
          children: [
            TextSpan(text: '$label ', style: TextStyle(color: color.withAlpha(200))),
            TextSpan(text: value, style: TextStyle(color: color, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
