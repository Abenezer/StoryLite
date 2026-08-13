import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../app/route_observer.dart';
import '../../../core/database/database.dart';
import '../../../core/services/outbox_service.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/utils/money.dart';
import '../../products/application/product_service.dart';
import '../application/receiving_service.dart';

class ReceiptListScreen extends StatefulWidget {
  const ReceiptListScreen({super.key});

  @override
  State<ReceiptListScreen> createState() => _ReceiptListScreenState();
}

class _ReceiptListScreenState extends State<ReceiptListScreen> with RouteAware {
  List<ReceivingData> _receipts = [];
  final Map<String, int> _receiptTotals = {};
  bool _loading = true;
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
    _loadReceipts();
  }

  @override
  void initState() {
    super.initState();
    _loadReceipts();
  }

  Future<void> _loadReceipts() async {
    final db = context.read<AppDatabase>();
    final outboxService = OutboxService(db);
    final receivingService =
        ReceivingService(db, outboxService, ProductService(db));

    final receipts = await receivingService.getReceivings();

    final totals = <String, int>{};
    for (final receipt in receipts) {
      final items = await receivingService.getReceivingItems(receipt.id);
      final sum = items.fold<int>(0, (acc, it) => acc + (it.costPrice * it.quantity).round());
      totals[receipt.id] = sum;
    }

    if (mounted) {
      setState(() {
        _receipts = receipts;
        _receiptTotals..clear()..addAll(totals);
        _loading = false;
      });
    }
  }

  static String _dayKey(DateTime dt) {
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
  }

  List<_DayGroup<ReceivingData>> _groupByDay() {
    final groups = <String, List<ReceivingData>>{};
    final order = <String>[];
    for (final receipt in _receipts) {
      final date = receipt.receiptDate ?? receipt.createdAt;
      final key = _dayKey(date);
      if (!groups.containsKey(key)) {
        groups[key] = [];
        order.add(key);
      }
      groups[key]!.add(receipt);
    }
    return order.map((key) => _DayGroup(key, groups[key]!)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final Widget content;
    if (_loading) {
      content = const Center(child: CircularProgressIndicator());
    } else if (_receipts.isEmpty) {
      content = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('No receipts yet', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text('Received items will appear here',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    )),
          ],
        ),
      );
    } else {
      final groups = _groupByDay();
      content = ListView(
        children: [
          for (final group in groups) ...[
            _buildDayHeader(context, group),
            for (final receipt in group.items) _buildReceiptRow(context, receipt),
            const Divider(height: 8),
          ],
        ],
      );
    }

    return Stack(
      children: [
        content,
        Positioned(
          right: 16,
          bottom: 16,
          child: FloatingActionButton.extended(
            heroTag: 'new-receipt-fab',
            onPressed: () => context.push('/receiving/new'),
            icon: const Icon(Icons.add),
            label: const Text('New Receipt'),
          ),
        ),
      ],
    );
  }

  Widget _buildDayHeader(BuildContext context, _DayGroup<ReceivingData> group) {
    final date = group.items.first.receiptDate ?? group.items.first.createdAt;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Text(
        formatDayHeader(context, date),
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildReceiptRow(BuildContext context, ReceivingData receipt) {
    final time = formatTime(receipt.receiptDate ?? receipt.createdAt);
    final total = _receiptTotals[receipt.id] ?? 0;
    final notes = receipt.notes;

    final List<String> lines = [time];
    if (notes != null && notes.trim().isNotEmpty) {
      lines.add(notes.replaceAll('\n', ' · '));
    }

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: Colors.teal.shade100,
        child: Icon(Icons.inventory_2, color: Colors.teal.shade800),
      ),
      title: Text(
        receipt.refNo,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(lines.join('\n'), maxLines: 2, overflow: TextOverflow.ellipsis),
      trailing: Text(
        formatEtb(total),
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      onTap: () => context.push('/receipts/${receipt.id}'),
    );
  }
}

/// A group of items sharing the same calendar day.
class _DayGroup<T> {
  final String key;
  final List<T> items;

  _DayGroup(this.key, this.items);
}
