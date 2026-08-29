import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:storylite/app/app_scaffold.dart';
import 'package:storylite/core/database/database.dart';
import 'package:storylite/core/services/session_provider.dart';
import 'package:storylite/core/services/stock_batch_service.dart';
import 'package:storylite/features/receiving/presentation/receive_items.dart';
import 'package:storylite/features/sales/presentation/create_sale.dart';
import 'package:storylite/l10n/app_localizations.dart';

import 'test_helpers.dart';

/// Desktop (>= 1024px) two-pane flows: the sale cart panel and the receiving
/// panel replace the bottom-sheet review, with inline qty/price editing, and
/// completion stays on the screen instead of popping the route.
void main() {
  group('sale cart panel', () {
    late AppDatabase db;

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      await _seedSale(db);
    });

    tearDown(() async => db.close());

    testWidgets('shows empty state and collects added items', (tester) async {
      await _useDesktopSurface(tester);
      await tester.pumpWidget(_harness(db, '/sales/new', CreateSaleScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Cart is empty'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.add).first);
      await tester.pumpAndSettle();

      expect(find.text('Cart is empty'), findsNothing);
      expect(find.text('Sugar'), findsWidgets);
      expect(find.widgetWithText(ElevatedButton, 'Complete Sale (ETB 50.00)'),
          findsOneWidget);
    });

    testWidgets('inline quantity commits and clamps over-stock',
        (tester) async {
      await _useDesktopSurface(tester);
      await tester.pumpWidget(_harness(db, '/sales/new', CreateSaleScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.add).first);
      await tester.pumpAndSettle();

      // 30 exceeds on-hand (23) -> clamp + snackbar.
      await _commitField(tester, const Key('panel-qty-p1'), '30');
      expect(find.textContaining('Only 23 kg in stock'), findsOneWidget);
      expect(find.widgetWithText(ElevatedButton, 'Complete Sale (ETB 1,150.00)'),
          findsOneWidget);

      // Normal entry updates the total.
      await _commitField(tester, const Key('panel-qty-p1'), '2');
      expect(find.widgetWithText(ElevatedButton, 'Complete Sale (ETB 100.00)'),
          findsOneWidget);
    });

    testWidgets('inline price override updates line and persists',
        (tester) async {
      await _useDesktopSurface(tester);
      await tester.pumpWidget(_harness(db, '/sales/new', CreateSaleScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.add).first); // Sugar
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.add).at(1)); // Soap
      await tester.pumpAndSettle();

      // Soap allows price override: set 30 inline.
      await _commitField(tester, const Key('panel-price-p2'), '30');
      expect(find.widgetWithText(ElevatedButton, 'Complete Sale (ETB 80.00)'),
          findsOneWidget);

      await tester.tap(find.widgetWithText(ElevatedButton, 'Complete Sale (ETB 80.00)'));
      await tester.pumpAndSettle();

      final saleItems = await (db.select(db.saleItem)).get();
      expect(saleItems, hasLength(2));
      final soap = saleItems.singleWhere((s) => s.itemId == 'p2');
      expect(soap.unitPrice, 3000);
    });

    testWidgets('completing a sale stays on screen and clears the cart',
        (tester) async {
      await _useDesktopSurface(tester);
      await tester.pumpWidget(_harness(db, '/sales/new', CreateSaleScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.add).first);
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.add).first);
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ElevatedButton, 'Complete Sale (ETB 100.00)'));
      await tester.pumpAndSettle();

      expect(find.text('Sale completed'), findsOneWidget);
      expect(find.text('Cart is empty'), findsOneWidget);
      // Stayed on the sale screen: no pop back to the launcher.
      expect(find.text('home'), findsNothing);

      final sales = await (db.select(db.sale)).get();
      expect(sales, hasLength(1));
      expect(sales.first.totalAmount, 10000);

      // Left pane reloaded with post-sale stock.
      expect(find.textContaining('Stock: 21'), findsWidgets);
    });

    testWidgets('cart survives shrinking from desktop to phone width',
        (tester) async {
      await _useDesktopSurface(tester);
      await tester.pumpWidget(_harness(db, '/sales/new', CreateSaleScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.add).first);
      await tester.pumpAndSettle();

      tester.view.physicalSize = const Size(800, 900);
      await tester.pumpAndSettle();

      // Narrow layout: the sticky bar shows the same staged item.
      expect(find.textContaining('1 Item'), findsOneWidget);
      expect(find.textContaining('ETB 50.00'), findsWidgets);

      tester.view.physicalSize = const Size(1600, 1000);
      await tester.pumpAndSettle();

      // Back on desktop: the panel still holds the line.
      expect(find.byKey(const Key('panel-qty-p1')), findsOneWidget);
      expect(find.text('Cart is empty'), findsNothing);
      expect(find.widgetWithText(ElevatedButton, 'Complete Sale (ETB 50.00)'),
          findsOneWidget);
    });

    testWidgets('cart survives growing from phone to desktop width',
        (tester) async {
      // Narrow start (device pixel ratio pinned to 1 so logical == physical).
      await _useSurface(tester, const Size(800, 900));
      await tester.pumpWidget(_harness(db, '/sales/new', CreateSaleScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.add).first);
      await tester.pumpAndSettle();
      expect(find.textContaining('1 Item'), findsOneWidget);

      await _useSurface(tester, const Size(1600, 1000));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('panel-qty-p1')), findsOneWidget);
      expect(find.text('Cart is empty'), findsNothing);
      expect(find.widgetWithText(ElevatedButton, 'Complete Sale (ETB 50.00)'),
          findsOneWidget);
    });

    testWidgets('cart survives resize through the real app shell',
        (tester) async {
      await _useDesktopSurface(tester);
      await tester
          .pumpWidget(_shellHarness(db, '/sales/new', CreateSaleScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.add).first);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('panel-qty-p1')), findsOneWidget);

      // Shrink: the shell swaps rail for drawer; the staged line must stay.
      await _useSurface(tester, const Size(800, 900));
      await tester.pumpAndSettle();
      expect(find.textContaining('1 Item'), findsOneWidget);

      // Grow back: the panel reappears with the same line.
      await _useDesktopSurface(tester);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('panel-qty-p1')), findsOneWidget);
      expect(find.text('Cart is empty'), findsNothing);
      expect(find.widgetWithText(ElevatedButton, 'Complete Sale (ETB 50.00)'),
          findsOneWidget);
    });
  });

  group('receiving panel', () {
    late AppDatabase db;

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      await _seedReceiving(db);
    });

    tearDown(() async => db.close());

    Future<void> _receiveSugar(WidgetTester tester) async {
      await tester.tap(find.widgetWithText(FilledButton, 'Receive').first);
      await tester.pumpAndSettle();
      await tester.enterText(
          find.widgetWithText(TextField, 'Received Quantity (kg)'), '20');
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
    }

    testWidgets('collects entries and edits cost and quantity inline',
        (tester) async {
      await _useDesktopSurface(tester);
      await tester
          .pumpWidget(_harness(db, '/receiving/new', ReceiveItemsScreen()));
      await tester.pumpAndSettle();

      expect(find.text('No items received yet'), findsOneWidget);

      // Receive 20 Sugar @ default cost (ETB 30.00) via the entry dialog.
      await _receiveSugar(tester);

      expect(find.text('No items received yet'), findsNothing);
      expect(find.widgetWithText(ElevatedButton, 'Post Receiving (ETB 600.00)'),
          findsOneWidget);

      // Inline cost edit: 20 x ETB 12.00 = 240.00.
      await _commitField(tester, const Key('panel-cost-p1'), '12');
      expect(find.widgetWithText(ElevatedButton, 'Post Receiving (ETB 240.00)'),
          findsOneWidget);

      // Inline quantity edit: 25 x ETB 12.00 = 300.00.
      await _commitField(tester, const Key('panel-qty-p1'), '25');
      expect(find.widgetWithText(ElevatedButton, 'Post Receiving (ETB 300.00)'),
          findsOneWidget);
    });

    testWidgets('posting stays on screen and clears the session',
        (tester) async {
      await _useDesktopSurface(tester);
      await tester
          .pumpWidget(_harness(db, '/receiving/new', ReceiveItemsScreen()));
      await tester.pumpAndSettle();

      await _receiveSugar(tester);
      await _commitField(tester, const Key('panel-cost-p1'), '10');

      await tester.tap(find.widgetWithText(ElevatedButton, 'Post Receiving (ETB 200.00)'));
      await tester.pumpAndSettle();

      expect(find.text('Items received successfully'), findsOneWidget);
      expect(find.text('No items received yet'), findsOneWidget);
      // Stayed on the receiving screen.
      expect(find.text('home'), findsNothing);

      // 23 seeded on hand + 20 received = 43.
      final onHand = await StockBatchService(db).getQuantityOnHand('p1');
      expect(onHand, 43);

      // Left pane reloaded with post-receiving stock.
      expect(find.textContaining('Stock: 43'), findsWidgets);
    });

    testWidgets('expiry chip appears only for items that track expiry',
        (tester) async {
      await _useDesktopSurface(tester);
      await tester
          .pumpWidget(_harness(db, '/receiving/new', ReceiveItemsScreen()));
      await tester.pumpAndSettle();

      // Receive Milk (hasExpiryDate = true); the entry dialog pre-fills an
      // expiry 30 days out, so the chip shows the date and a clear action.
      await tester.tap(find.widgetWithText(FilledButton, 'Receive').at(1));
      await tester.pumpAndSettle();
      await tester.enterText(
          find.widgetWithText(TextField, 'Received Quantity (kg)'), '10');
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      expect(find.byType(ActionChip), findsOneWidget);
      expect(find.byTooltip('Clear expiry'), findsOneWidget);
    });

    testWidgets('session survives shrinking and growing across the breakpoint',
        (tester) async {
      await _useDesktopSurface(tester);
      await tester
          .pumpWidget(_harness(db, '/receiving/new', ReceiveItemsScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilledButton, 'Receive').first);
      await tester.pumpAndSettle();
      await tester.enterText(
          find.widgetWithText(TextField, 'Received Quantity (kg)'), '20');
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      tester.view.physicalSize = const Size(800, 900);
      await tester.pumpAndSettle();
      expect(find.textContaining('1 Item · 20 kg'), findsOneWidget);

      tester.view.physicalSize = const Size(1600, 1000);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('panel-qty-p1')), findsOneWidget);
      expect(find.text('No items received yet'), findsNothing);
      expect(find.widgetWithText(ElevatedButton, 'Post Receiving (ETB 600.00)'),
          findsOneWidget);
    });
  });
}

Future<void> _useDesktopSurface(WidgetTester tester) =>
    _useSurface(tester, const Size(1600, 1000));

/// Pins the view to a logical size (device pixel ratio 1 so logical ==
/// physical) and tears the override down after the test.
Future<void> _useSurface(WidgetTester tester, Size logicalSize) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = logicalSize;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

/// Commits an inline panel field: enter the text, then send the done action
/// (the fields commit on submit and on focus loss).
Future<void> _commitField(WidgetTester tester, Key key, String text) async {
  await tester.tap(find.byKey(key));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(key), text);
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await tester.pumpAndSettle();
}

Widget _harness(AppDatabase db, String route, Widget screen) {
  final router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => _Launcher(pushTarget: route),
      ),
      GoRoute(
        path: route,
        builder: (context, state) => Scaffold(body: screen),
      ),
    ],
  );
  return _providers(db, router);
}

/// Same harness but routing through the real app shell, whose body layout
/// changes across the desktop breakpoint.
Widget _shellHarness(AppDatabase db, String route, Widget screen) {
  final router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => _Launcher(pushTarget: route),
      ),
      GoRoute(
        path: route,
        builder: (context, state) =>
            ScaffoldWithSidebar(title: 'Test', body: screen),
      ),
    ],
  );
  return _providers(db, router);
}

Widget _providers(AppDatabase db, GoRouter router) {
  return MultiProvider(
    providers: [
      Provider<AppDatabase>.value(value: db),
      ChangeNotifierProvider(create: (_) => SessionProvider()),
    ],
    child: MaterialApp.router(
      routerConfig: router,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
    ),
  );
}

Future<void> _seedSale(AppDatabase db) async {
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
  await seedBatch(db, itemId: 'p1', quantity: 23, unitCost: 3000);
  await db.into(db.item).insert(ItemCompanion.insert(
        id: 'p2',
        name: 'Soap',
        unitId: 'u1',
        costPrice: 1000,
        sellingPrice: 2500,
        allowPriceOverride: const Value(true),
      ));
  await seedBatch(db, itemId: 'p2', quantity: 15, unitCost: 1000);
}

Future<void> _seedReceiving(AppDatabase db) async {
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
  await seedBatch(db, itemId: 'p1', quantity: 23, unitCost: 3000);
  await db.into(db.item).insert(ItemCompanion.insert(
        id: 'p2',
        name: 'Milk',
        unitId: 'u1',
        costPrice: 2000,
        sellingPrice: 3500,
        hasExpiryDate: const Value(true),
      ));
  await seedBatch(db, itemId: 'p2', quantity: 8, unitCost: 2000);
}

/// Home route that pushes the target screen, mirroring real navigation so the
/// desktop flow has a parent route it must NOT pop back to.
class _Launcher extends StatefulWidget {
  final String pushTarget;

  const _Launcher({required this.pushTarget});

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
        if (mounted) context.push(widget.pushTarget);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: Text('home')));
  }
}
