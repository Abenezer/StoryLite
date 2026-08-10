import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:storylite/core/database/database.dart';
import 'package:storylite/core/services/session_provider.dart';
import 'package:storylite/features/receiving/presentation/receive_items.dart';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.into(db.unit).insert(UnitCompanion.insert(
          id: 'u1', name: 'Kilogram', symbol: 'kg',
          allowsDecimals: const Value(false),
        ));
    await db.into(db.product).insert(ProductCompanion.insert(
          id: 'p1', name: 'Extra Long Product Name That Wraps', unitId: 'u1',
          costPrice: 3000, sellingPrice: 5000,
        ));
    await db.into(db.stock).insert(StockCompanion.insert(
          productId: 'p1', quantityOnHand: 23,
        ));
    await db.into(db.product).insert(ProductCompanion.insert(
          id: 'p2', name: 'Another Very Long Product Name Here', unitId: 'u1',
          costPrice: 1000, sellingPrice: 2500,
        ));
    await db.into(db.stock).insert(StockCompanion.insert(
          productId: 'p2', quantityOnHand: 15,
        ));
  });

  tearDown(() async => db.close());

  testWidgets('no overflow at narrow phone width', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(path: '/', builder: (_, __) => const Scaffold(body: Text('home'))),
        GoRoute(path: '/receiving/new',
            builder: (_, __) => Scaffold(body: ReceiveItemsScreen())),
      ],
    );
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<AppDatabase>.value(value: db),
          ChangeNotifierProvider(create: (_) => SessionProvider()),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
  });
}
