import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../app/route_observer.dart';
import '../../../core/database/database.dart';
import '../../../core/services/session_provider.dart';
import '../../items/application/item_service.dart';
import '../application/activity_summary_service.dart';
import '../application/dashboard_period.dart';
import 'dashboard_activity_sheet.dart';
import 'attention_section.dart';

/// Single, role-aware dashboard.
///
/// Composes independent components (activity summary, attention, quick actions)
/// and renders the relevant ones based on the current user's role — the owner
/// sees store visibility, the operator sees operational reconciliation. No
/// separate dashboard implementations are maintained.
class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> with RouteAware {
  bool _loading = true;
  DashboardPeriod _period = DashboardPeriod.today;
  DateRange? _customRange;
  StoreActivitySummary? _summary;
  List<ItemWithStock> _lowStockItems = [];
  List<ExpiringBatchItem> _expiringItems = [];
  int _zeroPriceItems = 0;
  int _loadGeneration = 0;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final modalRoute = ModalRoute.of(context);
    if (modalRoute != null) {
      routeObserver.subscribe(this, modalRoute);
    }
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPopNext() {
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    final generation = ++_loadGeneration;
    final db = context.read<AppDatabase>();
    final itemService = ItemService(db);
    final summaryService = ActivitySummaryService(db);

    // Snapshot the period/range used for this load so a stale response from an
    // earlier request cannot overwrite a newer one (e.g. a "today" load racing
    // a custom range load).
    final period = _period;
    final customRange = _customRange;
    final range = resolveDateRange(period, custom: customRange);

    final summary = await summaryService.getSummary(
      startDate: range.startDate,
      endDate: range.endDate,
    );
    final lowStock = await itemService.getLowStockItems();
    final zeroPrice = await itemService.getZeroPriceItems();
    final expiringBatches = await itemService.getExpiringBatches();

    final items = {for (final p in await itemService.getItems()) p.id: p};
    final units = {for (final u in await itemService.getUnits()) u.id: u};

    final expiring = [
      for (final b in expiringBatches)
        ExpiringBatchItem(
          itemId: b.itemId,
          itemName: items[b.itemId]?.name ?? '',
          remainingQuantity: b.remainingQuantity,
          unitSymbol: units[items[b.itemId]?.unitId]?.symbol ?? '',
          expiryDate: b.expiryDate!,
        ),
    ];

    if (!mounted || generation != _loadGeneration) return;
    setState(() {
      _summary = summary;
      _lowStockItems = lowStock;
      _expiringItems = expiring;
      _zeroPriceItems = zeroPrice.length;
      _loading = false;
    });
  }

  Future<void> _onPeriodChanged(DashboardPeriod period, DateRange? customRange) async {
    setState(() {
      _period = period;
      _customRange = customRange;
      _loading = true;
    });
    await _loadDashboard();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading || _summary == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final session = context.watch<SessionProvider>();
    final summary = _summary!;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        AttentionSection(
          lowStockItems: _lowStockItems,
          expiringItems: _expiringItems,
          zeroPriceItems: _zeroPriceItems,
        ),
        const SizedBox(height: 16),
        DashboardActivitySheet(
          role: session.userRole ?? 'operator',
          summary: summary,
          period: _period,
          customRange: _customRange,
          onPeriodChanged: _onPeriodChanged,
        ),
      ],
    );
  }
}
