import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:storylite/core/database/database.dart';
import 'package:storylite/l10n/app_localizations.dart';
import 'package:storylite/core/services/session_provider.dart';
import 'package:storylite/core/services/stock_batch_service.dart';
import 'package:storylite/features/inventory/presentation/stock_count_pick.dart';
import 'package:storylite/features/inventory/presentation/stock_count_enter.dart';
import 'package:storylite/features/inventory/presentation/stock_count_review.dart';

import 'test_helpers.dart';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.into(db.settings).insert(SettingsCompanion.insert(
          key: 'deviceId',
          value: '3',
        ));
    await db.into(db.user).insert(UserCompanion.insert(
          id: 'u1',
          name: 'Owner',
          pinHash: 'x',
          salt: 'y',
          role: 'owner',
        ));
    await _seedItem(db, id: 'p1', name: 'Sugar');
    await _seedItem(db, id: 'p2', name: 'Soap');
    await seedBatch(db, itemId: 'p1', quantity: 10, unitCost: 3000);
    await seedBatch(db, itemId: 'p2', quantity: 5, unitCost: 1000);
  });

  tearDown(() async {
    await db.close();
  });

  Widget buildApp() {
    final router = GoRouter(
      initialLocation: '/stock/count',
      routes: [
        GoRoute(
            path: '/stock/count',
            builder: (context, state) => const Scaffold(
                body: StockCountPickScreen())),
        GoRoute(
            path: '/stock/count/enter/:id',
            builder: (context, state) => Scaffold(
                body: StockCountEnterScreen(
                    stockCountId: state.pathParameters['id']!))),
        GoRoute(
            path: '/stock/count/review/:id',
            builder: (context, state) => Scaffold(
                body: StockCountReviewScreen(
                    stockCountId: state.pathParameters['id']!))),
        GoRoute(
            path: '/stock',
            builder: (context, state) =>
                const Scaffold(body: Center(child: Text('stock list')))),
      ],
    );
    return MultiProvider(
      providers: [
        Provider<AppDatabase>.value(value: db),
        ChangeNotifierProvider(create: (_) => SessionProvider()),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
  }

  testWidgets('full flow: pick, blind count, review, apply',
      (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    // Step 1: pick products (system quantities visible here for selection).
    expect(find.text('On hand: 10 kg'), findsOneWidget);
    expect(find.text('On hand: 5 kg'), findsOneWidget);
    await tester.tap(find.text('Sugar'));
    await tester.tap(find.text('Soap'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start Counting (2)'));
    await tester.pumpAndSettle();

    // Step 2: blind count — no system quantities shown, free text entry.
    expect(find.text('10'), findsNothing);
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Sugar'), '7');
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Soap'), '8');
    await tester.tap(find.text('Review Differences'));
    await tester.pumpAndSettle();

    // Step 3: review shows the captured system snapshots and the differences.
    expect(find.textContaining('System: 10'), findsOneWidget);
    expect(find.textContaining('Counted: 7'), findsOneWidget);
    expect(find.text('-3'), findsOneWidget);
    expect(find.text('+3'), findsOneWidget);
    expect(find.text('Apply Count'), findsOneWidget);

    // Nothing applied yet.
    final batches = StockBatchService(db);
    expect(await batches.getQuantityOnHand('p1'), 10);

    await tester.tap(find.text('Apply Count'));
    await tester.pumpAndSettle();

    // Applied: on hand matches the physical count, stock list shown.
    expect(find.text('stock list'), findsOneWidget);
    expect(await batches.getQuantityOnHand('p1'), 7);
    expect(await batches.getQuantityOnHand('p2'), 8);

    final events = await (db.select(db.outboxEvent)).get();
    final types = events.map((e) => e.eventType).toList();
    expect(types, contains('stock_count_created'));
    expect(types, contains('stock_count_applied'));
  });

  testWidgets('blind count +/- steppers update the counted quantity',
      (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sugar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start Counting (1)'));
    await tester.pumpAndSettle();

    // Blind count row: plus taps step the value up from empty, minus goes down.
    final plusButtons = find.byIcon(Icons.add);
    final minusButtons = find.byIcon(Icons.remove);

    await tester.tap(plusButtons.first);
    await tester.tap(plusButtons.first);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextFormField, '2'), findsOneWidget);

    await tester.tap(minusButtons.first);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextFormField, '1'), findsOneWidget);

    // Manual typing still works alongside the steppers.
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Sugar'), '7');
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextFormField, '7'), findsOneWidget);

    // Stepping down never goes below zero.
    for (var i = 0; i < 10; i++) {
      await tester.tap(minusButtons.first);
    }
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextFormField, '0'), findsOneWidget);

    // The saved counted quantity reflects the stepper updates.
    await tester.tap(find.text('Review Differences'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Counted: 0'), findsOneWidget);
  });
}

Future<void> _seedItem(AppDatabase db,
    {required String id, required String name}) async {
  final unitId = 'u-$id';
  await db.into(db.unit).insert(UnitCompanion.insert(
        id: unitId,
        name: 'Kilogram',
        symbol: 'kg',
        allowsDecimals: const Value(false),
      ));
  await db.into(db.item).insert(ItemCompanion.insert(
        id: id,
        name: name,
        unitId: unitId,
        costPrice: 1000,
        sellingPrice: 2000,
      ));
}
