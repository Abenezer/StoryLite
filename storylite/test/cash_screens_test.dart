import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:storylite/core/database/database.dart';
import 'package:storylite/core/services/cash_service.dart';
import 'package:storylite/core/services/outbox_service.dart';
import 'package:storylite/core/services/session_provider.dart';
import 'package:storylite/core/utils/money.dart';
import 'package:storylite/l10n/app_localizations.dart';
import 'package:storylite/features/cash/presentation/book_cash_transaction.dart';
import 'package:storylite/features/cash/presentation/cash_ledger.dart';
import 'package:storylite/features/cash/presentation/cash_reconcile.dart';
import 'package:storylite/features/cash/presentation/customer_balances.dart';
import 'package:storylite/features/cash/presentation/customer_statement.dart';
import 'package:storylite/features/sales/application/sale_service.dart';

import 'test_helpers.dart';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.into(db.settings).insert(SettingsCompanion.insert(
          key: 'deviceId',
          value: '1',
        ));
    await db.into(db.user).insert(UserCompanion.insert(
          id: 'u1',
          name: 'Owner',
          pinHash: 'x',
          salt: 'y',
          role: 'owner',
        ));
  });

  tearDown(() async {
    await db.close();
  });

  Widget buildApp(String path, Widget home) {
    final router = GoRouter(
      initialLocation: path,
      routes: [
        GoRoute(path: path, builder: (context, state) => home),
        GoRoute(
            path: '/home',
            builder: (context, state) =>
                const Scaffold(body: Center(child: Text('home')))),
      ],
    );
    return MultiProvider(
      providers: [
        Provider<AppDatabase>.value(value: db),
        ChangeNotifierProvider(create: (_) => SessionProvider()),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
  }

  Widget buildBalancesApp() {
    final router = GoRouter(
      initialLocation: '/cash/balances',
      routes: [
        GoRoute(
            path: '/cash/balances',
            builder: (context, state) =>
                const Scaffold(body: CustomerBalancesScreen())),
        GoRoute(
            path: '/cash/statement/:id',
            builder: (context, state) => Scaffold(
                body: CustomerStatementScreen(
                    customerId: state.pathParameters['id']!))),
      ],
    );
    return MultiProvider(
      providers: [
        Provider<AppDatabase>.value(value: db),
        ChangeNotifierProvider(create: (_) => SessionProvider()),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
  }

  group('BookCashTransactionScreen', () {
    testWidgets('records an expense as money out with an outbox event',
        (tester) async {
      await tester.pumpWidget(buildApp(
        '/cash/book',
        const Scaffold(body: BookCashTransactionScreen()),
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Money Out'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Type'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Expense').last);
      await tester.pumpAndSettle();

      await tester.enterText(
          find.widgetWithText(TextFormField, 'Amount (ETB)'), '250');
      await tester.tap(find.text('Record Money Out'));
      await tester.pumpAndSettle();

      final rows = await (db.select(db.cashTransaction)).get();
      expect(rows, hasLength(1));
      expect(rows.single.direction, 'out');
      expect(rows.single.type, 'expense');
      expect(rows.single.amount, 25000);

      final events = await (db.select(db.outboxEvent)).get();
      expect(events.single.eventType, 'cash_transaction_booked');
    });

    testWidgets('a customer payment without a customer is rejected',
        (tester) async {
      await tester.pumpWidget(buildApp(
        '/cash/book',
        const Scaffold(body: BookCashTransactionScreen()),
      ));
      await tester.pumpAndSettle();

      await tester.enterText(
          find.widgetWithText(TextFormField, 'Amount (ETB)'), '100');
      await tester.tap(find.text('Record Money In'));
      await tester.pumpAndSettle();

      expect(find.text('Pick a customer for this movement'), findsOneWidget);
      expect(await (db.select(db.cashTransaction)).get(), isEmpty);
    });

    testWidgets('a customer payment with a customer creates the customer row',
        (tester) async {
      await tester.pumpWidget(buildApp(
        '/cash/book',
        const Scaffold(body: BookCashTransactionScreen()),
      ));
      await tester.pumpAndSettle();

      await tester.enterText(
          find.widgetWithText(TextFormField, 'Amount (ETB)'), '100');
      await tester.enterText(
          find.widgetWithText(TextField, 'Customer'), 'Tigist');
      await tester.tap(find.text('Record Money In'));
      await tester.pumpAndSettle();

      final rows = await (db.select(db.cashTransaction)).get();
      expect(rows, hasLength(1));
      expect(rows.single.direction, 'in');
      expect(rows.single.type, 'customer_payment');
      expect(rows.single.customerId, isNot(null));

      final customers = await (db.select(db.customer)).get();
      expect(customers.single.name, 'Tigist');
    });
  });

  group('CashLedgerScreen', () {
    testWidgets('shows the drawer balance and every movement', (tester) async {
      final cashService = CashService(db);
      await cashService.bookCashTransaction(
        direction: 'in',
        type: 'sale',
        amount: 5000,
        createdBy: 'u1',
      );
      await cashService.bookCashTransaction(
        direction: 'out',
        type: 'expense',
        amount: 1500,
        createdBy: 'u1',
      );

      await tester.pumpWidget(buildApp(
        '/cash/ledger',
        const Scaffold(body: CashLedgerScreen()),
      ));
      await tester.pumpAndSettle();

      expect(find.text(formatEtb(3500)), findsOneWidget);
      expect(find.text('Sale'), findsWidgets);
      expect(find.text('Expense'), findsWidgets);
      expect(find.text('+ ETB 50.00'), findsOneWidget);
      expect(find.text('- ETB 15.00'), findsOneWidget);
    });
  });

  group('CashReconcileScreen', () {
    testWidgets('previews expected cash and stores the count', (tester) async {
      final cashService = CashService(db);
      await cashService.bookCashTransaction(
        direction: 'in',
        type: 'sale',
        amount: 8000,
        createdBy: 'u1',
      );
      await cashService.bookCashTransaction(
        direction: 'out',
        type: 'expense',
        amount: 2000,
        createdBy: 'u1',
      );
      // Drift stores DateTime at second granularity; backdate the booked rows
      // so they fall strictly inside the count's [.., now) window.
      await db.update(db.cashTransaction).write(
            CashTransactionCompanion(
              createdAt: Value(
                  DateTime.now().subtract(const Duration(minutes: 5))),
            ),
          );

      await tester.pumpWidget(buildApp(
        '/cash/reconcile',
        const Scaffold(body: CashReconcileScreen()),
      ));
      await tester.pumpAndSettle();

      // Ledger says the drawer should hold 8000 - 2000.
      expect(find.text(formatEtb(6000)), findsOneWidget);

      await tester.enterText(
          find.widgetWithText(TextFormField, 'Cash Available (ETB)'),
          '58');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save Count'));
      await tester.pumpAndSettle();

      final counts = await (db.select(db.cashCount)).get();
      expect(counts, hasLength(1));
      expect(counts.single.expectedCash, 6000);
      expect(counts.single.actualCash, 5800);
      expect(counts.single.difference, -200);

      // The count never creates a cash row.
      expect(await (db.select(db.cashTransaction)).get(), hasLength(2));
    });
  });

  group('CustomerBalancesScreen / CustomerStatementScreen', () {
    testWidgets('drills from balances into a statement with running balance',
        (tester) async {
      await db.into(db.unit).insert(UnitCompanion.insert(
        id: 'u1',
        name: 'Kilogram',
        symbol: 'kg',
        allowsDecimals: const Value(false),
      ));
      await db.into(db.item).insert(ItemCompanion.insert(
        id: 'p1',
        name: 'Sugar',
        unitId: 'u1',
        costPrice: 1000,
        sellingPrice: 3000,
      ));
      await seedBatch(db, itemId: 'p1', quantity: 10, unitCost: 1000);
      await db.into(db.customer).insert(CustomerCompanion.insert(
        id: 'c1',
        name: 'Tigist',
      ));

      final saleService = SaleService(db, OutboxService(db));
      await saleService.createSale(
        createdBy: 'u1',
        items: [
          SaleItemInput(itemId: 'p1', quantity: 1, overrideUnitPrice: null),
        ],
        customer: 'Tigist',
        paymentMethod: 'credit',
      );
      final cashService = CashService(db);
      await cashService.bookCashTransaction(
        direction: 'in',
        type: 'customer_payment',
        amount: 2000,
        customerId: 'c1',
        createdBy: 'u1',
      );

      // Balances list shows the outstanding amount.
      await tester.pumpWidget(buildBalancesApp());
      await tester.pumpAndSettle();
      expect(find.text('Tigist'), findsOneWidget);
      expect(find.textContaining('Owes'), findsOneWidget);

      // Drill into the statement.
      await tester.tap(find.text('Tigist'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Credit sale'), findsWidgets);
      expect(find.textContaining('Payment'), findsOneWidget);

      // The statement offers a Share PDF action (the copy-as-text dialog is
      // gone) and shows a running balance column.
      expect(find.text('Share PDF'), findsOneWidget);
      expect(find.text('Export as text'), findsNothing);
      expect(find.text('Balance'), findsOneWidget);
    });
  });
}
