import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:storylite/core/database/database.dart';
import 'package:storylite/core/services/session_provider.dart';
import 'package:storylite/core/utils/date_format.dart';
import 'package:storylite/core/utils/money.dart';
import 'package:storylite/l10n/app_localizations.dart';
import 'package:storylite/features/inventory/presentation/stock_batches.dart';
import 'package:storylite/features/inventory/presentation/stock_list.dart';

import 'test_helpers.dart';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await _seed(db);
  });

  tearDown(() async {
    await db.close();
  });

  Widget buildApp() {
    final router = GoRouter(
      initialLocation: '/stock',
      routes: [
        GoRoute(
          path: '/stock',
          builder: (context, state) =>
              Scaffold(body: const StockListScreen()),
        ),
        GoRoute(
          path: '/stock/batches/:productId',
          builder: (context, state) => Scaffold(
            body: Center(
              child: Text('batches:${state.pathParameters['productId']}'),
            ),
          ),
        ),
        GoRoute(
          path: '/stock/adjust/:productId',
          builder: (context, state) => Scaffold(
            body: Center(
              child: Text('adjust:${state.pathParameters['productId']}'),
            ),
          ),
        ),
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
      ),
    );
  }

  testWidgets('stock list shows derived on-hand and open-batch count',
      (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(find.text('Sugar'), findsOneWidget);
    expect(find.text('40'), findsOneWidget);
    expect(find.textContaining('2 batches'), findsOneWidget);

    expect(find.text('Soap'), findsOneWidget);
    expect(find.text('15'), findsOneWidget);
    // Single-batch product shows the unit symbol with a 1-batch count.
    expect(find.textContaining('pc · 1 batch'), findsOneWidget);
  });

  testWidgets('tapping a product opens the batch breakdown route',
      (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sugar'));
    await tester.pumpAndSettle();

    expect(find.text('batches:p1'), findsOneWidget);
  });

  testWidgets('tapping the edit icon opens the adjustment route',
      (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.edit).first);
    await tester.pumpAndSettle();

    expect(find.text('adjust:p1'), findsOneWidget);
  });

  testWidgets('batch breakdown screen lists qty, cost, received and expiry',
      (tester) async {
    final router = GoRouter(
      initialLocation: '/stock/batches/p1',
      routes: [
        GoRoute(
          path: '/stock/batches/:productId',
          builder: (context, state) =>
              Scaffold(body: StockBatchesScreen(productId: 'p1')),
        ),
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
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Sugar'), findsOneWidget);
    expect(find.textContaining('on hand across 2 batches'), findsOneWidget);

    expect(find.text('30 remaining'), findsOneWidget);
    expect(find.text('10 remaining'), findsOneWidget);
    expect(find.textContaining(formatEtb(4000)), findsWidgets);
    expect(find.textContaining(formatEtb(4500)), findsWidgets);
    expect(find.textContaining('Received ${formatDate(DateTime(2025, 1, 1))}'),
        findsWidgets);
    expect(find.textContaining('Expires 20/12/2026'), findsOneWidget);
  });
}

Future<void> _seed(AppDatabase db) async {
  await db.into(db.unit).insert(UnitCompanion.insert(
        id: 'u1',
        name: 'Piece',
        symbol: 'pc',
        allowsDecimals: const Value(false),
      ));
  await db.into(db.product).insert(ProductCompanion.insert(
        id: 'p1',
        name: 'Sugar',
        unitId: 'u1',
        costPrice: 4000,
        sellingPrice: 6000,
        hasExpiryDate: const Value(true),
      ));
  await seedBatch(db,
      productId: 'p1',
      quantity: 30,
      unitCost: 4000,
      receivedAt: DateTime(2025, 1, 1),
      expiryDate: DateTime(2026, 6, 1));
  await seedBatch(db,
      productId: 'p1',
      quantity: 10,
      unitCost: 4500,
      receivedAt: DateTime(2025, 2, 1),
      expiryDate: DateTime(2026, 12, 20));

  await db.into(db.product).insert(ProductCompanion.insert(
        id: 'p2',
        name: 'Soap',
        unitId: 'u1',
        costPrice: 1000,
        sellingPrice: 2500,
      ));
  await seedBatch(db, productId: 'p2', quantity: 15, unitCost: 1000);
}
