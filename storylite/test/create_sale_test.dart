import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:storylite/core/database/database.dart';
import 'package:storylite/core/services/session_provider.dart';
import 'package:storylite/core/utils/money.dart';
import 'package:storylite/features/sales/presentation/create_sale.dart';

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
          path: '/sales/new',
          builder: (context, state) => Scaffold(body: CreateSaleScreen()),
        ),
      ],
    );
    return MultiProvider(
      providers: [
        Provider<AppDatabase>.value(value: db),
        ChangeNotifierProvider(create: (_) => SessionProvider()),
      ],
      child: MaterialApp.router(routerConfig: router),
    );
  }

  testWidgets('products load into the point-of-sale list', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(find.text('Sugar'), findsWidgets);
    expect(find.text('All Products'), findsOneWidget);
    expect(find.textContaining('Stock: 23'), findsWidgets);
    expect(find.byIcon(Icons.add), findsNWidgets(2));
  });

  testWidgets('tapping add once puts product in cart and shows cart bar',
      (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.add).first);
    await tester.pumpAndSettle();

    // Stepper becomes [-] 1 [+]
    expect(find.text('1'), findsWidgets);
    // Sticky cart bar appears
    expect(find.textContaining('1 Item'), findsOneWidget);
    expect(find.textContaining('ETB 50.00'), findsWidgets);
    // Frequently sold may also appear; cart bar total reflects one Sugar.
    expect(find.text(formatEtb(5000)), findsWidgets);
  });

  testWidgets('quantity stepper increments and cart total updates',
      (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.add).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.add).first);
    await tester.pumpAndSettle();

    // Two items now (Sugar x2) => total ETB 100.00
    expect(find.text('2'), findsWidgets);
    expect(find.text('2 Items'), findsOneWidget);
    expect(find.text(formatEtb(10000)), findsWidgets);
  });

  testWidgets('tapping the stepper number opens manual entry and sets quantity',
      (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    // Add once to reveal the [-] 1 [+] stepper.
    await tester.tap(find.byIcon(Icons.add).first);
    await tester.pumpAndSettle();

    // Tap the quantity number in the middle to open the manual entry sheet.
    await tester.tap(find.text('1').first);
    await tester.pumpAndSettle();

    expect(find.text('Set'), findsOneWidget);

    await tester.enterText(
        find.widgetWithText(TextField, 'Quantity (kg)'), '4');
    await tester.tap(find.text('Set'));
    await tester.pumpAndSettle();

    // Cart now shows 4 of Sugar -> 4 items, ETB 200.00.
    expect(find.text('4 Items'), findsOneWidget);
    expect(find.text(formatEtb(20000)), findsWidgets);
  });

  testWidgets('override-price product shows editable price and uses it',
      (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    // Soap (p2) allows price override -> its row shows the Edit price chip.
    expect(find.byIcon(Icons.edit), findsWidgets);

    // Tap the price edit chip for Soap, set a custom unit price.
    await tester.tap(find.byIcon(Icons.edit).first);
    await tester.pumpAndSettle();

    expect(find.text('Set Price'), findsOneWidget);
    await tester.enterText(
        find.widgetWithText(TextField, 'Unit Price (ETB)'), '30');
    await tester.tap(find.text('Set Price'));
    await tester.pumpAndSettle();

    // Setting a price adds the product to the cart (1 unit) at the override price.
    expect(find.text('1 Item'), findsOneWidget);
    expect(find.text(formatEtb(3000)), findsWidgets);

    // Open checkout: the line shows the overridden price.
    await tester.tap(find.textContaining('1 Item'));
    await tester.pumpAndSettle();
    expect(find.textContaining('ETB 30.00 each (override)'), findsOneWidget);

    // Complete the sale and confirm the override unit price is persisted.
    await tester.tap(
        find.widgetWithText(ElevatedButton, 'Complete Sale (ETB 30.00)'));
    await tester.pumpAndSettle();

    final saleItems = await (db.select(db.saleItem)).get();
    expect(saleItems, hasLength(1));
    expect(saleItems.first.productId, 'p2');
    expect(saleItems.first.unitPrice, 3000); // ETB 30.00 override
  });

  testWidgets('checkout sheet opens via cart bar and shows review + summary',
      (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.add).first);
    await tester.pumpAndSettle();

    await tester.tap(find.textContaining('1 Item'));
    await tester.pumpAndSettle();

    expect(find.text('Review sale'), findsOneWidget);
    expect(find.text('Products'), findsOneWidget);
    expect(find.text('Items: 1'), findsNothing); // summary uses rows
    expect(find.text('1'), findsWidgets);
  });

  testWidgets('complete sale clears cart, saves transaction, shows feedback',
      (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.add).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.add).first);
    await tester.pumpAndSettle();

    await tester.tap(find.textContaining('2 Item'));
    await tester.pumpAndSettle();

    await tester.tap(
        find.widgetWithText(ElevatedButton, 'Complete Sale (ETB 100.00)'));
    await tester.pumpAndSettle();

    // Success snackbar
    expect(find.text('Sale completed'), findsOneWidget);

    // A sale row was created
    final sales = await (db.select(db.sale)).get();
    expect(sales, hasLength(1));
    expect(sales.first.totalAmount, 10000);

    // Stock deducted: Sugar 23 - 2 = 21
    final stock = await (db.select(db.stock))
        .get()
        .then((rows) => rows.firstWhere((s) => s.productId == 'p1'));
    expect(stock.quantityOnHand, 21);
  });

  testWidgets('frequently sold section hidden when no sales exist',
      (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();
    expect(find.text('Frequently Sold'), findsNothing);
  });

  testWidgets('customer captured in checkout is persisted as customerId',
      (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.add).first);
    await tester.pumpAndSettle();

    await tester.tap(find.textContaining('1 Item'));
    await tester.pumpAndSettle();

    await tester.enterText(
        find.widgetWithText(TextField, 'Customer (optional)'), 'Meklit');
    await tester.pumpAndSettle();

    await tester.tap(
        find.widgetWithText(ElevatedButton, 'Complete Sale (ETB 50.00)'));
    await tester.pumpAndSettle();

    final sales = await (db.select(db.sale)).get();
    expect(sales, hasLength(1));
    expect(sales.first.customerId, isNot(null));

    final customers = await (db.select(db.customer)).get();
    expect(customers, hasLength(1));
    expect(customers.single.name, 'Meklit');
  });
}

Future<void> _seed(AppDatabase db) async {
  await db.into(db.unit).insert(UnitCompanion.insert(
        id: 'u1',
        name: 'Kilogram',
        symbol: 'kg',
        allowsDecimals: const Value(false),
      ));
  await db.into(db.product).insert(ProductCompanion.insert(
        id: 'p1',
        name: 'Sugar',
        unitId: 'u1',
        costPrice: 3000,
        sellingPrice: 5000,
      ));
  await db.into(db.stock).insert(StockCompanion.insert(
        productId: 'p1',
        quantityOnHand: 23,
      ));
  await db.into(db.inventoryCostLayer).insert(
        InventoryCostLayerCompanion.insert(
          id: 'l1',
          productId: 'p1',
          originalQuantity: 23,
          remainingQuantity: 23,
          unitCost: 3000,
          sourceTransactionId: 'seed',
        ),
      );
  await db.into(db.product).insert(ProductCompanion.insert(
        id: 'p2',
        name: 'Soap',
        unitId: 'u1',
        costPrice: 1000,
        sellingPrice: 2500,
        allowPriceOverride: const Value(true),
      ));
  await db.into(db.stock).insert(StockCompanion.insert(
        productId: 'p2',
        quantityOnHand: 15,
      ));
  await db.into(db.inventoryCostLayer).insert(
        InventoryCostLayerCompanion.insert(
          id: 'l2',
          productId: 'p2',
          originalQuantity: 15,
          remainingQuantity: 15,
          unitCost: 1000,
          sourceTransactionId: 'seed',
        ),
      );
}

/// Home route that pushes the point-of-sale screen, mirroring real navigation
/// so `context.pop()` on completion has a parent route to return to.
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
        if (mounted) context.push('/sales/new');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: Text('home')));
  }
}
