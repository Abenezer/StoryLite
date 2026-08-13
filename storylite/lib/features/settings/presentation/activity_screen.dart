import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/database/database.dart';
import '../../../core/services/activity_service.dart';
import '../../../core/utils/date_format.dart';
import '../../../l10n/app_localizations.dart';

const _allEventTypes = <String>[
  'sale_created',
  'sale_voided',
  'receiving_created',
  'stock_adjusted',
  'product_created',
  'product_updated',
  'category_created',
  'unit_created',
  'user_created',
  'user_deleted',
];

class ActivityScreen extends StatefulWidget {
  const ActivityScreen({super.key});

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  List<ActivityItem> _items = [];
  String? _filter;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final db = context.read<AppDatabase>();
    final items = await ActivityService(db).getActivity(eventType: _filter);
    if (mounted) {
      setState(() {
        _items = items.reversed.toList();
        _loading = false;
      });
    }
  }

  void _setFilter(String? filter) {
    setState(() => _loading = true);
    _filter = filter;
    _load();
  }

  String _label(AppLocalizations l10n, String eventType) {
    switch (eventType) {
      case 'sale_created':
        return l10n.eventSaleCreated;
      case 'sale_voided':
        return l10n.eventSaleVoided;
      case 'receiving_created':
        return l10n.eventReceivingCreated;
      case 'stock_adjusted':
        return l10n.eventStockAdjusted;
      case 'product_created':
        return l10n.eventProductCreated;
      case 'product_updated':
        return l10n.eventProductUpdated;
      case 'category_created':
        return l10n.eventCategoryCreated;
      case 'unit_created':
        return l10n.eventUnitCreated;
      case 'user_created':
        return l10n.eventUserCreated;
      case 'user_deleted':
        return l10n.eventUserDeleted;
      default:
        return eventType;
    }
  }

  IconData _icon(String eventType) {
    switch (eventType) {
      case 'sale_created':
        return Icons.point_of_sale;
      case 'sale_voided':
        return Icons.undo;
      case 'receiving_created':
        return Icons.move_to_inbox;
      case 'stock_adjusted':
        return Icons.tune;
      case 'product_created':
        return Icons.inventory_2;
      case 'product_updated':
        return Icons.edit;
      case 'category_created':
        return Icons.folder;
      case 'unit_created':
        return Icons.straighten;
      case 'user_created':
        return Icons.person_add;
      case 'user_deleted':
        return Icons.person_remove;
      default:
        return Icons.history;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      children: [
        SizedBox(
          height: 56,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: ChoiceChip(
                  label: Text(l10n.allEvents),
                  selected: _filter == null,
                  onSelected: (_) => _setFilter(null),
                ),
              ),
              for (final type in _allEventTypes)
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: ChoiceChip(
                    label: Text(_label(l10n, type)),
                    selected: _filter == type,
                    onSelected: (_) => _setFilter(type),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _items.isEmpty
                  ? Center(
                      child: Text(_filter == null
                          ? l10n.noActivityYet
                          : l10n.noActivityMatches),
                    )
                  : ListView.builder(
                      itemCount: _items.length,
                      itemBuilder: (context, index) {
                        final item = _items[index];
                        final l10n = AppLocalizations.of(context);
                        final subtitleParts = <String>[
                          if (item.actorName != null) item.actorName!,
                          if (item.deviceId != null)
                            l10n.deviceLabel(item.deviceId!),
                          if (item.refNo != null) item.refNo!,
                        ];
                        return ListTile(
                          leading: Icon(_icon(item.eventType)),
                          title: Text(_label(l10n, item.eventType)),
                          subtitle: subtitleParts.isEmpty
                              ? null
                              : Text(subtitleParts.join(' · ')),
                          trailing: Text(
                            formatDateTime(item.createdAt),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }
}
