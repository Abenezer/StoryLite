import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../app/route_observer.dart';
import '../../../core/database/database.dart';
import '../../../core/services/session_provider.dart';
import '../../products/application/product_service.dart';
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
  List<ProductWithStock> _lowStockProducts = [];
  List<ExpiringBatchItem> _expiringProducts = [];
  int _zeroPriceProducts = 0;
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
    final productService = ProductService(db);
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
    final lowStock = await productService.getLowStockProducts();
    final zeroPrice = await productService.getZeroPriceProducts();
    final expiringBatches = await productService.getExpiringBatches();

    final products = {for (final p in await productService.getProducts()) p.id: p};
    final units = {for (final u in await productService.getUnits()) u.id: u};

    final expiring = [
      for (final b in expiringBatches)
        ExpiringBatchItem(
          productId: b.productId,
          productName: products[b.productId]?.name ?? '',
          remainingQuantity: b.remainingQuantity,
          unitSymbol: units[products[b.productId]?.unitId]?.symbol ?? '',
          expiryDate: b.expiryDate!,
        ),
    ];

    if (!mounted || generation != _loadGeneration) return;
    setState(() {
      _summary = summary;
      _lowStockProducts = lowStock;
      _expiringProducts = expiring;
      _zeroPriceProducts = zeroPrice.length;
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
          lowStockProducts: _lowStockProducts,
          expiringProducts: _expiringProducts,
          zeroPriceProducts: _zeroPriceProducts,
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
