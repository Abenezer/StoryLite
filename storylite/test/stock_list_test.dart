import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:storylite/app/route_observer.dart';
import 'package:storylite/core/database/database.dart';
import 'package:storylite/core/services/session_provider.dart';
import 'package:storylite/core/utils/date_format.dart';
import 'package:storylite/core/utils/money.dart';
import 'package:storylite/l10n/app_localizations.dart';
import 'package:storylite/features/inventory/application/stock_period.dart';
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
      observers: [routeObserver],
      routes: [
        GoRoute(
          path: '/stock',
          builder: (context, state) =>
              Scaffold(body: const StockListScreen()),
        ),
        GoRoute(
          path: '/stock/batches/:itemId',
          builder: (context, state) => Scaffold(
            body: Center(
              child: Text('batches:${state.pathParameters['itemId']}'),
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

  testWidgets('stock cards show derived on-hand, unit and open-batch count',
      (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(find.text('Sugar'), findsOneWidget);
    expect(find.text('40'), findsNWidgets(2));
    expect(find.text('2 batches'), findsOneWidget);

    expect(find.text('Soap'), findsOneWidget);
    expect(find.text('15'), findsNWidgets(2));
    // Single-batch product shows the unit with a 1-batch count.
    expect(find.text('1 batch'), findsOneWidget);
    expect(find.text('pc'), findsNWidgets(2));

    // On-hand quantity sits to the left of the item name.
    final onHand = tester.getTopLeft(find.text('40').first);
    final name = tester.getTopLeft(find.text('Sugar'));
    expect(onHand.dx, lessThan(name.dx));
  });

  testWidgets('wide viewport renders a multi-column grid without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    // No exception/overflow, and the grid shows both seeded items.
    expect(find.text('Sugar'), findsOneWidget);
    expect(find.text('Soap'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('movement figures default to zero and no-count hint shows',
      (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    // No movements and no applied count: all-time window, all zeros.
    expect(find.text('Sold'), findsNWidgets(2));
    expect(find.text('Received'), findsNWidgets(2));
    expect(find.text('Adjusted'), findsNWidgets(2));
    expect(find.text('0'), findsNWidgets(6));
    expect(
      find.text('No stock count applied yet — showing all movement'),
      findsOneWidget,
    );
  });

  testWidgets('movement figures reflect the selected period', (tester) async {
    await db.into(db.stockMovement).insert(StockMovementCompanion.insert(
          id: seedUuid.v7(),
          itemId: 'p1',
          quantityChange: -5,
          type: 'sale',
          referenceType: 'sale',
          referenceId: 's1',
          createdAt: Value(DateTime.now()),
        ));

    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    // Default "Since Last Count" falls back to all-time: the sale shows as 5.
    expect(find.text('5'), findsOneWidget);
    expect(find.text('Since Last Count'), findsOneWidget);

    await tester.tap(find.byType(DropdownButton<StockPeriodOption>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Today').last);
    await tester.pumpAndSettle();

    // The sale was created now, so it is inside "Today" too.
    expect(find.text('5'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(
      find.text('No stock count applied yet — showing all movement'),
      findsNothing,
    );
  });

  testWidgets('switching from since-last-count to today refreshes figures',
      (tester) async {
    await db.into(db.stockMovement).insert(StockMovementCompanion.insert(
          id: seedUuid.v7(),
          itemId: 'p1',
          quantityChange: -5,
          type: 'sale',
          referenceType: 'sale',
          referenceId: 's1',
          createdAt: Value(DateTime.now().subtract(const Duration(days: 1))),
        ));

    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    // All-time (since last count, no count yet): yesterday's sale shows as 5.
    expect(find.text('5'), findsOneWidget);

    await tester.tap(find.byType(DropdownButton<StockPeriodOption>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Today').last);
    await tester.pumpAndSettle();

    // Yesterday's sale is outside "Today": the figure must refresh to 0.
    expect(find.text('5'), findsNothing);
  });

  testWidgets('tapping a card opens the batch breakdown route', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sugar'));
    await tester.pumpAndSettle();

    expect(find.text('batches:p1'), findsOneWidget);
  });

  testWidgets('the list no longer exposes the adjust action', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.edit), findsNothing);
  });

  testWidgets('batch breakdown screen lists qty, cost, received and expiry',
      (tester) async {
    final router = GoRouter(
      initialLocation: '/stock/batches/p1',
      routes: [
        GoRoute(
          path: '/stock/batches/:itemId',
          builder: (context, state) =>
              Scaffold(body: StockBatchesScreen(itemId: 'p1')),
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
  await db.into(db.item).insert(ItemCompanion.insert(
        id: 'p1',
        name: 'Sugar',
        unitId: 'u1',
        costPrice: 4000,
        sellingPrice: 6000,
        hasExpiryDate: const Value(true),
      ));
  await seedBatch(db,
      itemId: 'p1',
      quantity: 30,
      unitCost: 4000,
      receivedAt: DateTime(2025, 1, 1),
      expiryDate: DateTime(2026, 6, 1));
  await seedBatch(db,
      itemId: 'p1',
      quantity: 10,
      unitCost: 4500,
      receivedAt: DateTime(2025, 2, 1),
      expiryDate: DateTime(2026, 12, 20));

  await db.into(db.item).insert(ItemCompanion.insert(
        id: 'p2',
        name: 'Soap',
        unitId: 'u1',
        costPrice: 1000,
        sellingPrice: 2500,
      ));
  await seedBatch(db, itemId: 'p2', quantity: 15, unitCost: 1000);
}
