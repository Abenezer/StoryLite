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
import 'package:storylite/features/receiving/presentation/receive_items.dart';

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
      initialLocation: '/',
      routes: [
        GoRoute(path: '/', builder: (context, state) => const _Launcher()),
        GoRoute(
          path: '/receiving/new',
          builder: (context, state) => Scaffold(body: ReceiveItemsScreen()),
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
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
  }

  testWidgets('items load with Receive actions', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(find.text('Sugar'), findsWidgets);
    expect(find.text('All Items'), findsOneWidget);
    expect(find.textContaining('Stock: 23'), findsWidgets);
    expect(find.text('Granulated white sugar'), findsOneWidget);
    // Two items => two Receive buttons.
    expect(find.widgetWithText(FilledButton, 'Receive'), findsNWidgets(2));
    // Frequently received section hidden with no prior receipts.
    expect(find.text('Frequently Received'), findsNothing);
  });

  testWidgets('quantity entry adds to session and shows sticky bar',
      (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    await _receive(tester, qty: '20');

    // Sticky bar
    expect(find.textContaining('1 Item · 20 kg'), findsOneWidget);
    // Item list reflects what was just added.
    expect(find.textContaining('Added: +20'), findsWidgets);
  });

  testWidgets('re-receiving the same item updates quantity, no duplicate',
      (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    // Receive Sugar 20, then Sugar 30 again.
    await _receive(tester, qty: '20');
    await _receive(tester, qty: '30');

    expect(find.textContaining('1 Item · 30 kg'), findsOneWidget);
  });

  testWidgets('review sheet shows items, unit cost and summary',
      (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    await _receive(tester, qty: '50', cost: '12');

    await tester.tap(find.textContaining('1 Item · 50 kg'));
    await tester.pumpAndSettle();

    expect(find.text('Receiving Summary'), findsOneWidget);
    expect(find.text('Items'), findsOneWidget);
    expect(find.text('Units'), findsOneWidget);
    expect(find.text('+50'), findsOneWidget);
    expect(find.textContaining('ETB 12.00'), findsWidgets);
    expect(find.text('Additional Details'), findsOneWidget);
  });

  testWidgets('post receipt increases stock and clears session',
      (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    await _receive(tester, qty: '20', cost: '10');

    await tester.tap(find.textContaining('1 Item · 20 kg'));
    await tester.pumpAndSettle();

    // Post button shows the grand total (20 x ETB 10 = ETB 200.00).
    expect(find.textContaining('Post Receiving (ETB 200.00)'), findsOneWidget);

    await tester.tap(
        find.widgetWithText(ElevatedButton, 'Post Receiving (ETB 200.00)'));
    await tester.pumpAndSettle();

    expect(find.text('Items received successfully'), findsOneWidget);

    // A receiving was created
    final receipts = await (db.select(db.receiving)).get();
    expect(receipts, hasLength(1));

    // Stock increased: Sugar 23 + 20 = 43
    final onHand =
        await StockBatchService(db).getQuantityOnHand('p1');
    expect(onHand, 43);
  });

  testWidgets('receipt date is editable and persisted', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    await _receive(tester, qty: '10', cost: '8');

    await tester.tap(find.textContaining('1 Item · 10 kg'));
    await tester.pumpAndSettle();

    // Expand Additional Details and change the receipt date.
    await tester.tap(find.text('Additional Details'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.edit_calendar_outlined));
    await tester.pumpAndSettle();

    // Pick a date: tap the "OK" confirm button that is always available.
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await tester.tap(
        find.widgetWithText(ElevatedButton, 'Post Receiving (ETB 80.00)'));
    await tester.pumpAndSettle();

    final receipts = await (db.select(db.receiving)).get();
    expect(receipts, hasLength(1));
    expect(receipts.first.receivingDate, isNot(null));
  });

  testWidgets('entered unit cost is stored on the receiving item and item',
      (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    await _receive(tester, qty: '20', cost: '35');

    await tester.tap(find.textContaining('1 Item · 20 kg'));
    await tester.pumpAndSettle();
    await tester.tap(
        find.widgetWithText(ElevatedButton, 'Post Receiving (ETB 700.00)'));
    await tester.pumpAndSettle();

    final itemsReceived = await (db.select(db.receivingItem)).get();
    expect(itemsReceived, hasLength(1));
    expect(itemsReceived.first.itemId, 'p1');
    // 35.00 ETB -> 3500 santim
    expect(itemsReceived.first.costPrice, 3500);

    // Item master cost updated to the received cost.
    final item =
        await (db.select(db.item)..where((p) => p.id.equals('p1')))
            .getSingle();
    expect(item.costPrice, 3500);
  });

  testWidgets('supplier captured in additional details is persisted as supplierId',
      (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    await _receive(tester, qty: '10', cost: '8');

    await tester.tap(find.textContaining('1 Item · 10 kg'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Additional Details'));
    await tester.pumpAndSettle();

    await tester.enterText(
        find.widgetWithText(TextField, 'Supplier (optional)'), 'Acme');
    // Let the 200ms suggestion debounce timer finish while the screen is still
    // mounted, so the route-pop teardown below doesn't race a pending rebuild.
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(
        find.widgetWithText(ElevatedButton, 'Post Receiving (ETB 80.00)'));
    await tester.pumpAndSettle();

    final receipts = await (db.select(db.receiving)).get();
    expect(receipts, hasLength(1));
    expect(receipts.first.supplierId, isNot(null));
    // The supplier no longer lives inside the notes text.
    expect(receipts.first.notes, isNot(contains('Acme')));

    final suppliers = await (db.select(db.supplier)).get();
    expect(suppliers, hasLength(1));
    expect(suppliers.single.name, 'Acme');
  });

  testWidgets('typing an existing supplier name reuses the supplier row',
      (tester) async {
    await db.into(db.supplier).insert(SupplierCompanion.insert(
          id: 'sup1',
          name: 'Acme Traders',
        ));

    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    await _receive(tester, qty: '10', cost: '8');

    await tester.tap(find.textContaining('1 Item · 10 kg'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Additional Details'));
    await tester.pumpAndSettle();

    await tester.enterText(
        find.widgetWithText(TextField, 'Supplier (optional)'), 'acme traders');
    // Let the 200ms suggestion debounce timer finish while the screen is still
    // mounted, so the route-pop teardown below doesn't race a pending rebuild.
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(
        find.widgetWithText(ElevatedButton, 'Post Receiving (ETB 80.00)'));
    await tester.pumpAndSettle();

    final suppliers = await (db.select(db.supplier)).get();
    expect(suppliers, hasLength(1));

    final receipts = await (db.select(db.receiving)).get();
    expect(receipts.first.supplierId, 'sup1');
  });

  testWidgets('supplier suggestions appear while typing and can be picked',
      (tester) async {
    await db.into(db.supplier).insert(SupplierCompanion.insert(
          id: 'sup1',
          name: 'Acme Traders',
        ));
    await db.into(db.supplier).insert(SupplierCompanion.insert(
          id: 'sup2',
          name: 'Tulu Farms',
        ));

    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    await _receive(tester, qty: '10', cost: '8');

    await tester.tap(find.textContaining('1 Item · 10 kg'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Additional Details'));
    await tester.pumpAndSettle();

    await tester.enterText(
        find.widgetWithText(TextField, 'Supplier (optional)'), 'acm');
    await tester.pumpAndSettle();

    expect(find.text('Acme Traders'), findsOneWidget);
    await tester.tap(find.text('Acme Traders'));
    await tester.pumpAndSettle();

    await tester.tap(
        find.widgetWithText(ElevatedButton, 'Post Receiving (ETB 80.00)'));
    await tester.pumpAndSettle();

    final receipts = await (db.select(db.receiving)).get();
    expect(receipts.first.supplierId, 'sup1');
  });
}

Future<void> _seed(AppDatabase db) async {
  await db.into(db.unit).insert(UnitCompanion.insert(
        id: 'u1',
        name: 'Kilogram',
        symbol: 'kg',
        allowsDecimals: const Value(false),
      ));
  await db.into(db.item).insert(ItemCompanion.insert(
        id: 'p1',
        name: 'Sugar',
        description: const Value('Granulated white sugar'),
        unitId: 'u1',
        costPrice: 3000,
        sellingPrice: 5000,
      ));
  await seedBatch(db, itemId: 'p1', quantity: 23, unitCost: 3000);
  await db.into(db.item).insert(ItemCompanion.insert(
        id: 'p2',
        name: 'Soap',
        unitId: 'u1',
        costPrice: 1000,
        sellingPrice: 2500,
      ));
  await seedBatch(db, itemId: 'p2', quantity: 15, unitCost: 1000);
  await db.into(db.user).insert(UserCompanion.insert(
        id: 'owner1',
        name: 'Owner',
        pinHash: 'x',
        salt: 'y',
        role: 'owner',
      ));
}

/// Opens the first item's Receive/Edit sheet and submits the given quantity
/// and optional unit cost.
Future<void> _receive(
  WidgetTester tester, {
  required String qty,
  String? cost,
}) async {
  await tester.tap(find.byType(FilledButton).first);
  await tester.pumpAndSettle();

  expect(find.text('Received Quantity (kg)'), findsOneWidget);

  await tester.enterText(
      find.widgetWithText(TextField, 'Received Quantity (kg)'), qty);

  if (cost != null) {
    await tester.enterText(
        find.widgetWithText(TextField, 'Unit Cost (ETB)'), cost);
  }

  await tester.tap(find.text('Add'));
  await tester.pumpAndSettle();
}

/// Home route that pushes the receiving screen so `context.pop()` works.
class _Launcher extends StatefulWidget {
  const _Launcher();

  @override
  State<_Launcher> createState() => _LauncherState();
}

class _LauncherState extends State<_Launcher> {
  bool _pushed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_pushed) {
      _pushed = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.push('/receiving/new');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: Text('home')));
  }
}
