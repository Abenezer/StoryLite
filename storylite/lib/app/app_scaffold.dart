import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../core/services/session_provider.dart';
import '../l10n/app_localizations.dart';

class ScaffoldWithSidebar extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: title != null || titleWidget != null
          ? AppBar(
              title: titleWidget ?? Text(title!),
              actions: actions,
            )
          : null,
      drawer: _buildDrawer(context),
      body: body,
      floatingActionButton: floatingActionButton,
    );
  }

  Widget _buildDrawer(BuildContext context) {
    final currentRoute = GoRouterState.of(context).uri.toString();
    final session = context.watch<SessionProvider>();
    final l10n = AppLocalizations.of(context);

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          _buildHeader(context, session, l10n),
          _DrawerItem(
            icon: Icons.home,
            title: l10n.home,
            selected: currentRoute.startsWith('/dashboard'),
            onTap: () {
              Navigator.pop(context);
              context.go('/dashboard');
            },
          ),
          const Divider(),
          _DrawerItem(
            icon: Icons.receipt_long,
            title: l10n.sales,
            selected: currentRoute.startsWith('/sales') && !currentRoute.startsWith('/sales/new'),
            onTap: () {
              Navigator.pop(context);
              context.push('/sales');
            },
          ),
                   _DrawerItem(
            icon: Icons.receipt,
            title: l10n.receipts,
            selected: currentRoute.startsWith('/receipts'),
            onTap: () {
              Navigator.pop(context);
              context.push('/receipts');
            },
          ),
          _DrawerItem(
            icon: Icons.inventory_2,
            title: l10n.stock,
            selected: currentRoute == '/stock' ||
                currentRoute.startsWith('/stock/adjust') ||
                currentRoute.startsWith('/stock/batches'),
            onTap: () {
              Navigator.pop(context);
              context.push('/stock');
            },
          ),
          _DrawerItem(
            icon: Icons.shopping_cart,
            title: l10n.products,
            selected: currentRoute.startsWith('/products') || currentRoute.startsWith('/categories') || currentRoute.startsWith('/units'),
            onTap: () {
              Navigator.pop(context);
              context.push('/products');
            },
          ),
          _DrawerItem(
            icon: Icons.playlist_add_check,
            title: 'Count Stock',
            selected: currentRoute.startsWith('/stock/count'),
            onTap: () {
              Navigator.pop(context);
              context.push('/stock/count');
            },
          ),
          _DrawerItem(
            icon: Icons.payments,
            title: 'Book Cash Transaction',
            selected: currentRoute.startsWith('/cash/book'),
            onTap: () {
              Navigator.pop(context);
              context.push('/cash/book');
            },
          ),
          if (session.userRole == 'owner') ...[
            const Divider(),
            _DrawerItem(
              icon: Icons.receipt_long_outlined,
              title: 'Cash Ledger',
              selected: currentRoute.startsWith('/cash/ledger'),
              onTap: () {
                Navigator.pop(context);
                context.push('/cash/ledger');
              },
            ),
            _DrawerItem(
              icon: Icons.fact_check_outlined,
              title: 'Reconcile Cash',
              selected: currentRoute.startsWith('/cash/reconcile'),
              onTap: () {
                Navigator.pop(context);
                context.push('/cash/reconcile');
              },
            ),
            _DrawerItem(
              icon: Icons.people_outline,
              title: 'Customer Balances',
              selected: currentRoute.startsWith('/cash/balances'),
              onTap: () {
                Navigator.pop(context);
                context.push('/cash/balances');
              },
            ),
          ],

          if (session.userRole == 'owner') ...[
            const Divider(),
            _DrawerItem(
              icon: Icons.settings,
              title: l10n.settings,
              selected: currentRoute.startsWith('/settings'),
              onTap: () {
                Navigator.pop(context);
                context.push('/settings');
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, SessionProvider session, AppLocalizations l10n) {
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
            l10n.appName,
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
                        ? '${session.userName ?? ''} (Owner)'
                        : '${session.userName ?? ''} (Operator)',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onPrimaryContainer.withAlpha(200),
                        ),
                  ),
                ),
                const Text(
                  '|',
                  style: TextStyle(
                    color: Colors.white38,
                  ),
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
}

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
