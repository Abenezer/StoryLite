import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:storylite/core/database/database.dart';
import 'package:storylite/core/services/session_provider.dart';
import 'package:storylite/core/services/stock_batch_service.dart';
import 'package:storylite/features/products/presentation/product_form.dart';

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
            path: '/products/new',
            builder: (context, state) =>
                const Scaffold(body: ProductFormScreen())),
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

  Future<void> _fillRequiredFields(WidgetTester tester) async {
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Product Name'), 'Sugar');
    // The Unit dropdown is the second dropdown on the form.
    await tester.tap(find.bySubtype<DropdownButtonFormField<dynamic>>().at(1));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kilogram (kg)').last);
    await tester.pumpAndSettle();
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Cost Price (ETB)'), '30');
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Selling Price (ETB)'), '50');
  }

  Future<void> _pumpForm(WidgetTester tester) async {
    // A tall viewport so the whole (lazy) ListView form is built at once.
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();
  }

  testWidgets('negative initial stock is rejected with a validation message',
      (tester) async {
    await _pumpForm(tester);

    await _fillRequiredFields(tester);
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Initial Stock (quantity)'), '-3');

    await tester.tap(find.text('Create Product'));
    await tester.pumpAndSettle();

    expect(find.text('Must be zero or more'), findsOneWidget);
    expect(await (db.select(db.product)).get(), isEmpty);
    expect(await (db.select(db.stockBatch)).get(), isEmpty);
  });

  testWidgets('initial stock of zero books no adjustment', (tester) async {
    await _pumpForm(tester);

    await _fillRequiredFields(tester);
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Initial Stock (quantity)'), '0');

    await tester.tap(find.text('Create Product'));
    await tester.pumpAndSettle();

    final products = await (db.select(db.product)).get();
    expect(products, hasLength(1));
    expect(await StockBatchService(db).getQuantityOnHand(products.single.id), 0);
  });

  testWidgets('add new category creates the category and selects it',
      (tester) async {
    await _pumpForm(tester);

    // Open the category dropdown and pick "Add new category…".
    await tester.tap(find.bySubtype<DropdownButtonFormField<dynamic>>().first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add new category…').last);
    await tester.pumpAndSettle();

    await tester.enterText(
        find.widgetWithText(TextField, 'Category name'), 'Beverages');
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();

    // The new category is created and selected in the dropdown.
    final categories = await (db.select(db.productCategory)).get();
    expect(categories, hasLength(1));
    expect(categories.single.name, 'Beverages');
    expect(find.text('Beverages'), findsOneWidget);

    // Creating the product files it under the new category.
    await _fillRequiredFields(tester);
    await tester.tap(find.text('Create Product'));
    await tester.pumpAndSettle();

    final products = await (db.select(db.product)).get();
    expect(products, hasLength(1));
    expect(products.single.categoryId, categories.single.id);
  });
}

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
        if (mounted) context.push('/products/new');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: Text('home')));
  }
}
