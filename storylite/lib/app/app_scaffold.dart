import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'route_observer.dart';
import '../core/database/database.dart';
import '../core/services/session_provider.dart';
import '../core/services/window_title.dart';
import '../core/utils/breakpoints.dart';
import '../features/dashboard/application/activity_summary_service.dart';
import '../features/dashboard/application/dashboard_period.dart';
import '../l10n/app_localizations.dart';

const _sidebarCollapsedKey = 'sidebar_collapsed';
const _expandedRailWidth = 224.0;

/// Content width available inside the expanded rail's leading/trailing areas.
/// Matches [_expandedRailWidth] minus the rail's own horizontal padding.
const _railContentWidth = 200.0;

class ScaffoldWithSidebar extends StatefulWidget {
  final Widget body;
  final String? title;
  final Widget? titleWidget;
  final List<Widget>? actions;
  final Widget? floatingActionButton;

  const ScaffoldWithSidebar({
    super.key,
    required this.body,
    this.title,
    this.titleWidget,
    this.actions,
    this.floatingActionButton,
  });

  @override
  State<ScaffoldWithSidebar> createState() => _ScaffoldWithSidebarState();
}

class _ScaffoldWithSidebarState extends State<ScaffoldWithSidebar>
    with RouteAware {
  bool _collapsed = false;
  int _todaySales = 0;
  int _todayReceivings = 0;
  String? _storeName;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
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
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final db = context.read<AppDatabase>();
    final row = await (db.select(db.settings)
      ..where((s) => s.key.equals(_sidebarCollapsedKey)))
        .getSingleOrNull();
    final store = await (db.select(db.store)..limit(1)).getSingleOrNull();
    if (mounted) {
      setState(() {
        _collapsed = row?.value == 'true';
        _storeName = store?.name;
      });
    }
    final storeName = store?.name;
    final l10n = AppLocalizations.of(context);
    await setWindowTitle(
      storeName == null || storeName.isEmpty
          ? l10n.appName
          : '$storeName ${l10n.appName}',
    );
    _loadCounts();
  }

  Future<void> _loadCounts() async {
    final db = context.read<AppDatabase>();
    final range = resolveDateRange(DashboardPeriod.today);
    final summary = await ActivitySummaryService(db).getSummary(
      startDate: range.startDate,
      endDate: range.endDate,
    );
    if (mounted) {
      setState(() {
        _todaySales = summary.saleCount;
        _todayReceivings = summary.receivingCount;
      });
    }
  }

  Future<void> _toggleCollapsed() async {
    final next = !_collapsed;
    setState(() => _collapsed = next);
    final db = context.read<AppDatabase>();
    await (db.delete(db.settings)
      ..where((s) => s.key.equals(_sidebarCollapsedKey)))
        .go();
    await db.into(db.settings).insert(
          SettingsCompanion.insert(
            key: _sidebarCollapsedKey,
            value: '$next',
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= kDesktopBreakpoint;

    // One Scaffold with a type-stable body: the body is always a Row whose
    // rail child comes and goes. Resizing across the breakpoint must not
    // change the widget type above `widget.body`, or the body's element —
    // and with it every screen's State (open carts, drafts, scroll) — would
    // be torn down and rebuilt from scratch.
    return Scaffold(
      appBar: _buildAppBar(context),
      body: Row(
        children: [
          if (wide) _buildRail(context),
          Expanded(child: widget.body),
        ],
      ),
      drawer: wide ? null : _buildDrawer(context),
      floatingActionButton: widget.floatingActionButton,
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    if (widget.title == null && widget.titleWidget == null) {
      return AppBar(actions: widget.actions);
    }

    final wide = MediaQuery.sizeOf(context).width >= kDesktopBreakpoint;
    final currentRoute = GoRouterState.of(context).uri.toString();
    final canPop = Navigator.of(context).canPop();

    final Widget? leading;
    if (wide && !canPop && currentRoute != '/dashboard') {
      leading = IconButton(
        icon: const Icon(Icons.home),
        tooltip: AppLocalizations.of(context).home,
        onPressed: () => context.go('/dashboard'),
      );
    } else {
      leading = null;
    }

    final l10n = AppLocalizations.of(context);
    final Widget title;
    if (currentRoute == '/dashboard' &&
        widget.titleWidget == null &&
        _storeName != null &&
        _storeName!.isNotEmpty) {
      title = Text('$_storeName - ${l10n.appName}');
    } else {
      title = widget.titleWidget ?? Text(widget.title!);
    }

    return AppBar(
      leading: leading,
      title: title,
      actions: widget.actions,
    );
  }

  // --- Rail (wide screens) ---

  Widget _buildRail(BuildContext context) {
    final currentRoute = GoRouterState.of(context).uri.toString();
    final session = context.watch<SessionProvider>();
    final l10n = AppLocalizations.of(context);
    final items = _navItemsFor(session.userRole);

    final selectedIndex = _selectedIndex(items, currentRoute);

    return NavigationRail(
      extended: !_collapsed,
      minExtendedWidth: _expandedRailWidth,
      scrollable: true,
      trailingAtBottom: true,
      selectedIndex: selectedIndex,
      onDestinationSelected: (index) {
        final item = items[index];
        if (item.route == '/dashboard' && currentRoute == '/dashboard') return;
        context.go(item.route);
      },
      leading: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _RailHeader(
            collapsed: _collapsed,
            userName: session.userName,
            role: session.userRole,
            storeName: _storeName,
            onToggle: _toggleCollapsed,
          ),
          _ShortcutsSection(
            collapsed: _collapsed,
            todaySales: _todaySales,
            todayReceivings: _todayReceivings,
          ),
        ],
      ),
      trailing: _buildLogoutSection(context),
      destinations: [
        for (final item in items)
          NavigationRailDestination(
            icon: Tooltip(message: item.title(l10n), child: Icon(item.icon)),
            selectedIcon: Icon(item.selectedIcon),
            label: Text(item.title(l10n)),
          ),
      ],
    );
  }

  Widget _buildLogoutSection(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_collapsed) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: IconButton(
          icon: const Icon(Icons.logout),
          tooltip: l10n.logout,
          onPressed: _logout,
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
      child: SizedBox(
        width: _railContentWidth,
        child: TextButton.icon(
          onPressed: _logout,
          icon: const Icon(Icons.logout),
          label: Text(l10n.logout),
          style: TextButton.styleFrom(
            alignment: Alignment.centerLeft,
            foregroundColor: Theme.of(context).colorScheme.onSurfaceVariant,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
      ),
    );
  }

  void _logout() {
    final session = context.read<SessionProvider>();
    session.logout();
    context.go('/login');
  }

  // --- Drawer (narrow screens) ---

  Widget _buildDrawer(BuildContext context) {
    final currentRoute = GoRouterState.of(context).uri.toString();
    final session = context.watch<SessionProvider>();
    final l10n = AppLocalizations.of(context);
    final items = _navItemsFor(session.userRole);

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          _buildDrawerHeader(context, session, l10n),
          for (final item in items) ...[
            if (item.dividerBefore) const Divider(),
            _DrawerItem(
              icon: item.icon,
              title: item.title(l10n),
              selected: item.isSelected(currentRoute),
              onTap: () {
                Navigator.pop(context);
                if (item.route == '/dashboard') {
                  context.go('/dashboard');
                } else {
                  context.push(item.route);
                }
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDrawerHeader(
    BuildContext context,
    SessionProvider session,
    AppLocalizations l10n,
  ) {
    return DrawerHeader(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Icon(
            Icons.store,
            size: 40,
            color: Theme.of(context).colorScheme.onPrimaryContainer,
          ),
          const SizedBox(height: 8),
          Text(
            _storeName ?? l10n.appName,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
          ),
          const SizedBox(height: 4),
          if (session.isLoggedIn)
            Row(
              children: [
                Expanded(
                  child: Text(
                    session.userRole == 'owner'
                        ? l10n.userRole(session.userName ?? '', l10n.owner)
                        : l10n.userRole(session.userName ?? '', l10n.operator),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onPrimaryContainer
                              .withAlpha(200),
                        ),
                  ),
                ),
                const Text(
                  '|',
                  style: TextStyle(color: Colors.white38),
                ),
                const SizedBox(width: 4),
                GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                    session.logout();
                    context.go('/login');
                  },
                  child: Text(
                    l10n.logout,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onPrimaryContainer,
                          decoration: TextDecoration.underline,
                        ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  // --- Shared navigation source ---

  static List<_NavItem> _navItemsFor(String? role) {
    final isOwner = role == 'owner';
    return [
      _NavItem(
        icon: Icons.home,
        selectedIcon: Icons.home,
        titleKey: 'home',
        route: '/dashboard',
        dividerBefore: false,
        isSelected: _start('/dashboard'),
      ),
      _NavItem(
        icon: Icons.receipt_long,
        selectedIcon: Icons.receipt_long,
        titleKey: 'sales',
        route: '/sales',
        dividerBefore: true,
        isSelected: _topLevelSection('/sales', '/sales/new'),
      ),
      _NavItem(
        icon: Icons.receipt,
        selectedIcon: Icons.receipt,
        titleKey: 'receiving',
        route: '/receiving',
        dividerBefore: false,
        isSelected: _topLevelSection('/receiving', '/receiving/new'),
      ),
      _NavItem(
        icon: Icons.inventory_2,
        selectedIcon: Icons.inventory_2,
        titleKey: 'stock',
        route: '/stock',
        dividerBefore: false,
        isSelected: _stock,
      ),
      _NavItem(
        icon: Icons.shopping_cart,
        selectedIcon: Icons.shopping_cart,
        titleKey: 'items',
        route: '/items',
        dividerBefore: false,
        isSelected: _items,
      ),
      _NavItem(
        icon: Icons.playlist_add_check,
        selectedIcon: Icons.playlist_add_check,
        titleKey: 'countStock',
        route: '/stock/count',
        dividerBefore: false,
        isSelected: _start('/stock/count'),
      ),
      _NavItem(
        icon: Icons.payments,
        selectedIcon: Icons.payments,
        titleKey: 'bookCash',
        route: '/cash/book',
        dividerBefore: false,
        isSelected: _start('/cash/book'),
      ),
      if (isOwner) ...[
        _NavItem(
          icon: Icons.receipt_long_outlined,
          selectedIcon: Icons.receipt_long_outlined,
          titleKey: 'cashLedger',
          route: '/cash/ledger',
          dividerBefore: true,
          isSelected: _start('/cash/ledger'),
        ),
        _NavItem(
          icon: Icons.fact_check_outlined,
          selectedIcon: Icons.fact_check_outlined,
          titleKey: 'reconcileCash',
          route: '/cash/reconcile',
          dividerBefore: false,
          isSelected: _start('/cash/reconcile'),
        ),
        _NavItem(
          icon: Icons.people_outline,
          selectedIcon: Icons.people_outline,
          titleKey: 'customerBalances',
          route: '/cash/balances',
          dividerBefore: false,
          isSelected: _start('/cash/balances'),
        ),
        // Data Vault is native-only: there is no filesystem on the web build
        // for snapshot files to live in (ADR-0014).
        if (!kIsWeb)
          _NavItem(
            icon: Icons.security_outlined,
            selectedIcon: Icons.security,
            titleKey: 'dataVault',
            route: '/vault',
            dividerBefore: true,
            isSelected: _start('/vault'),
          ),
        _NavItem(
          icon: Icons.settings,
          selectedIcon: Icons.settings,
          titleKey: 'settings',
          route: '/settings',
          dividerBefore: kIsWeb,
          isSelected: _start('/settings'),
        ),
      ],
    ];
  }

  static int? _selectedIndex(List<_NavItem> items, String route) {
    for (var i = 0; i < items.length; i++) {
      if (items[i].isSelected(route)) return i;
    }
    return null;
  }
}

/// One shared definition for a navigation entry, rendered both as a drawer
/// item (narrow) and as a rail destination (wide), so the two never diverge.
class _NavItem {
  final IconData icon;
  final IconData selectedIcon;

  /// Key into [AppLocalizations] — resolved at build time per locale.
  final String titleKey;
  final String route;
  final bool dividerBefore;
  final bool Function(String currentRoute) isSelected;

  const _NavItem({
    required this.icon,
    required this.selectedIcon,
    required this.titleKey,
    required this.route,
    required this.dividerBefore,
    required this.isSelected,
  });

  String title(AppLocalizations l10n) {
    switch (titleKey) {
      case 'home':
        return l10n.home;
      case 'sales':
        return l10n.sales;
      case 'receiving':
        return l10n.receiving;
      case 'stock':
        return l10n.stock;
      case 'items':
        return l10n.items;
      case 'countStock':
        return l10n.countStock;
      case 'bookCash':
        return l10n.bookCashTransaction;
      case 'cashLedger':
        return l10n.cashLedger;
      case 'reconcileCash':
        return l10n.reconcileCash;
      case 'customerBalances':
        return l10n.customerBalances;
      case 'dataVault':
        return l10n.dataVault;
      case 'settings':
        return l10n.settings;
    }
    return titleKey;
  }
}

bool Function(String) _start(String prefix) =>
    (String route) => route.startsWith(prefix);

/// Top-level section whose "new" form lives under a sibling route, so the
/// section is not highlighted while its new-form is open.
bool Function(String) _topLevelSection(String section, String newRoute) =>
    (String route) =>
        route.startsWith(section) && !route.startsWith(newRoute);

bool _stock(String route) =>
    route == '/stock' ||
    route.startsWith('/stock/adjust') ||
    route.startsWith('/stock/batches');

bool _items(String route) =>
    route.startsWith('/items') ||
    route.startsWith('/categories') ||
    route.startsWith('/units');

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool selected;
  final VoidCallback onTap;

  const _DrawerItem({
    required this.icon,
    required this.title,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        icon,
        color: selected ? Theme.of(context).colorScheme.primary : null,
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: selected ? FontWeight.w600 : null,
          color: selected ? Theme.of(context).colorScheme.primary : null,
        ),
      ),
      selected: selected,
      selectedTileColor: Theme.of(context).colorScheme.primaryContainer.withAlpha(60),
      onTap: onTap,
    );
  }
}

/// Compact rail header: store icon, app name, and user role. Replaces the tall
/// drawer header on wide screens.
class _RailHeader extends StatelessWidget {
  final bool collapsed;
  final String? userName;
  final String? role;
  final String? storeName;
  final VoidCallback onToggle;

  const _RailHeader({
    required this.collapsed,
    required this.userName,
    required this.role,
    required this.storeName,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    if (collapsed) {
      return Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 4),
        child: Tooltip(
          message: l10n.expandSidebar,
          child: InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Icon(Icons.store, size: 32, color: scheme.primary),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
      child: SizedBox(
        width: _railContentWidth,
        child: Tooltip(
          message: l10n.collapseSidebar,
          child: InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              child: Row(
                children: [
                  Icon(Icons.store, size: 32, color: scheme.primary),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          storeName ?? l10n.appName,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (role != null)
                          Text(
                            role == 'owner'
                                ? l10n.userRole(userName ?? '', l10n.owner)
                                : l10n.userRole(userName ?? '', l10n.operator),
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// New Sale / New Receiving shortcuts with today's counts. Expanded mode shows
/// two cards; collapsed mode shows two tooltipped icon buttons.
class _ShortcutsSection extends StatelessWidget {
  final bool collapsed;
  final int todaySales;
  final int todayReceivings;

  const _ShortcutsSection({
    required this.collapsed,
    required this.todaySales,
    required this.todayReceivings,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (collapsed) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.add_shopping_cart),
            tooltip: l10n.newSale,
            onPressed: () => context.push('/sales/new'),
          ),
          IconButton(
            icon: const Icon(Icons.add_box),
            tooltip: l10n.newReceiving,
            onPressed: () => context.push('/receiving/new'),
          ),
        ],
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: _railContentWidth,
            child: _ShortcutCard(
              icon: Icons.add_shopping_cart,
              title: l10n.newSale,
              countLabel: l10n.todayCount(todaySales),
              onTap: () => context.push('/sales/new'),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: _railContentWidth,
            child: _ShortcutCard(
              icon: Icons.add_box,
              title: l10n.newReceiving,
              countLabel: l10n.todayCount(todayReceivings),
              onTap: () => context.push('/receiving/new'),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShortcutCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String countLabel;
  final VoidCallback onTap;

  const _ShortcutCard({
    required this.icon,
    required this.title,
    required this.countLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: scheme.secondaryContainer,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Icon(icon, size: 22, color: scheme.onSecondaryContainer),
              const SizedBox(width: 12),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: scheme.onSecondaryContainer,
                          ),
                    ),
                    Text(
                      countLabel,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: scheme.onSecondaryContainer.withAlpha(200),
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}