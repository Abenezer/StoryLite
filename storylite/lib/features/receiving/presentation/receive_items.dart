import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/database/database.dart';
import '../../../core/services/counterparty_service.dart';
import '../../../core/services/outbox_service.dart';
import '../../../core/services/session_provider.dart';
import '../../../core/utils/breakpoints.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/utils/money.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/utils/ui_error.dart';
import '../../../core/widgets/counterparty_field.dart';
import '../../../core/widgets/side_panel.dart';
import '../../items/application/item_service.dart';
import '../application/receiving_service.dart';

/// Point-of-receiving style workflow for StoryLite.
///
/// Items are selected from a searchable list, quantities entered via a
/// focused numeric field, and the whole receiving is posted from a draggable
/// review sheet - mirroring the new Sales POS experience.
class ReceiveItemsScreen extends StatefulWidget {
  const ReceiveItemsScreen({super.key});

  @override
  State<ReceiveItemsScreen> createState() => _ReceiveItemsScreenState();
}

class _ReceiveItemsScreenState extends State<ReceiveItemsScreen> {
  final _receiving = _ReceivingController();
  final ValueNotifier<bool> _submitting = ValueNotifier(false);

  List<ItemWithStock> _allItems = [];
  List<ItemWithStock> _frequent = [];
  bool _loading = true;
  String _search = '';
  DateTime _receivingDate = DateTime.now();
  final TextEditingController _supplierController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _receiving.dispose();
    _submitting.dispose();
    _supplierController.dispose();
    super.dispose();
  }

  Future<List<String>> _searchSuppliers(String query) async {
    if (!mounted) return const [];
    final db = context.read<AppDatabase>();
    final results = await CounterpartyService(db).searchSuppliers(query);
    return results.map((s) => s.name).toList();
  }

  Future<void> _load() async {
    _receiving.clear();
    setState(() => _loading = true);
    final db = context.read<AppDatabase>();
    final itemService = ItemService(db);

    final results = await Future.wait([
      itemService.getItemsWithStock(),
      itemService.getFrequentlyReceivedItems(),
    ]);

    if (!mounted) return;
    setState(() {
      _allItems = results[0];
      _frequent = results[1];
      _loading = false;
    });
  }

  List<ItemWithStock> get _visibleItems {
    final q = _search.trim().toLowerCase();
    if (q.isEmpty) return _allItems;
    return _allItems.where((p) {
      return p.item.name.toLowerCase().contains(q);
    }).toList();
  }

  ItemWithStock? _itemById(String itemId) {
    for (final p in _allItems) {
      if (p.item.id == itemId) return p;
    }
    return null;
  }

  String _unitBreakdown() {
    final bySymbol = <String, double>{};
    for (final id in _receiving.itemIds) {
      final item = _itemById(id);
      if (item == null) continue;
      final qty = _receiving.quantityOf(id);
      if (qty <= 0) continue;
      final symbol = item.unitSymbol;
      bySymbol[symbol] = (bySymbol[symbol] ?? 0) + qty;
    }
    final symbols = bySymbol.keys.toList()..sort();
    return symbols
        .map((s) => '${_formatQty(bySymbol[s]!)} $s')
        .join(' · ');
  }

  /// Focused numeric entry: bottom sheet on narrow screens, centered dialog
  /// on desktop where sheets feel out of place.
  Future<T?> _showFocusedEntry<T>({required WidgetBuilder builder}) {
    final wide = MediaQuery.sizeOf(context).width >= kDesktopBreakpoint;
    if (wide) {
      return showDialog<T>(
        context: context,
        builder: (dialogContext) => Dialog(child: builder(dialogContext)),
      );
    }
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      enableDrag: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      showDragHandle: true,
      builder: builder,
    );
  }

  void _openQuantityEntry(ItemWithStock item) {
    final already = _receiving.quantityOf(item.item.id);
    final sessionCost = _receiving.costPriceOf(item.item.id);
    _showFocusedEntry(
      builder: (entryContext) {
        return _QuantitySheet(
          item: item,
          initialQuantity: already,
          initialCostPrice:
              sessionCost > 0 ? sessionCost : item.item.costPrice,
          initialExpiryDate: _receiving.expiryDateOf(item.item.id),
          onConfirm: (qty, costPrice, expiryDate) {
            _receiving.setEntry(
              item.item.id,
              qty,
              costPrice,
              expiryDate: expiryDate,
            );
            Navigator.of(entryContext).pop();
          },
        );
      },
    );
  }

  Future<void> _postReceiving({required bool stayOnScreen}) async {
    final items = <ReceivingInput>[];
    for (final id in _receiving.itemIds) {
      final item = _itemById(id);
      if (item == null) continue;
      final qty = _receiving.quantityOf(id);
      if (qty <= 0) continue;
      items.add(ReceivingInput(
        itemId: item.item.id,
        unitId: item.item.unitId,
        quantity: qty,
        costPrice: _receiving.costPriceOf(id),
        expiryDate: _receiving.expiryDateOf(id),
      ));
    }

    if (items.isEmpty) return;

    _submitting.value = true;
    final session = context.read<SessionProvider>();
    try {
      final db = context.read<AppDatabase>();
      final outboxService = OutboxService(db);
      final receivingService = ReceivingService(db, outboxService, ItemService(db));

      await receivingService.receiveItems(
        createdBy: session.userId ?? '',
        items: items,
        supplier: _supplierController.text,
        receivingDate: _receivingDate,
      );

      if (!mounted) return;

      if (stayOnScreen) {
        // Desktop panel flow: reset the session for the next receiving and
        // reload stock so on-hand figures stay accurate.
        _submitting.value = false;
        _receiving.clear();
        _supplierController.clear();
        setState(() => _receivingDate = DateTime.now());
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).itemsReceivedSuccessfully)),
        );
        _load();
      } else {
        // Deliberately no `_receiving.clear()` here: the screen is popped right
        // below, so the receiving session (a ChangeNotifier the review sheet's
        // AnimatedBuilder listens to) dies with this State. Clearing it before
        // the pops would notify during teardown and race the route disposal.
        if (!mounted) return;
        Navigator.of(context).pop(); // close review sheet
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).itemsReceivedSuccessfully)),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        _submitting.value = false;
        if (!stayOnScreen) Navigator.of(context).pop(); // close review sheet
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(localizedErrorMessage(AppLocalizations.of(context), e))),
        );
      }
    }
  }

  void _panelIncrement(ItemWithStock item) {
    _receiving.setQuantity(item.item.id, _receiving.quantityOf(item.item.id) + 1);
  }

  void _panelDecrement(ItemWithStock item) {
    final qty = _receiving.quantityOf(item.item.id);
    if (qty <= 1) {
      _receiving.remove(item.item.id);
    } else {
      _receiving.setQuantity(item.item.id, qty - 1);
    }
  }

  /// Inline qty commit from the desktop receiving panel. Returns the canonical
  /// field text; invalid input reverts, zero or less removes the line.
  String _panelQuantityCommit(ItemWithStock item, String raw) {
    final parsed = double.tryParse(raw.trim());
    if (parsed == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).enterValidQuantity)),
      );
      return _formatQty(_receiving.quantityOf(item.item.id));
    }
    if (parsed <= 0) {
      _receiving.remove(item.item.id);
      return '0';
    }
    _receiving.setQuantity(item.item.id, parsed);
    return _formatQty(parsed);
  }

  /// Inline unit-cost commit from the desktop receiving panel. Clearing the
  /// field resets the cost to 0; invalid input reverts.
  String _panelCostCommit(ItemWithStock item, String raw) {
    final text = raw.trim();
    if (text.isEmpty) {
      _receiving.setCostPrice(item.item.id, 0);
      return '0';
    }
    final parsed = double.tryParse(text);
    if (parsed == null || parsed < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).enterValidCostPrice)),
      );
      return _priceDisplay(_receiving.costPriceOf(item.item.id));
    }
    final minor = toMinorUnits(parsed);
    _receiving.setCostPrice(item.item.id, minor);
    return _priceDisplay(minor);
  }

  Future<void> _panelPickExpiry(ItemWithStock item) async {
    final current = _receiving.expiryDateOf(item.item.id);
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );
    if (picked == null) return;
    _receiving.setEntry(
      item.item.id,
      _receiving.quantityOf(item.item.id),
      _receiving.costPriceOf(item.item.id),
      expiryDate: picked,
    );
  }

  void _panelClearExpiry(ItemWithStock item) {
    _receiving.setEntry(
      item.item.id,
      _receiving.quantityOf(item.item.id),
      _receiving.costPriceOf(item.item.id),
    );
  }

  void _openReview() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      enableDrag: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      showDragHandle: true,
      builder: (sheetContext) {
        return _ReviewSheet(
          receiving: _receiving,
          itemById: _itemById,
          submitting: _submitting,
          onEditQuantity: _openQuantityEntry,
          onRemove: (item) async {
            _receiving.remove(item.item.id);
          },
          onPost: () => _postReceiving(stayOnScreen: false),
          supplierController: _supplierController,
          searchSuppliers: _searchSuppliers,
          receivingDate: _receivingDate,
          onReceivingDateChanged: (date) {
            setState(() => _receivingDate = date);
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= kDesktopBreakpoint;
    return ListenableBuilder(
      listenable: _receiving,
      builder: (context, _) {
        if (wide) {
          return Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    _buildSearchBar(),
                    Expanded(child: _buildBody()),
                  ],
                ),
              ),
              SidePanel(
                child: _ReceivingPanel(
                  receiving: _receiving,
                  itemById: _itemById,
                  submitting: _submitting,
                  supplierController: _supplierController,
                  searchSuppliers: _searchSuppliers,
                  receivingDate: _receivingDate,
                  onReceivingDateChanged: (date) =>
                      setState(() => _receivingDate = date),
                  onIncrement: _panelIncrement,
                  onDecrement: _panelDecrement,
                  onQuantityCommit: _panelQuantityCommit,
                  onCostCommit: _panelCostCommit,
                  onPickExpiry: _panelPickExpiry,
                  onClearExpiry: _panelClearExpiry,
                  onRemove: (item) => _receiving.remove(item.item.id),
                  onPost: () => _postReceiving(stayOnScreen: true),
                ),
              ),
            ],
          );
        }

        final hasItems = _receiving.isNotEmpty;
        return Column(
          children: [
            _buildSearchBar(),
            Expanded(child: _buildBody()),
            if (hasItems)
              _StickyReceivingBar(
                cartItemCount: _receiving.itemIds.length,
                unitBreakdown: _unitBreakdown(),
                totalAmount: _receiving.totalAmount,
                onTap: _openReview,
              ),
          ],
        );
      },
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: TextField(
        onChanged: (v) => setState(() => _search = v),
        decoration: InputDecoration(
          hintText: AppLocalizations.of(context).searchItemHint,
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _search.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () => setState(() => _search = ''),
                )
              : null,
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) return const Center(child: CircularProgressIndicator());

    final visible = _visibleItems;
    final searching = _search.trim().isNotEmpty;

    return CustomScrollView(
      slivers: [
        if (!searching && _frequent.isNotEmpty)
          SliverToBoxAdapter(child: _buildFrequentSection()),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Text(
              searching
                  ? AppLocalizations.of(context).searchResults(visible.length)
                  : AppLocalizations.of(context).allItems,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ),
        if (visible.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Text(AppLocalizations.of(context).noItemsFound),
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.only(bottom: 16),
            sliver: SliverList.builder(
              itemCount: visible.length,
              itemBuilder: (context, index) =>
                  RepaintBoundary(child: _buildItemRow(visible[index])),
            ),
          ),
      ],
    );
  }

  Widget _buildFrequentSection() {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Text(
            AppLocalizations.of(context).frequentlyReceived,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        SizedBox(
          height: 120,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _frequent.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final item = _frequent[index];
              final addedQty = _receiving.quantityOf(item.item.id);
              final addedCost = _receiving.costPriceOf(item.item.id);
              return RepaintBoundary(
                child: _ReceiveCard(
                  item: item,
                  addedQty: addedQty,
                  addedCost: addedCost,
                  onReceive: () => _openQuantityEntry(item),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildItemRow(ItemWithStock item) {
    final wide = MediaQuery.sizeOf(context).width >= kDesktopBreakpoint;
    return wide ? _buildWideItemRow(item) : _buildMobileItemRow(item);
  }

  /// Desktop item row: single-line layout where the name has room beside the
  /// Receive/Edit action.
  Widget _buildWideItemRow(ItemWithStock item) {
    final p = item.item;
    final addedQty = _receiving.quantityOf(p.id);
    final addedCost = _receiving.costPriceOf(p.id);
    final outOfStock = item.quantityOnHand <= 0;
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: outOfStock
                ? theme.colorScheme.primaryContainer
                : theme.colorScheme.surfaceContainerHighest,
            child: const Icon(Icons.inventory_2_outlined),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                if (addedQty > 0)
                  Text(
                    AppLocalizations.of(context).stockAndAdded(
                      _formatQty(item.quantityOnHand),
                      item.unitSymbol,
                      _formatQty(addedQty),
                      formatEtb(addedCost),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  )
                else
                  Text(
                    AppLocalizations.of(context).stockCount(
                      item.quantityOnHand,
                      item.unitSymbol,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          addedQty > 0
              ? FilledButton.tonal(
                  onPressed: () => _openQuantityEntry(item),
                  style: FilledButton.styleFrom(
                    backgroundColor: theme.colorScheme.primaryContainer,
                    minimumSize: const Size(0, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  child: Text(AppLocalizations.of(context).edit),
                )
              : FilledButton.tonalIcon(
                  onPressed: () => _openQuantityEntry(item),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  icon: const Icon(Icons.download, size: 20),
                  label: Text(AppLocalizations.of(context).receive),
                ),
        ],
      ),
    );
  }

  /// Mobile item row: two lines so the name stays readable. The first line
  /// carries the title with the item description as a subtitle; the second
  /// line carries the stock summary beside the Receive/Edit action.
  Widget _buildMobileItemRow(ItemWithStock item) {
    final p = item.item;
    final addedQty = _receiving.quantityOf(p.id);
    final addedCost = _receiving.costPriceOf(p.id);
    final outOfStock = item.quantityOnHand <= 0;
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final description = p.description;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: outOfStock
                    ? theme.colorScheme.primaryContainer
                    : theme.colorScheme.surfaceContainerHighest,
                child: const Icon(Icons.inventory_2_outlined),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                    if (description != null && description.isNotEmpty)
                      Text(
                        description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  addedQty > 0
                      ? l10n.stockAndAdded(
                          _formatQty(item.quantityOnHand),
                          item.unitSymbol,
                          _formatQty(addedQty),
                          formatEtb(addedCost),
                        )
                      : l10n.stockCount(
                          item.quantityOnHand,
                          item.unitSymbol,
                        ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: addedQty > 0
                        ? theme.colorScheme.primary
                        : theme.colorScheme.onSurfaceVariant,
                    fontWeight: addedQty > 0 ? FontWeight.w600 : null,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              addedQty > 0
                  ? FilledButton.tonal(
                      onPressed: () => _openQuantityEntry(item),
                      style: FilledButton.styleFrom(
                        backgroundColor: theme.colorScheme.primaryContainer,
                        minimumSize: const Size(0, 40),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                      ),
                      child: Text(l10n.edit),
                    )
                  : FilledButton.tonalIcon(
                      onPressed: () => _openQuantityEntry(item),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 40),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                      ),
                      icon: const Icon(Icons.download, size: 20),
                      label: Text(l10n.receive),
                    ),
            ],
          ),
        ],
      ),
    );
  }
}

/// An item line in the receiving session.
class _ReceivingEntry {
  double quantity;
  int costPrice; // ETB minor units (santim)
  DateTime? expiryDate;

  _ReceivingEntry({
    required this.quantity,
    required this.costPrice,
    this.expiryDate,
  });
}

/// Holds the receiving session quantities and costs and notifies listeners.
class _ReceivingController extends ChangeNotifier {
  final Map<String, _ReceivingEntry> _entries = {};

  bool get isNotEmpty => _entries.isNotEmpty;
  double get totalUnits =>
      _entries.values.fold(0, (sum, e) => sum + e.quantity);
  int get totalAmount =>
      _entries.values.fold(0, (sum, e) => sum + (e.costPrice * e.quantity).round());
  List<String> get itemIds => _entries.keys.toList(growable: false);

  double quantityOf(String itemId) =>
      _entries[itemId]?.quantity ?? 0;

  int costPriceOf(String itemId) => _entries[itemId]?.costPrice ?? 0;

  DateTime? expiryDateOf(String itemId) =>
      _entries[itemId]?.expiryDate;

  void setQuantity(String itemId, double qty) {
    final existing = _entries[itemId];
    if (qty <= 0) {
      _entries.remove(itemId);
    } else if (existing != null) {
      existing.quantity = qty;
    } else {
      _entries[itemId] = _ReceivingEntry(
        quantity: qty,
        costPrice: 0,
      );
    }
    notifyListeners();
  }

  void setCostPrice(String itemId, int costPrice) {
    final existing = _entries[itemId];
    if (existing == null) return;
    existing.costPrice = costPrice;
    notifyListeners();
  }

  void setEntry(
    String itemId,
    double qty,
    int costPrice, {
    DateTime? expiryDate,
  }) {
    if (qty <= 0) {
      _entries.remove(itemId);
    } else {
      _entries[itemId] = _ReceivingEntry(
        quantity: qty,
        costPrice: costPrice,
        expiryDate: expiryDate,
      );
    }
    notifyListeners();
  }

  void remove(String itemId) {
    if (_entries.remove(itemId) != null) notifyListeners();
  }

  void clear() {
    _entries.clear();
    notifyListeners();
  }
}

/// Formats a quantity for display, dropping trailing '.0' for whole numbers.
String _formatQty(double value) {
  if (value == value.roundToDouble()) return value.toInt().toString();
  return value.toStringAsFixed(2);
}

/// Small card in the "Frequently Received" strip.
class _ReceiveCard extends StatelessWidget {
  final ItemWithStock item;
  final double addedQty;
  final int addedCost;
  final VoidCallback onReceive;

  const _ReceiveCard({
    required this.item,
    required this.addedQty,
    required this.addedCost,
    required this.onReceive,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: 220,
      decoration: BoxDecoration(
        color: addedQty > 0
            ? theme.colorScheme.primaryContainer.withAlpha(60)
            : theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            item.item.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall,
          ),
          Text(
            AppLocalizations.of(context).stockCount(
              item.quantityOnHand,
              item.unitSymbol,
            ),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (addedQty > 0)
            Text(
              AppLocalizations.of(context).addedStock(
                _formatQty(addedQty),
                formatEtb(addedCost),
              ),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.tonalIcon(
              onPressed: onReceive,
              icon: addedQty > 0 ? const Icon(Icons.edit) : const Icon(Icons.download),
              label: Text(
                addedQty > 0
                    ? AppLocalizations.of(context).edit
                    : AppLocalizations.of(context).receive,
              ),
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 36),
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bottom sheet for direct numeric quantity + cost entry.
class _QuantitySheet extends StatefulWidget {
  final ItemWithStock item;
  final double initialQuantity;
  final int initialCostPrice;
  final DateTime? initialExpiryDate;
  final void Function(double quantity, int costPrice, DateTime? expiryDate)
      onConfirm;

  const _QuantitySheet({
    required this.item,
    required this.initialQuantity,
    required this.initialCostPrice,
    required this.initialExpiryDate,
    required this.onConfirm,
  });

  @override
  State<_QuantitySheet> createState() => _QuantitySheetState();
}

class _QuantitySheetState extends State<_QuantitySheet> {
  late final TextEditingController _qtyController;
  late final TextEditingController _costController;
  DateTime? _expiryDate;

  @override
  void initState() {
    super.initState();
    _qtyController = TextEditingController(
      text: widget.initialQuantity > 0 ? _formatQty(widget.initialQuantity) : '',
    );
    _costController = TextEditingController(
      text: fromMinorUnits(widget.initialCostPrice)
          .toStringAsFixed(2)
          .replaceFirst(RegExp(r'\.?0+$'), ''),
    );
        _expiryDate = widget.initialExpiryDate ??
        (widget.item.item.hasExpiryDate
            ? DateTime.now().add(const Duration(days: 30))
            : null);
  }

  @override
  void dispose() {
    _qtyController.dispose();
    _costController.dispose();
    super.dispose();
  }

  Future<void> _pickExpiryDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _expiryDate ?? DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );
    if (picked != null) setState(() => _expiryDate = picked);
  }

  void _submit() {
    final qty = double.tryParse(_qtyController.text.trim());
    if (qty == null || qty <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).enterValidQuantity)),
      );
      return;
    }
    final cost = double.tryParse(_costController.text.trim());
    if (cost == null || cost < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).enterValidCostPrice)),
      );
      return;
    }
    widget.onConfirm(qty, toMinorUnits(cost), _expiryDate);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Text(
              widget.item.item.name,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Center(
            child: Text(
              l10n.currentStock(
                _formatQty(widget.item.quantityOnHand),
                widget.item.unitSymbol,
              ),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _qtyController,
            autofocus: true,
            textAlign: TextAlign.center,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
            decoration: InputDecoration(
              labelText: l10n.receivedQuantity(widget.item.unitSymbol),
            ),
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _costController,
            textAlign: TextAlign.center,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
            decoration: InputDecoration(
              labelText: l10n.unitCostEtb,
              prefixIcon: const Icon(Icons.attach_money),
            ),
            onSubmitted: (_) => _submit(),
          ),
          if (widget.item.item.hasExpiryDate) ...[
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.expiryDate),
              subtitle: Text(
                _expiryDate == null
                    ? l10n.notSet
                    : '${_expiryDate!.day}/${_expiryDate!.month}/${_expiryDate!.year}',
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_expiryDate != null)
                    IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () => setState(() => _expiryDate = null),
                    ),
                  IconButton(
                    icon: const Icon(Icons.calendar_today),
                    onPressed: _pickExpiryDate,
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _submit,
            icon: const Icon(Icons.add),
            label: Text(l10n.add),
          ),
        ],
      ),
    );
  }
}

/// Sticky bottom bar shown while the receiving session has items.
class _StickyReceivingBar extends StatelessWidget {
  final int cartItemCount;
  final String unitBreakdown;
  final int totalAmount;
  final VoidCallback onTap;

  const _StickyReceivingBar({
    required this.cartItemCount,
    required this.unitBreakdown,
    required this.totalAmount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      top: false,
      child: Material(
        elevation: 8,
        color: theme.colorScheme.primary,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${l10n.itemCount(cartItemCount)} · '
                        '$unitBreakdown',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onPrimary.withValues(alpha: 0.9),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        formatEtb(totalAmount),
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: theme.colorScheme.onPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.onPrimary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.download_done, size: 18, color: theme.colorScheme.primary),
                      const SizedBox(width: 6),
                      Text(
                        l10n.postReceiving,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Draggable review sheet for the incoming receiving.
class _ReviewSheet extends StatefulWidget {
  final _ReceivingController receiving;
    final ItemWithStock? Function(String) itemById;
    final ValueListenable<bool> submitting;
    final ValueChanged<ItemWithStock> onEditQuantity;
    final ValueChanged<ItemWithStock> onRemove;
  final VoidCallback onPost;
  final TextEditingController supplierController;
  final Future<List<String>> Function(String query) searchSuppliers;
  final DateTime receivingDate;
  final ValueChanged<DateTime> onReceivingDateChanged;

  const _ReviewSheet({
    required this.receiving,
    required this.itemById,
    required this.submitting,
    required this.onEditQuantity,
    required this.onRemove,
    required this.onPost,
    required this.supplierController,
    required this.searchSuppliers,
    required this.receivingDate,
    required this.onReceivingDateChanged,
  });

  @override
  State<_ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends State<_ReviewSheet> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return FractionallySizedBox(
      heightFactor: 0.9,
      child: ListenableBuilder(
        listenable: widget.receiving,
        builder: (context, _) {
          final ids = widget.receiving.itemIds;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: Text(
                  l10n.receivingSummary,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  children: [
                    if (ids.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: Center(child: Text(l10n.noItemsReceived)),
                      )
                    else
                      for (final id in ids) _buildItemLine(id),
                    const SizedBox(height: 12),
            _ReceivingSummary(
              cartItemCount: ids.length,
                      totalUnits: widget.receiving.totalUnits,
                    ),
                    _buildDetailsSection(theme),
                  ],
                ),
              ),
              ValueListenableBuilder<bool>(
                valueListenable: widget.submitting,
                builder: (context, isSubmitting, _) {
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                    child: ElevatedButton.icon(
                      onPressed: isSubmitting || ids.isEmpty ? null : widget.onPost,
                      icon: isSubmitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.download_done),
                      label: Text(
                        isSubmitting
                            ? l10n.posting
                            : '${l10n.postReceiving}'
                                ' (${formatEtb(widget.receiving.totalAmount)})',
                      ),
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildItemLine(String itemId) {
    final item = widget.itemById(itemId);
    if (item == null) return const SizedBox.shrink();
    final qty = widget.receiving.quantityOf(itemId);
    final unitCost = widget.receiving.costPriceOf(itemId);
    final lineCost = (unitCost * qty).round();
    final theme = Theme.of(context);

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
      title: Text(item.item.name),
      subtitle: Text(
        '${formatEtb(unitCost)}\u00A0/\u00A0${item.unitSymbol}'
        '  •  Line ${formatEtb(lineCost)}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      leading: ActionChip(
        label: Text('+${_formatQty(qty)}'),
        onPressed: () => widget.onEditQuantity(item),
        avatar: const Icon(Icons.edit, size: 16),
      ),
      trailing: IconButton(
        icon: const Icon(Icons.delete_outline),
        color: theme.brightness == Brightness.dark
            ? Colors.red.shade300
            : Colors.red.shade400,
        onPressed: () => widget.onRemove(item),
      ),
    );
  }

  Future<void> _pickReceivingDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: widget.receivingDate,
      firstDate: DateTime(now.year - 3),
      lastDate: DateTime(now.year + 1, 12, 31),
    );
    if (picked != null) widget.onReceivingDateChanged(picked);
  }

  Widget _buildDetailsSection(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        childrenPadding: const EdgeInsets.only(bottom: 8),
        shape: const Border(),
        collapsedShape: const Border(),
        title: Text(
          AppLocalizations.of(context).additionalDetails,
          style: theme.textTheme.titleSmall,
        ),
        children: [
          CounterpartyField(
            controller: widget.supplierController,
            labelText: AppLocalizations.of(context).supplierOptional,
            prefixIcon: Icons.local_shipping_outlined,
            loadSuggestions: widget.searchSuppliers,
          ),
          const SizedBox(height: 16),
          InkWell(
            onTap: _pickReceivingDate,
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context).receivingDate,
                prefixIcon: const Icon(Icons.event),
                suffixIcon: const Icon(Icons.edit_calendar_outlined),
              ),
              child: Text(
                formatDate(widget.receivingDate),
                style: theme.textTheme.bodyLarge,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            AppLocalizations.of(context).referenceFieldNote,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReceivingSummary extends StatelessWidget {
  final int cartItemCount;
  final double totalUnits;

  const _ReceivingSummary({
    required this.cartItemCount,
    required this.totalUnits,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _SummaryRow(label: l10n.items, value: '$cartItemCount'),
            const SizedBox(height: 8),
            _SummaryRow(label: l10n.unitsLabel, value: _formatQty(totalUnits)),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    );
  }
}

/// Bare Birr figure for an inline cost field (no currency prefix).
String _priceDisplay(int minor) =>
    fromMinorUnits(minor).toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');

/// Desktop right-panel receiving: session lines with inline quantity, cost,
/// and expiry editing, the supplier/date details, and the Post Receiving
/// action — the whole flow in one place, no review sheet.
class _ReceivingPanel extends StatelessWidget {
  final _ReceivingController receiving;
  final ItemWithStock? Function(String) itemById;
  final ValueListenable<bool> submitting;
  final TextEditingController supplierController;
  final Future<List<String>> Function(String query) searchSuppliers;
  final DateTime receivingDate;
  final ValueChanged<DateTime> onReceivingDateChanged;
  final ValueChanged<ItemWithStock> onIncrement;
  final ValueChanged<ItemWithStock> onDecrement;
  final String Function(ItemWithStock, String) onQuantityCommit;
  final String Function(ItemWithStock, String) onCostCommit;
  final Future<void> Function(ItemWithStock) onPickExpiry;
  final ValueChanged<ItemWithStock> onClearExpiry;
  final ValueChanged<ItemWithStock> onRemove;
  final VoidCallback onPost;

  const _ReceivingPanel({
    required this.receiving,
    required this.itemById,
    required this.submitting,
    required this.supplierController,
    required this.searchSuppliers,
    required this.receivingDate,
    required this.onReceivingDateChanged,
    required this.onIncrement,
    required this.onDecrement,
    required this.onQuantityCommit,
    required this.onCostCommit,
    required this.onPickExpiry,
    required this.onClearExpiry,
    required this.onRemove,
    required this.onPost,
  });

  Future<void> _pickDate(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: receivingDate,
      firstDate: DateTime(now.year - 3),
      lastDate: DateTime(now.year + 1, 12, 31),
    );
    if (picked != null) onReceivingDateChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: receiving,
      builder: (context, _) {
        final ids = receiving.itemIds;
        final total = receiving.totalAmount;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                children: [
                  Text(
                    l10n.receiving,
                    style: theme.textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  Text(
                    l10n.itemCount(ids.length),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ids.isEmpty
                  ? const _EmptyReceivingPanel()
                  : ListView(
                      children: [
                        for (final id in ids)
                          if (itemById(id) case final item?)
                            _PanelReceivingLine(
                              key: ValueKey(id),
                              item: item,
                              quantity: receiving.quantityOf(id),
                              unitCost: receiving.costPriceOf(id),
                              expiryDate: receiving.expiryDateOf(id),
                              onIncrement: () => onIncrement(item),
                              onDecrement: () => onDecrement(item),
                              onQuantityCommit: (raw) =>
                                  onQuantityCommit(item, raw),
                              onCostCommit: (raw) => onCostCommit(item, raw),
                              onPickExpiry: () => onPickExpiry(item),
                              onClearExpiry: () => onClearExpiry(item),
                              onRemove: () => onRemove(item),
                            ),
                        const SizedBox(height: 8),
                        _ReceivingSummary(
                          cartItemCount: ids.length,
                          totalUnits: receiving.totalUnits,
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.additionalDetails,
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 8),
                              CounterpartyField(
                                controller: supplierController,
                                labelText: l10n.supplierOptional,
                                prefixIcon: Icons.local_shipping_outlined,
                                loadSuggestions: searchSuppliers,
                              ),
                              const SizedBox(height: 12),
                              InkWell(
                                onTap: () => _pickDate(context),
                                child: InputDecorator(
                                  decoration: InputDecoration(
                                    labelText: l10n.receivingDate,
                                    prefixIcon: const Icon(Icons.event),
                                    suffixIcon:
                                        const Icon(Icons.edit_calendar_outlined),
                                  ),
                                  child: Text(formatDate(receivingDate)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
            ),
            ValueListenableBuilder<bool>(
              valueListenable: submitting,
              builder: (context, isSubmitting, _) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  child: ElevatedButton.icon(
                    onPressed: isSubmitting || ids.isEmpty ? null : onPost,
                    icon: isSubmitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.download_done),
                    label: Text(
                      isSubmitting
                          ? l10n.posting
                          : '${l10n.postReceiving} (${formatEtb(total)})',
                    ),
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}

/// Empty state of the desktop receiving panel.
class _EmptyReceivingPanel extends StatelessWidget {
  const _EmptyReceivingPanel();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.move_to_inbox_outlined,
              size: 48, color: theme.colorScheme.outline),
          const SizedBox(height: 12),
          Text(l10n.noItemsReceived, style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            l10n.tapReceiveToAdd,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// One receiving line in the desktop panel: name, inline qty stepper + field,
/// inline unit-cost field, expiry chip (when the item tracks expiry), and the
/// line total.
class _PanelReceivingLine extends StatelessWidget {
  final ItemWithStock item;
  final double quantity;
  final int unitCost;
  final DateTime? expiryDate;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final String Function(String raw) onQuantityCommit;
  final String Function(String raw) onCostCommit;
  final VoidCallback onPickExpiry;
  final VoidCallback onClearExpiry;
  final VoidCallback onRemove;

  const _PanelReceivingLine({
    super.key,
    required this.item,
    required this.quantity,
    required this.unitCost,
    required this.expiryDate,
    required this.onIncrement,
    required this.onDecrement,
    required this.onQuantityCommit,
    required this.onCostCommit,
    required this.onPickExpiry,
    required this.onClearExpiry,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final lineCost = (unitCost * quantity).round();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  item.item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, size: 20),
                color: theme.brightness == Brightness.dark
                    ? Colors.red.shade300
                    : Colors.red.shade400,
                tooltip: l10n.remove,
                onPressed: onRemove,
              ),
            ],
          ),
          Row(
            children: [
              PanelIconButton(icon: Icons.remove, onPressed: onDecrement),
              const SizedBox(width: 4),
              PanelNumberField(
                fieldKey: Key('panel-qty-${item.item.id}'),
                value: _formatQty(quantity),
                onCommit: onQuantityCommit,
                width: 64,
                decimal: true,
              ),
              const SizedBox(width: 4),
              PanelIconButton(icon: Icons.add, onPressed: onIncrement),
              const SizedBox(width: 6),
              Text(
                item.unitSymbol,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const Spacer(),
              Text(
                formatEtb(lineCost),
                style: theme.textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              PanelNumberField(
                fieldKey: Key('panel-cost-${item.item.id}'),
                value: _priceDisplay(unitCost),
                onCommit: onCostCommit,
                width: 100,
                decimal: true,
              ),
              const SizedBox(width: 6),
              Text(
                '/ ${item.unitSymbol}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              if (item.item.hasExpiryDate) ...[
                const Spacer(),
                if (expiryDate != null)
                  IconButton(
                    icon: const Icon(Icons.clear, size: 18),
                    tooltip: l10n.clearExpiry,
                    visualDensity: VisualDensity.compact,
                    onPressed: onClearExpiry,
                  ),
                ActionChip(
                  avatar: const Icon(Icons.calendar_today, size: 16),
                  label: Text(
                    expiryDate == null
                        ? l10n.setExpiry
                        : '${expiryDate!.day}/${expiryDate!.month}/${expiryDate!.year}',
                  ),
                  onPressed: onPickExpiry,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
