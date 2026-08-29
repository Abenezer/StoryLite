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
import 'package:storylite/l10n/app_localizations.dart';
import 'package:storylite/features/cash/presentation/cash_transaction_detail.dart';
import 'package:storylite/features/sales/application/sale_service.dart';
import 'package:storylite/features/sales/presentation/sale_detail.dart';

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
    await db.into(db.customer).insert(CustomerCompanion.insert(
          id: 'c1',
          name: 'Tigist',
        ));
  });

  tearDown(() async {
    await db.close();
  });

  Widget buildApp(String id) {
    return MultiProvider(
      providers: [
        Provider<AppDatabase>.value(value: db),
        ChangeNotifierProvider(create: (_) => SessionProvider()),
      ],
      child: MaterialApp(
        home: Scaffold(body: CashTransactionDetailScreen(cashTransactionId: id)),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
  }

  testWidgets('shows type, direction, amount, customer, note and refNo',
      (tester) async {
    final row = await CashService(db).bookCashTransaction(
      direction: 'in',
      type: 'customer_payment',
      amount: 4000,
      customerId: 'c1',
      note: 'Settle balance — Tigist',
      createdBy: 'u1',
    );

    await tester.pumpWidget(buildApp(row.id));
    await tester.pumpAndSettle();

    expect(find.text(row.refNo), findsWidgets);
    expect(find.text('Customer payment'), findsOneWidget);
    expect(find.text('Money In'), findsWidgets);
    expect(find.text('ETB 40.00'), findsWidgets);
    expect(find.text('Tigist'), findsOneWidget);
    expect(find.text('Settle balance — Tigist'), findsOneWidget);
    expect(find.text('Owner'), findsOneWidget);
  });

  testWidgets('a missing transaction shows a not-found message',
      (tester) async {
    await tester.pumpWidget(buildApp('does-not-exist'));
    await tester.pumpAndSettle();

    expect(find.text('Cash transaction not found'), findsOneWidget);
  });

  testWidgets('a sale-linked transaction links to its document', (tester) async {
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
          costPrice: 3000,
          sellingPrice: 5000,
        ));
    await seedBatch(db, itemId: 'p1', quantity: 10, unitCost: 3000);

    // A cash sale books a cash row whose saleId references the sale.
    final result = await SaleService(db, OutboxService(db)).createSale(
      createdBy: 'u1',
      items: [SaleItemInput(itemId: 'p1', quantity: 1, overrideUnitPrice: null)],
    );
    final cashRows = await (db.select(db.cashTransaction)).get();
    expect(cashRows.single.saleId, result.sale.id);

    final router = GoRouter(
      initialLocation: '/cash/transactions/${cashRows.single.id}',
      routes: [
        GoRoute(
            path: '/cash/transactions/:id',
            builder: (context, state) => Scaffold(
                body: CashTransactionDetailScreen(
                    cashTransactionId: state.pathParameters['id']!))),
        GoRoute(
            path: '/sales/:id',
            builder: (context, state) => Scaffold(
                body: SaleDetailScreen(saleId: state.pathParameters['id']!))),
      ],
    );
    await tester.pumpWidget(MultiProvider(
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
    ));
    await tester.pumpAndSettle();

    // The Document row links to the sale by its refNo.
    expect(find.text('Document'), findsOneWidget);
    expect(find.text(result.sale.refNo), findsOneWidget);

    await tester.tap(find.text(result.sale.refNo));
    await tester.pumpAndSettle();

    // Lands on the sale detail, where the invoice action now reads Get Invoice.
    expect(find.text(result.sale.refNo), findsOneWidget);
    expect(find.text('Get Invoice'), findsOneWidget);
  });
}
