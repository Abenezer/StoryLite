import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/database/database.dart';
import '../../../core/services/outbox_service.dart';
import '../../../core/services/session_provider.dart';
import '../../products/application/product_service.dart';
import '../application/stock_service.dart';

class StockAdjustmentScreen extends StatefulWidget {
  final String productId;

  const StockAdjustmentScreen({super.key, required this.productId});

  @override
  State<StockAdjustmentScreen> createState() => _StockAdjustmentScreenState();
}

class _StockAdjustmentScreenState extends State<StockAdjustmentScreen> {
  final _quantityController = TextEditingController();
  final _reasonController = TextEditingController();
  ProductData? _product;
  double _quantityOnHand = 0;
  List<StockMovementData> _movements = [];
  bool _loading = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final db = context.read<AppDatabase>();
    final productService = ProductService(db);
    final outboxService = OutboxService(db);
    final stockService = StockService(db, outboxService);

    final product = await productService.getProduct(widget.productId);
    final quantityOnHand = await stockService.getQuantityOnHand(
      widget.productId,
    );
    final movements = await stockService.getMovements(widget.productId);

    if (mounted) {
      setState(() {
        _product = product;
        _quantityOnHand = quantityOnHand;
        _movements = movements;
        _loading = false;
      });
    }
  }

  Future<void> _submit() async {
    final qtyText = _quantityController.text.trim();
    if (qtyText.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Enter a quantity change')));
      return;
    }

    final qty = double.tryParse(qtyText);
    if (qty == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Enter a valid number')));
      return;
    }

    final reason = _reasonController.text.trim();
    if (reason.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Enter a reason')));
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final db = context.read<AppDatabase>();
      final outboxService = OutboxService(db);
      final stockService = StockService(db, outboxService);
      final session = context.read<SessionProvider>();

      await stockService.adjustStock(
        createdBy: session.userId ?? '',
        productId: widget.productId,
        quantityChange: qty,
        reason: reason,
      );

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Stock adjusted')));
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _product?.name ?? '',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  'Current stock: $_quantityOnHand',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _quantityController,
          decoration: const InputDecoration(
            labelText: 'Quantity Change',
            hintText: 'e.g. +5 or -3',
          ),
          keyboardType: const TextInputType.numberWithOptions(
            decimal: true,
            signed: true,
          ),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _reasonController,
          decoration: const InputDecoration(
            labelText: 'Reason',
            hintText: 'e.g. Damaged, recount, expired',
          ),
          maxLines: 2,
        ),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: _isSubmitting ? null : _submit,
          child: _isSubmitting
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Adjust Stock'),
        ),
        const SizedBox(height: 24),
        Text(
          'Movement History',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        if (_movements.isEmpty)
          const Text('No movements yet')
        else
          ..._movements.map((m) {
            final sign = m.quantityChange >= 0 ? '+' : '';
            final color = m.quantityChange >= 0 ? Colors.green : Colors.red;

            return ListTile(
              dense: true,
              leading: Icon(
                m.quantityChange >= 0
                    ? Icons.arrow_upward
                    : Icons.arrow_downward,
                color: color,
              ),
              title: Text('$sign${m.quantityChange} (${m.type})'),
              subtitle: Text(m.createdAt.toString().substring(0, 16)),
            );
          }),
      ],
    );
  }
}
