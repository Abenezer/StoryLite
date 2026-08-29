import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'app_scaffold.dart';
import 'route_observer.dart';
import '../core/services/session_provider.dart';
import '../l10n/app_localizations.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/dashboard/presentation/dashboard.dart';
import '../features/items/presentation/item_list.dart';
import '../features/items/presentation/item_form.dart';
import '../features/items/presentation/category_list.dart';
import '../features/items/presentation/unit_list.dart';
import '../features/items/presentation/item_import.dart';
import '../features/items/presentation/csv_import_preview.dart';
import '../features/items/application/csv_import_parser.dart';
import '../features/items/application/csv_import_service.dart';
import '../features/sales/presentation/create_sale.dart';
import '../features/sales/presentation/sale_list.dart';
import '../features/sales/presentation/sale_detail.dart';
import '../features/receiving/presentation/receive_items.dart';
import '../features/receiving/presentation/receiving_list.dart';
import '../features/receiving/presentation/receiving_detail.dart';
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
import '../features/vault/presentation/vault_screen.dart';
import '../features/vault/presentation/backup_details_screen.dart';
import '../core/services/vault_service.dart';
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
        path: '/items',
        pageBuilder: (context, state) {
          final l10n = AppLocalizations.of(context);
          final statusFilter = ValueNotifier<String>('all');
          return MaterialPage(
            child: ScaffoldWithSidebar(
              titleWidget: _ItemsTitleFilter(filter: statusFilter),
              actions: [
                IconButton(
                  icon: const Icon(Icons.file_download),
                  tooltip: l10n.downloadTemplate,
                  onPressed: () => downloadItemTemplate(context),
                ),
                Builder(
                  builder: (context) => IconButton(
                    icon: const Icon(Icons.upload_file),
                    tooltip: l10n.importFromCsv,
                    onPressed: () async {
                      final result = await pickAndParseItemCsv(context);
                      if (result == null) return;
                      if (!context.mounted) return;
                      if (!result.hasItems) {
                        await showParseErrorsDialog(context, result);
                        return;
                      }
                      final summary = await context.push<CsvImportSummary>(
                        '/items/import',
                        extra: result,
                      );
                      if (summary != null && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              l10n.importedSummary(summary.created,
                                  summary.updated),
                            ),
                          ),
                        );
                      }
                    },
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add),
                   onPressed: () => context.push('/items/new'),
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
                onPressed: () => context.push('/items/new'),
                tooltip: l10n.newItem,
                child: const Icon(Icons.add),
              ),
              body: ItemListScreen(statusFilter: statusFilter),
            ),
          );
        },
      ),
      GoRoute(
        path: '/items/new',
        pageBuilder: (context, state) {
          final l10n = AppLocalizations.of(context);
          final initialName = state.uri.queryParameters['name'];
          return MaterialPage(
            child: ScaffoldWithSidebar(
              title: l10n.newItem,
              body: ItemFormScreen(initialName: initialName),
            ),
          );
        },
      ),
      GoRoute(
        path: '/items/import',
        pageBuilder: (context, state) {
          final parseResult = state.extra as CsvParseResult;
          final l10n = AppLocalizations.of(context);
          return MaterialPage(
            child: ScaffoldWithSidebar(
              title: l10n.importItems,
              body: CsvImportPreviewScreen(parseResult: parseResult),
            ),
          );
        },
      ),
      GoRoute(
        path: '/items/:id',
        pageBuilder: (context, state) {
          final id = state.pathParameters['id']!;
          final l10n = AppLocalizations.of(context);
          return MaterialPage(
            child: ScaffoldWithSidebar(
              title: l10n.item,
              body: ItemFormScreen(itemId: id),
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
              title: l10n.receiving,
              body: const ReceivingListScreen(),
            ),
          );
        },
      ),
      GoRoute(
        path: '/receiving/:id',
        pageBuilder: (context, state) {
          final id = state.pathParameters['id']!;
          final l10n = AppLocalizations.of(context);
          return MaterialPage(
            child: ScaffoldWithSidebar(
              title: l10n.receivingDetails,
              body: ReceivingDetailScreen(receivingId: id),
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
        path: '/stock/adjust/:itemId',
        pageBuilder: (context, state) {
          final itemId = state.pathParameters['itemId']!;
          final l10n = AppLocalizations.of(context);
          return MaterialPage(
            child: ScaffoldWithSidebar(
              title: l10n.adjustStock,
              body: StockAdjustmentScreen(itemId: itemId),
            ),
          );
        },
      ),
      GoRoute(
        path: '/stock/batches/:itemId',
        pageBuilder: (context, state) {
          final itemId = state.pathParameters['itemId']!;
          final l10n = AppLocalizations.of(context);
          return MaterialPage(
            child: ScaffoldWithSidebar(
              title: l10n.batchBreakdown,
              body: StockBatchesScreen(itemId: itemId),
            ),
          );
        },
      ),
      GoRoute(
        path: '/vault',
        pageBuilder: (context, state) {
          final session = Provider.of<SessionProvider>(context, listen: false);
          if (session.userRole != 'owner') {
            return MaterialPage(child: Scaffold(body: const Dashboard()));
          }
          final l10n = AppLocalizations.of(context);
          return MaterialPage(
            child: ScaffoldWithSidebar(
              title: l10n.dataVault,
              body: const VaultScreen(),
            ),
          );
        },
      ),
      GoRoute(
        path: '/vault/details',
        pageBuilder: (context, state) {
          final session = Provider.of<SessionProvider>(context, listen: false);
          if (session.userRole != 'owner') {
            return MaterialPage(child: Scaffold(body: const Dashboard()));
          }
          final snapshot = state.extra as VaultSnapshot;
          final l10n = AppLocalizations.of(context);
          return MaterialPage(
            child: ScaffoldWithSidebar(
              title: l10n.backupDetails,
              body: BackupDetailsScreen(snapshot: snapshot),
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
          final l10n = AppLocalizations.of(context);
          return MaterialPage(
            child: ScaffoldWithSidebar(
              title: l10n.bookCashTransaction,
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
          final l10n = AppLocalizations.of(context);
          return MaterialPage(
            child: ScaffoldWithSidebar(
              title: l10n.cashLedger,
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
          final l10n = AppLocalizations.of(context);
          return MaterialPage(
            child: ScaffoldWithSidebar(
              title: l10n.cashTransaction,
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
          final l10n = AppLocalizations.of(context);
          return MaterialPage(
            child: ScaffoldWithSidebar(
              title: l10n.reconcileCash,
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
          final l10n = AppLocalizations.of(context);
          return MaterialPage(
            child: ScaffoldWithSidebar(
              title: l10n.customerBalances,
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
          final l10n = AppLocalizations.of(context);
          return MaterialPage(
            child: ScaffoldWithSidebar(
              title: l10n.customerStatement,
              body: CustomerStatementScreen(customerId: id),
            ),
          );
        },
      ),
      GoRoute(
        path: '/stock/count',
        pageBuilder: (context, state) {
          final l10n = AppLocalizations.of(context);
          return MaterialPage(
            child: ScaffoldWithSidebar(
              title: l10n.countStock,
              body: const StockCountPickScreen(),
            ),
          );
        },
      ),
      GoRoute(
        path: '/stock/count/enter/:id',
        pageBuilder: (context, state) {
          final id = state.pathParameters['id']!;
          final l10n = AppLocalizations.of(context);
          return MaterialPage(
            child: ScaffoldWithSidebar(
              title: l10n.blindCount,
              body: StockCountEnterScreen(stockCountId: id),
            ),
          );
        },
      ),
      GoRoute(
        path: '/stock/count/review/:id',
        pageBuilder: (context, state) {
          final id = state.pathParameters['id']!;
          final l10n = AppLocalizations.of(context);
          return MaterialPage(
            child: ScaffoldWithSidebar(
              title: l10n.reviewCount,
              body: StockCountReviewScreen(stockCountId: id),
            ),
          );
        },
      ),
    ],
  );
}

/// AppBar title that doubles as an All / Active / Inactive status filter for
/// the item list. The selected value is shared with the list via [filter].
class _ItemsTitleFilter extends StatelessWidget {
  final ValueNotifier<String> filter;

  const _ItemsTitleFilter({required this.filter});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ValueListenableBuilder<String>(
      valueListenable: filter,
      builder: (context, value, _) {
        return PopupMenuButton<String>(
          initialValue: value,
          onSelected: (v) => filter.value = v,
          tooltip: l10n.filterItems,
          itemBuilder: (context) => [
            for (final key in itemStatusFilterKeys)
              PopupMenuItem(
                value: key,
                child: Text(itemStatusLabel(l10n, key)),
              ),
          ],
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                itemStatusLabel(l10n, value),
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
