import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../core/services/session_provider.dart';

class ScaffoldWithSidebar extends StatelessWidget {
  final Widget body;
  final String? title;
  final List<Widget>? actions;

  const ScaffoldWithSidebar({
    super.key,
    required this.body,
    this.title,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: title != null
          ? AppBar(title: Text(title!), actions: actions)
          : null,
      drawer: _buildDrawer(context),
      body: body,
    );
  }

  Widget _buildDrawer(BuildContext context) {
    final currentRoute = GoRouterState.of(context).uri.toString();
    final session = context.watch<SessionProvider>();

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          _buildHeader(context, session),
          _DrawerItem(
            icon: Icons.home,
            title: 'Home',
            selected: currentRoute.startsWith('/dashboard'),
            onTap: () {
              Navigator.pop(context);
              final role = session.userRole ?? 'owner';
              context.go(role == 'owner' ? '/dashboard/owner' : '/dashboard/operator');
            },
          ),
          const Divider(),
          _DrawerItem(
            icon: Icons.receipt_long,
            title: 'Sales',
            selected: currentRoute.startsWith('/sales') && !currentRoute.startsWith('/sales/new'),
            onTap: () {
              Navigator.pop(context);
              context.push('/sales');
            },
          ),
          _DrawerItem(
            icon: Icons.inventory_2,
            title: 'Stock',
            selected: currentRoute.startsWith('/stock'),
            onTap: () {
              Navigator.pop(context);
              context.push('/stock');
            },
          ),
          _DrawerItem(
            icon: Icons.shopping_cart,
            title: 'Products',
            selected: currentRoute.startsWith('/products') || currentRoute.startsWith('/categories') || currentRoute.startsWith('/units'),
            onTap: () {
              Navigator.pop(context);
              context.push('/products');
            },
          ),
          _DrawerItem(
            icon: Icons.download_done,
            title: 'Receive Items',
            selected: currentRoute.startsWith('/receiving'),
            onTap: () {
              Navigator.pop(context);
              context.push('/receiving/new');
            },
          ),
          const Divider(),
          _DrawerItem(
            icon: Icons.settings,
            title: 'Settings',
            selected: currentRoute.startsWith('/settings'),
            onTap: () {
              Navigator.pop(context);
              context.push('/settings');
            },
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, SessionProvider session) {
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
            'StoryLite',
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
                    session.userName ?? '',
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
                    'Logout',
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
