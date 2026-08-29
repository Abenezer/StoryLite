import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:storylite/core/database/database.dart';
import 'package:storylite/core/services/session_provider.dart';
import 'package:storylite/core/services/stock_batch_service.dart';
import 'package:storylite/core/utils/money.dart';
import 'package:storylite/l10n/app_localizations.dart';
import 'package:storylite/features/sales/presentation/create_sale.dart';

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
      child: MaterialApp.router(
        routerConfig: router,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
  }

  testWidgets('items load into the point-of-sale list', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(find.text('Sugar'), findsWidgets);
    expect(find.text('All Items'), findsOneWidget);
    expect(find.textContaining('Stock: 23'), findsWidgets);
    expect(find.text('Granulated white sugar'), findsOneWidget);
    expect(find.byIcon(Icons.add), findsNWidgets(2));
  });

  testWidgets('tapping add once puts item in cart and shows cart bar',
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
    expect(find.textContaining('2 kg'), findsOneWidget);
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
    expect(find.textContaining('4 kg'), findsOneWidget);
    expect(find.text(formatEtb(20000)), findsWidgets);
  });

  testWidgets('override-price item shows editable price and uses it',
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

    // Setting a price adds the item to the cart (1 unit) at the override price.
    expect(find.textContaining('1 Item'), findsOneWidget);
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
    expect(saleItems.first.itemId, 'p2');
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
    expect(find.text('Items'), findsOneWidget);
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

    await tester.tap(find.textContaining('1 Item'));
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
    final onHand =
        await StockBatchService(db).getQuantityOnHand('p1');
    expect(onHand, 21);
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

  testWidgets('default cash sale books a cash receipt in the ledger',
      (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.add).first);
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('1 Item'));
    await tester.pumpAndSettle();

    await tester.tap(
        find.widgetWithText(ElevatedButton, 'Complete Sale (ETB 50.00)'));
    await tester.pumpAndSettle();

    final cash = await (db.select(db.cashTransaction)).get();
    expect(cash, hasLength(1));
    expect(cash.single.direction, 'in');
    expect(cash.single.type, 'sale');
    expect(cash.single.amount, 5000);
    expect(cash.single.saleId, isNot(null));
  });

  testWidgets('credit sale requires a customer and books no cash row',
      (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.add).first);
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('1 Item'));
    await tester.pumpAndSettle();

    // Switch to Credit; the complete button is disabled without a customer.
    await tester.tap(find.text('Credit'));
    await tester.pumpAndSettle();
    expect(find.text('Customer (required)'), findsOneWidget);
    expect(
      find.widgetWithText(ElevatedButton, 'Complete Sale (ETB 50.00)'),
      findsOneWidget,
    );
    final button = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'Complete Sale (ETB 50.00)'),
    );
    expect(button.onPressed, null);

    // Tapping does nothing: no sale, no cash row.
    await tester.tap(
        find.widgetWithText(ElevatedButton, 'Complete Sale (ETB 50.00)'),
        warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(await (db.select(db.sale)).get(), isEmpty);

    // Picking a customer enables completion and records a credit sale.
    await tester.enterText(
        find.widgetWithText(TextField, 'Customer (required)'), 'Tigist');
    await tester.pumpAndSettle();

    await tester.tap(
        find.widgetWithText(ElevatedButton, 'Complete Sale (ETB 50.00)'));
    await tester.pumpAndSettle();

    final sales = await (db.select(db.sale)).get();
    expect(sales, hasLength(1));
    expect(sales.single.paymentMethod, 'credit');
    expect(sales.single.customerId, isNot(null));

    // A credit sale must not touch the cash drawer.
    expect(await (db.select(db.cashTransaction)).get(), isEmpty);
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
        allowPriceOverride: const Value(true),
      ));
  await seedBatch(db, itemId: 'p2', quantity: 15, unitCost: 1000);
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
