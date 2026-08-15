import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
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
import 'package:storylite/features/cash/presentation/cash_transaction_detail.dart';
import 'package:storylite/features/cash/presentation/customer_statement.dart';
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
    await db.into(db.unit).insert(UnitCompanion.insert(
          id: 'u1',
          name: 'Kilogram',
          symbol: 'kg',
          allowsDecimals: const Value(false),
        ));
    await db.into(db.unit).insert(UnitCompanion.insert(
          id: 'u2',
          name: 'Piece',
          symbol: 'pcs',
          allowsDecimals: const Value(false),
        ));
    await db.into(db.product).insert(ProductCompanion.insert(
          id: 'p1',
          name: 'Sugar',
          unitId: 'u1',
          costPrice: 3000,
          sellingPrice: 5000,
        ));
    await db.into(db.product).insert(ProductCompanion.insert(
          id: 'p2',
          name: 'Soap',
          unitId: 'u2',
          costPrice: 1000,
          sellingPrice: 2500,
        ));
    await seedBatch(db, productId: 'p1', quantity: 20, unitCost: 3000);
    await seedBatch(db, productId: 'p2', quantity: 20, unitCost: 1000);
    await db.into(db.customer).insert(CustomerCompanion.insert(
          id: 'c1',
          name: 'Tigist',
        ));
  });

  tearDown(() async {
    await db.close();
  });

  Widget buildApp() {
    final router = GoRouter(
      initialLocation: '/cash/statement/c1',
      routes: [
        GoRoute(
            path: '/cash/statement/:id',
            builder: (context, state) => Scaffold(
                body: CustomerStatementScreen(
                    customerId: state.pathParameters['id']!))),
        GoRoute(
            path: '/sales/:id',
            builder: (context, state) => Scaffold(
                body: SaleDetailScreen(saleId: state.pathParameters['id']!))),
        GoRoute(
            path: '/cash/transactions/:id',
            builder: (context, state) => Scaffold(
                body: CashTransactionDetailScreen(
                    cashTransactionId: state.pathParameters['id']!))),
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
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
  }

  Future<String> _createCreditSale({int items = 1}) async {
    final saleService = SaleService(db, OutboxService(db));
    final result = await saleService.createSale(
      createdBy: 'u1',
      items: [
        SaleItemInput(productId: 'p1', quantity: 2, overrideUnitPrice: null),
        if (items > 1)
          SaleItemInput(productId: 'p2', quantity: 3, overrideUnitPrice: null),
      ],
      customer: 'Tigist',
      paymentMethod: 'credit',
    );
    return result.sale.id;
  }

  testWidgets('multi-item credit sale expands to its line items',
      (tester) async {
    await _createCreditSale(items: 2);

    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(find.text('Credit sale'), findsWidgets);
    // Line items are hidden until the sale is tapped.
    expect(find.text('Soap'), findsNothing);

    await tester.tap(find.text('Credit sale').first);
    await tester.pumpAndSettle();

    expect(find.text('Sugar'), findsWidgets);
    expect(find.text('Soap'), findsOneWidget);
    expect(find.textContaining('2 kg ×'), findsOneWidget);
    expect(find.textContaining('3 pcs ×'), findsOneWidget);
  });

  testWidgets('single-item sale stays collapsed and non-expandable',
      (tester) async {
    await _createCreditSale(items: 1);

    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Credit sale').first);
    await tester.pumpAndSettle();

    // No line items revealed.
    expect(find.text('Sugar'), findsNothing);
  });

  testWidgets('sale refNo link navigates to the sale detail', (tester) async {
    final saleId = await _createCreditSale(items: 1);

    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    final sale = await (db.select(db.sale)..where((s) => s.id.equals(saleId)))
        .getSingle();
    await tester.tap(find.text(sale.refNo));
    await tester.pumpAndSettle();

    expect(find.text(sale.refNo), findsOneWidget);
    expect(find.text('Share Receipt'), findsOneWidget);
  });

  testWidgets('settle balance books a customer payment and refreshes',
      (tester) async {
    await _createCreditSale(items: 1); // total ETB 100.00
    final outstanding = await (db.select(db.cashTransaction)).get();
    expect(outstanding, isEmpty);

    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Settle balance'));
    await tester.pumpAndSettle();

    // Pre-filled with the full outstanding amount, editable to a partial one.
    final field = find.widgetWithText(TextField, 'Amount (ETB)');
    expect(field, findsOneWidget);
    expect(find.widgetWithText(TextField, '100.00'), findsOneWidget);

    await tester.enterText(field, '40');
    await tester.tap(find.text('Confirm Payment'));
    await tester.pumpAndSettle();

    final payments = await (db.select(db.cashTransaction)).get();
    expect(payments, hasLength(1));
    expect(payments.single.direction, 'in');
    expect(payments.single.type, 'customer_payment');
    expect(payments.single.amount, 4000);
    expect(payments.single.note, 'Settle balance — Tigist');

    // The statement reloads: the payment shows and the balance drops.
    expect(find.text('Payment'), findsOneWidget);
    expect(find.text(formatEtb(6000)), findsWidgets);
  });

  testWidgets('settle balance rejects an over-amount', (tester) async {
    await _createCreditSale(items: 1); // total ETB 100.00

    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Settle balance'));
    await tester.pumpAndSettle();

    final field = find.widgetWithText(TextField, 'Amount (ETB)');
    await tester.enterText(field, '120');
    await tester.tap(find.text('Confirm Payment'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Cannot settle more'), findsOneWidget);
    expect(await (db.select(db.cashTransaction)).get(), isEmpty);
  });
}
