import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../app/route_observer.dart';
import '../../../core/database/database.dart';
import '../../../core/services/outbox_service.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/utils/money.dart';
import '../../items/application/item_service.dart';
import '../application/receiving_service.dart';

class ReceivingListScreen extends StatefulWidget {
  const ReceivingListScreen({super.key});

  @override
  State<ReceivingListScreen> createState() => _ReceivingListScreenState();
}

class _ReceivingListScreenState extends State<ReceivingListScreen> with RouteAware {
  List<ReceivingData> _receivings = [];
  final Map<String, int> _receivingTotals = {};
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
    _loadReceivings();
  }

  @override
  void initState() {
    super.initState();
    _loadReceivings();
  }

  Future<void> _loadReceivings() async {
    final db = context.read<AppDatabase>();
    final outboxService = OutboxService(db);
    final receivingService =
        ReceivingService(db, outboxService, ItemService(db));

    final receivings = await receivingService.getReceivings();

    final totals = <String, int>{};
    for (final receiving in receivings) {
      final items = await receivingService.getReceivingItems(receiving.id);
      final sum = items.fold<int>(0, (acc, it) => acc + (it.costPrice * it.quantity).round());
      totals[receiving.id] = sum;
    }

    if (mounted) {
      setState(() {
        _receivings = receivings;
        _receivingTotals..clear()..addAll(totals);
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
    for (final receiving in _receivings) {
      final date = receiving.receivingDate ?? receiving.createdAt;
      final key = _dayKey(date);
      if (!groups.containsKey(key)) {
        groups[key] = [];
        order.add(key);
      }
      groups[key]!.add(receiving);
    }
    return order.map((key) => _DayGroup(key, groups[key]!)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final Widget content;
    if (_loading) {
      content = const Center(child: CircularProgressIndicator());
    } else if (_receivings.isEmpty) {
      content = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('No receiving yet', style: Theme.of(context).textTheme.titleMedium),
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
            for (final receiving in group.items) _buildReceivingRow(context, receiving),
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
            heroTag: 'new-receiving-fab',
            onPressed: () => context.push('/receiving/new'),
            icon: const Icon(Icons.add),
            label: const Text('New Receiving'),
          ),
        ),
      ],
    );
  }

  Widget _buildDayHeader(BuildContext context, _DayGroup<ReceivingData> group) {
    final date = group.items.first.receivingDate ?? group.items.first.createdAt;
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

  Widget _buildReceivingRow(BuildContext context, ReceivingData receiving) {
    final time = formatTime(receiving.receivingDate ?? receiving.createdAt);
    final total = _receivingTotals[receiving.id] ?? 0;
    final notes = receiving.notes;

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
        receiving.refNo,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(lines.join('\n'), maxLines: 2, overflow: TextOverflow.ellipsis),
      trailing: Text(
        formatEtb(total),
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      onTap: () => context.push('/receiving/${receiving.id}'),
    );
  }
}

/// A group of items sharing the same calendar day.
class _DayGroup<T> {
  final String key;
  final List<T> items;

  _DayGroup(this.key, this.items);
}
