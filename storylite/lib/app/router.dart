import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'app_scaffold.dart';
import 'route_observer.dart';
import '../core/services/session_provider.dart';
import '../l10n/app_localizations.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/dashboard/presentation/dashboard.dart';
import '../features/products/presentation/product_list.dart';
import '../features/products/presentation/product_form.dart';import '../features/products/presentation/category_list.dart';
import '../features/products/presentation/unit_list.dart';
import '../features/sales/presentation/create_sale.dart';
import '../features/sales/presentation/sale_list.dart';
import '../features/sales/presentation/sale_detail.dart';
import '../features/receiving/presentation/receive_items.dart';
import '../features/receiving/presentation/receipt_list.dart';
import '../features/receiving/presentation/receipt_detail.dart';
import '../features/inventory/presentation/stock_list.dart';
import '../features/inventory/presentation/stock_batches.dart';
import '../features/inventory/presentation/stock_adjustment.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/settings/presentation/user_management.dart';
import '../features/settings/presentation/activity_screen.dart';
import '../features/cash/presentation/book_cash_transaction.dart';
import '../features/cash/presentation/cash_ledger.dart';
import '../features/cash/presentation/cash_reconcile.dart';
import '../features/cash/presentation/cash_transaction_detail.dart';
import '../features/cash/presentation/customer_balances.dart';
import '../features/cash/presentation/customer_statement.dart';
import '../features/inventory/presentation/stock_count_pick.dart';
import '../features/inventory/presentation/stock_count_enter.dart';
import '../features/inventory/presentation/stock_count_review.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

GoRouter createRouter() {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/login',
    observers: [routeObserver],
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
        path: '/dashboard',
        pageBuilder: (context, state) {
          final session = Provider.of<SessionProvider>(context, listen: false);
          final isOwner = session.userRole == 'owner';
          final l10n = AppLocalizations.of(context);
          return MaterialPage(
            child: ScaffoldWithSidebar(
              title: l10n.appName,
              actions: isOwner
                  ? [
                      IconButton(
                        icon: const Icon(Icons.settings),
                        onPressed: () => context.push('/settings'),
                      ),
                    ]
                  : null,
              body: const Dashboard(),
            ),
          );
        },
      ),
      GoRoute(
        path: '/products',
        pageBuilder: (context, state) {
          final l10n = AppLocalizations.of(context);
          final statusFilter = ValueNotifier<String>('all');
          return MaterialPage(
            child: ScaffoldWithSidebar(
              titleWidget: _ProductsTitleFilter(filter: statusFilter),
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
              floatingActionButton: FloatingActionButton(
                onPressed: () => context.push('/products/new'),
                tooltip: l10n.newProduct,
                child: const Icon(Icons.add),
              ),
              body: ProductListScreen(statusFilter: statusFilter),
            ),
          );
        },
      ),
      GoRoute(
        path: '/products/new',
        pageBuilder: (context, state) {
          final l10n = AppLocalizations.of(context);
          final initialName = state.uri.queryParameters['name'];
          return MaterialPage(
            child: ScaffoldWithSidebar(
              title: l10n.newProduct,
              body: ProductFormScreen(initialName: initialName),
            ),
          );
        },
      ),
      GoRoute(
        path: '/products/:id',
        pageBuilder: (context, state) {
          final id = state.pathParameters['id']!;
          final l10n = AppLocalizations.of(context);
          return MaterialPage(
            child: ScaffoldWithSidebar(
              title: l10n.product,
              body: ProductFormScreen(productId: id),
            ),
          );
        },
      ),
      GoRoute(
        path: '/categories',
        pageBuilder: (context, state) {
          final l10n = AppLocalizations.of(context);
          return MaterialPage(
            child: ScaffoldWithSidebar(
              title: l10n.categories,
              body: const CategoryListScreen(),
            ),
          );
        },
      ),
      GoRoute(
        path: '/units',
        pageBuilder: (context, state) {
          final l10n = AppLocalizations.of(context);
          return MaterialPage(
            child: ScaffoldWithSidebar(
              title: l10n.units,
              body: const UnitListScreen(),
            ),
          );
        },
      ),
      GoRoute(
        path: '/sales/new',
        pageBuilder: (context, state) {
          final l10n = AppLocalizations.of(context);
          return MaterialPage(
            child: ScaffoldWithSidebar(
              title: l10n.newSale,
              body: const CreateSaleScreen(),
            ),
          );
        },
      ),
      GoRoute(
        path: '/sales',
        pageBuilder: (context, state) {
          final l10n = AppLocalizations.of(context);
          return MaterialPage(
            child: ScaffoldWithSidebar(
              title: l10n.sales,
              body: const SaleListScreen(),
            ),
          );
        },
      ),
      GoRoute(
        path: '/sales/:id',
        pageBuilder: (context, state) {
          final id = state.pathParameters['id']!;
          final l10n = AppLocalizations.of(context);
          return MaterialPage(
            child: ScaffoldWithSidebar(
              title: l10n.saleDetails,
              body: SaleDetailScreen(saleId: id),
            ),
          );
        },
      ),
      GoRoute(
        path: '/receiving/new',
        pageBuilder: (context, state) {
          final l10n = AppLocalizations.of(context);
          return MaterialPage(
            child: ScaffoldWithSidebar(
              title: l10n.receiveItems,
              body: const ReceiveItemsScreen(),
            ),
          );
        },
      ),
      GoRoute(
        path: '/receiving',
        pageBuilder: (context, state) {
          final l10n = AppLocalizations.of(context);
          return MaterialPage(
            child: ScaffoldWithSidebar(
              title: l10n.receivingHistory,
              body: Center(child: Text(l10n.receivingHistory)),
            ),
          );
        },
      ),
      GoRoute(
        path: '/receipts',
        pageBuilder: (context, state) {
          final l10n = AppLocalizations.of(context);
          return MaterialPage(
            child: ScaffoldWithSidebar(
              title: l10n.receipts,
              body: const ReceiptListScreen(),
            ),
          );
        },
      ),
      GoRoute(
        path: '/receipts/:id',
        pageBuilder: (context, state) {
          final id = state.pathParameters['id']!;
          final l10n = AppLocalizations.of(context);
          return MaterialPage(
            child: ScaffoldWithSidebar(
              title: l10n.receiptDetails,
              body: ReceiptDetailScreen(receiptId: id),
            ),
          );
        },
      ),
      GoRoute(
        path: '/stock',
        pageBuilder: (context, state) {
          final l10n = AppLocalizations.of(context);
          return MaterialPage(
            child: ScaffoldWithSidebar(
              title: l10n.stock,
              body: const StockListScreen(),
            ),
          );
        },
      ),
      GoRoute(
        path: '/stock/adjust/:productId',
        pageBuilder: (context, state) {
          final productId = state.pathParameters['productId']!;
          final l10n = AppLocalizations.of(context);
          return MaterialPage(
            child: ScaffoldWithSidebar(
              title: l10n.adjustStock,
              body: StockAdjustmentScreen(productId: productId),
            ),
          );
        },
      ),
      GoRoute(
        path: '/stock/batches/:productId',
        pageBuilder: (context, state) {
          final productId = state.pathParameters['productId']!;
          return MaterialPage(
            child: ScaffoldWithSidebar(
              title: 'Batch Breakdown',
              body: StockBatchesScreen(productId: productId),
            ),
          );
        },
      ),
      GoRoute(
        path: '/settings',
        pageBuilder: (context, state) {
          final session = Provider.of<SessionProvider>(context, listen: false);
          final l10n = AppLocalizations.of(context);
          if (session.userRole != 'owner') {
            return MaterialPage(child: Scaffold(body: const Dashboard()));
          }
          return MaterialPage(
            child: ScaffoldWithSidebar(
              title: l10n.settings,
              body: const SettingsScreen(),
            ),
          );
        },
      ),
      GoRoute(
        path: '/settings/activity',
        pageBuilder: (context, state) {
          final session = Provider.of<SessionProvider>(context, listen: false);
          final l10n = AppLocalizations.of(context);
          if (session.userRole != 'owner') {
            return MaterialPage(child: Scaffold(body: const Dashboard()));
          }
          return MaterialPage(
            child: ScaffoldWithSidebar(
              title: l10n.activity,
              body: const ActivityScreen(),
            ),
          );
        },
      ),
      GoRoute(
        path: '/settings/users',
        pageBuilder: (context, state) {
          final session = Provider.of<SessionProvider>(context, listen: false);
          final l10n = AppLocalizations.of(context);
          if (session.userRole != 'owner') {
            return MaterialPage(child: Scaffold(body: const Dashboard()));
          }
          return MaterialPage(
            child: ScaffoldWithSidebar(
              title: l10n.manageUsers,
              body: const UserManagementScreen(),
            ),
          );
        },
      ),
      GoRoute(
        path: '/cash/book',
        pageBuilder: (context, state) {
          return MaterialPage(
            child: ScaffoldWithSidebar(
              title: 'Book Cash Transaction',
              body: const BookCashTransactionScreen(),
            ),
          );
        },
      ),
      GoRoute(
        path: '/cash/ledger',
        pageBuilder: (context, state) {
          final session = Provider.of<SessionProvider>(context, listen: false);
          if (session.userRole != 'owner') {
            return MaterialPage(child: Scaffold(body: const Dashboard()));
          }
          return MaterialPage(
            child: ScaffoldWithSidebar(
              title: 'Cash Ledger',
              body: const CashLedgerScreen(),
            ),
          );
        },
      ),
      GoRoute(
        path: '/cash/transactions/:id',
        pageBuilder: (context, state) {
          final id = state.pathParameters['id']!;
          final session = Provider.of<SessionProvider>(context, listen: false);
          if (session.userRole != 'owner') {
            return MaterialPage(child: Scaffold(body: const Dashboard()));
          }
          return MaterialPage(
            child: ScaffoldWithSidebar(
              title: 'Cash Transaction',
              body: CashTransactionDetailScreen(cashTransactionId: id),
            ),
          );
        },
      ),
      GoRoute(
        path: '/cash/reconcile',
        pageBuilder: (context, state) {
          final session = Provider.of<SessionProvider>(context, listen: false);
          if (session.userRole != 'owner') {
            return MaterialPage(child: Scaffold(body: const Dashboard()));
          }
          return MaterialPage(
            child: ScaffoldWithSidebar(
              title: 'Reconcile Cash',
              body: const CashReconcileScreen(),
            ),
          );
        },
      ),
      GoRoute(
        path: '/cash/balances',
        pageBuilder: (context, state) {
          final session = Provider.of<SessionProvider>(context, listen: false);
          if (session.userRole != 'owner') {
            return MaterialPage(child: Scaffold(body: const Dashboard()));
          }
          return MaterialPage(
            child: ScaffoldWithSidebar(
              title: 'Customer Balances',
              body: const CustomerBalancesScreen(),
            ),
          );
        },
      ),
      GoRoute(
        path: '/cash/statement/:id',
        pageBuilder: (context, state) {
          final id = state.pathParameters['id']!;
          final session = Provider.of<SessionProvider>(context, listen: false);
          if (session.userRole != 'owner') {
            return MaterialPage(child: Scaffold(body: const Dashboard()));
          }
          return MaterialPage(
            child: ScaffoldWithSidebar(
              title: 'Customer Statement',
              body: CustomerStatementScreen(customerId: id),
            ),
          );
        },
      ),
      GoRoute(
        path: '/stock/count',
        pageBuilder: (context, state) {
          return MaterialPage(
            child: ScaffoldWithSidebar(
              title: 'Count Stock',
              body: const StockCountPickScreen(),
            ),
          );
        },
      ),
      GoRoute(
        path: '/stock/count/enter/:id',
        pageBuilder: (context, state) {
          final id = state.pathParameters['id']!;
          return MaterialPage(
            child: ScaffoldWithSidebar(
              title: 'Blind Count',
              body: StockCountEnterScreen(stockCountId: id),
            ),
          );
        },
      ),
      GoRoute(
        path: '/stock/count/review/:id',
        pageBuilder: (context, state) {
          final id = state.pathParameters['id']!;
          return MaterialPage(
            child: ScaffoldWithSidebar(
              title: 'Review Count',
              body: StockCountReviewScreen(stockCountId: id),
            ),
          );
        },
      ),
    ],
  );
}

/// AppBar title that doubles as an All / Active / Inactive status filter for
/// the product list. The selected value is shared with the list via [filter].
class _ProductsTitleFilter extends StatelessWidget {
  final ValueNotifier<String> filter;

  const _ProductsTitleFilter({required this.filter});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: filter,
      builder: (context, value, _) {
        return PopupMenuButton<String>(
          initialValue: value,
          onSelected: (v) => filter.value = v,
          tooltip: 'Filter products',
          itemBuilder: (context) => [
            for (final entry in productStatusLabels.entries)
              PopupMenuItem(
                value: entry.key,
                child: Text(entry.value),
              ),
          ],
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                productStatusLabels[value] ?? 'All',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
              ),
              const Icon(Icons.arrow_drop_down),
            ],
          ),
        );
      },
    );
  }
}
