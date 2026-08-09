import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'app_scaffold.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/dashboard/presentation/owner_dashboard.dart';
import '../features/dashboard/presentation/operator_dashboard.dart';
import '../features/products/presentation/product_list.dart';
import '../features/products/presentation/product_form.dart';
import '../features/products/presentation/category_list.dart';
import '../features/products/presentation/unit_list.dart';
import '../features/sales/presentation/create_sale.dart';
import '../features/sales/presentation/sale_list.dart';
import '../features/sales/presentation/sale_detail.dart';
import '../features/receiving/presentation/receive_items.dart';
import '../features/inventory/presentation/stock_list.dart';
import '../features/inventory/presentation/stock_adjustment.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/settings/presentation/user_management.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

GoRouter createRouter() {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/login',
    routes: [
      GoRoute(
        path: '/login',
        pageBuilder: (context, state) => const MaterialPage(child: LoginScreen()),
      ),
      GoRoute(
        path: '/onboarding',
        pageBuilder: (context, state) => const MaterialPage(child: OnboardingScreen()),
      ),
      GoRoute(
        path: '/dashboard/owner',
        pageBuilder: (context, state) => MaterialPage(
          child: ScaffoldWithSidebar(
            title: 'StoryLite',
            actions: [
              IconButton(
                icon: const Icon(Icons.settings),
                onPressed: () => context.push('/settings'),
              ),
            ],
            body: const OwnerDashboard(),
          ),
        ),
      ),
      GoRoute(
        path: '/dashboard/operator',
        pageBuilder: (context, state) => MaterialPage(
          child: ScaffoldWithSidebar(
            title: 'StoryLite',
            body: const OperatorDashboard(),
          ),
        ),
      ),
      GoRoute(
        path: '/products',
        pageBuilder: (context, state) => MaterialPage(
          child: ScaffoldWithSidebar(
            title: 'Products',
            actions: [
              IconButton(
                icon: const Icon(Icons.add),
                onPressed: () => context.push('/products/new'),
              ),
              IconButton(
                icon: const Icon(Icons.category),
                onPressed: () => context.push('/categories'),
              ),
              IconButton(
                icon: const Icon(Icons.straighten),
                onPressed: () => context.push('/units'),
              ),
            ],
            body: const ProductListScreen(),
          ),
        ),
      ),
      GoRoute(
        path: '/products/new',
        pageBuilder: (context, state) => MaterialPage(
          child: ScaffoldWithSidebar(
            title: 'New Product',
            body: const ProductFormScreen(),
          ),
        ),
      ),
      GoRoute(
        path: '/products/:id',
        pageBuilder: (context, state) {
          final id = state.pathParameters['id']!;
          return MaterialPage(
            child: ScaffoldWithSidebar(
              title: 'Product',
              body: ProductFormScreen(productId: id),
            ),
          );
        },
      ),
      GoRoute(
        path: '/categories',
        pageBuilder: (context, state) => MaterialPage(
          child: ScaffoldWithSidebar(
            title: 'Categories',
            body: const CategoryListScreen(),
          ),
        ),
      ),
      GoRoute(
        path: '/units',
        pageBuilder: (context, state) => MaterialPage(
          child: ScaffoldWithSidebar(
            title: 'Units',
            body: const UnitListScreen(),
          ),
        ),
      ),
      GoRoute(
        path: '/sales/new',
        pageBuilder: (context, state) => MaterialPage(
          child: ScaffoldWithSidebar(
            title: 'New Sale',
            body: const CreateSaleScreen(),
          ),
        ),
      ),
      GoRoute(
        path: '/sales',
        pageBuilder: (context, state) => MaterialPage(
          child: ScaffoldWithSidebar(
            title: 'Sales',
            body: const SaleListScreen(),
          ),
        ),
      ),
      GoRoute(
        path: '/sales/:id',
        pageBuilder: (context, state) {
          final id = state.pathParameters['id']!;
          return MaterialPage(
            child: ScaffoldWithSidebar(
              title: 'Sale Details',
              body: SaleDetailScreen(saleId: id),
            ),
          );
        },
      ),
      GoRoute(
        path: '/receiving/new',
        pageBuilder: (context, state) => MaterialPage(
          child: ScaffoldWithSidebar(
            title: 'Receive Items',
            body: const ReceiveItemsScreen(),
          ),
        ),
      ),
      GoRoute(
        path: '/receiving',
        pageBuilder: (context, state) => MaterialPage(
          child: ScaffoldWithSidebar(
            title: 'Receiving History',
            body: const Center(child: Text('Receiving History')),
          ),
        ),
      ),
      GoRoute(
        path: '/stock',
        pageBuilder: (context, state) => MaterialPage(
          child: ScaffoldWithSidebar(
            title: 'Stock',
            body: const StockListScreen(),
          ),
        ),
      ),
      GoRoute(
        path: '/stock/adjust/:productId',
        pageBuilder: (context, state) {
          final productId = state.pathParameters['productId']!;
          return MaterialPage(
            child: ScaffoldWithSidebar(
              title: 'Adjust Stock',
              body: StockAdjustmentScreen(productId: productId),
            ),
          );
        },
      ),
      GoRoute(
        path: '/settings',
        pageBuilder: (context, state) => MaterialPage(
          child: ScaffoldWithSidebar(
            title: 'Settings',
            body: const SettingsScreen(),
          ),
        ),
      ),
      GoRoute(
        path: '/settings/users',
        pageBuilder: (context, state) => MaterialPage(
          child: ScaffoldWithSidebar(
            title: 'Manage Users',
            body: const UserManagementScreen(),
          ),
        ),
      ),
    ],
  );
}
