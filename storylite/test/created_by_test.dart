import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:provider/provider.dart';

import 'package:storylite/core/database/database.dart';
import 'package:storylite/core/services/auth_service.dart';
import 'package:storylite/core/services/outbox_service.dart';
import 'package:storylite/core/services/session_provider.dart';
import 'package:storylite/features/products/application/product_service.dart';
import 'package:storylite/features/products/presentation/product_form.dart';
import 'package:storylite/features/receiving/application/receiving_service.dart';
import 'package:storylite/features/receiving/presentation/receipt_detail.dart';
import 'package:storylite/features/sales/application/sale_service.dart';
import 'package:storylite/features/sales/presentation/sale_detail.dart';
import 'package:storylite/l10n/app_localizations.dart';

void main() {
  late AppDatabase db;
  late AuthService auth;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    auth = AuthService(db);
    await _seed(db);
  });

  tearDown(() async {
    await db.close();
  });

  Widget wrap(Widget child) {
    return MultiProvider(
      providers: [
        Provider<AppDatabase>.value(value: db),
        ChangeNotifierProvider(create: (_) => SessionProvider()),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: child),
      ),
    );
  }

  testWidgets('sale detail shows the creator name from the event snapshot',
      (tester) async {
    final saleService = SaleService(db, OutboxService(db));
    final sale = await saleService.createSale(
      createdBy: 'op1',
      items: [SaleItemInput(productId: 'p1', quantity: 1)],
    );

    await auth.deleteUser('op1', actingUserId: 'owner1');

    await tester.pumpWidget(wrap(SaleDetailScreen(saleId: sale.sale.id)));
    await tester.pumpAndSettle();

    expect(find.text('Created by Operator One'), findsOneWidget);
    expect(find.text(sale.sale.refNo), findsOneWidget);
  });

  testWidgets('receipt detail shows the creator name after user deletion',
      (tester) async {
    final receivingService =
        ReceivingService(db, OutboxService(db), ProductService(db));
    final receipt = await receivingService.receiveItems(
      createdBy: 'op1',
      items: [
        ReceivingInput(
          productId: 'p1',
          unitId: 'u1',
          quantity: 5,
          costPrice: 3000,
        ),
      ],
    );

    await auth.deleteUser('op1', actingUserId: 'owner1');

    await tester.pumpWidget(wrap(ReceiptDetailScreen(receiptId: receipt.id)));
    await tester.pumpAndSettle();

    expect(find.text('Created by Operator One'), findsOneWidget);
    expect(find.text(receipt.refNo), findsOneWidget);
  });

  testWidgets('product view shows the creator from the stored snapshot',
      (tester) async {
    final productService = ProductService(db);
    final product = await productService.createProduct(
      name: 'Pasta',
      unitId: 'u1',
      costPrice: 1500,
      sellingPrice: 2500,
      createdBy: 'op1',
    );

    await auth.deleteUser('op1', actingUserId: 'owner1');

    await tester.pumpWidget(wrap(ProductFormScreen(productId: product.id)));
    await tester.pumpAndSettle();

    expect(find.text('Created by Operator One'), findsOneWidget);
  });
}

Future<void> _seed(AppDatabase db) async {
  await db.into(db.user).insert(UserCompanion.insert(
    id: 'owner1',
    name: 'Owner',
    pinHash: 'x',
    salt: 'x',
    role: 'owner',
  ));
  await db.into(db.user).insert(UserCompanion.insert(
    id: 'op1',
    name: 'Operator One',
    pinHash: 'x',
    salt: 'x',
    role: 'operator',
  ));

  await db.into(db.settings).insert(SettingsCompanion.insert(
    key: 'deviceId',
    value: '1',
  ));

  await db.into(db.unit).insert(UnitCompanion.insert(
    id: 'u1',
    name: 'Kilogram',
    symbol: 'kg',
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
    quantityOnHand: 10,
  ));
  await db.into(db.inventoryCostLayer).insert(InventoryCostLayerCompanion.insert(
    id: 'l1',
    productId: 'p1',
    originalQuantity: 10,
    remainingQuantity: 10,
    unitCost: 3000,
    sourceTransactionId: 'seed',
  ));
}
