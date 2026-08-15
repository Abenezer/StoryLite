import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:provider/provider.dart';

import 'package:storylite/core/database/database.dart';
import 'package:storylite/core/services/cash_service.dart';
import 'package:storylite/core/services/session_provider.dart';
import 'package:storylite/features/cash/presentation/cash_transaction_detail.dart';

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
    await db.into(db.customer).insert(CustomerCompanion.insert(
          id: 'c1',
          name: 'Tigist',
        ));
  });

  tearDown(() async {
    await db.close();
  });

  Widget buildApp(String id) {
    return MultiProvider(
      providers: [
        Provider<AppDatabase>.value(value: db),
        ChangeNotifierProvider(create: (_) => SessionProvider()),
      ],
      child: MaterialApp(
        home: Scaffold(body: CashTransactionDetailScreen(cashTransactionId: id)),
      ),
    );
  }

  testWidgets('shows type, direction, amount, customer, note and refNo',
      (tester) async {
    final row = await CashService(db).bookCashTransaction(
      direction: 'in',
      type: 'customer_payment',
      amount: 4000,
      customerId: 'c1',
      note: 'Settle balance — Tigist',
      createdBy: 'u1',
    );

    await tester.pumpWidget(buildApp(row.id));
    await tester.pumpAndSettle();

    expect(find.text(row.refNo), findsWidgets);
    expect(find.text('Customer payment'), findsOneWidget);
    expect(find.text('Money In'), findsWidgets);
    expect(find.text('ETB 40.00'), findsWidgets);
    expect(find.text('Tigist'), findsOneWidget);
    expect(find.text('Settle balance — Tigist'), findsOneWidget);
    expect(find.text('Owner'), findsOneWidget);
  });

  testWidgets('a missing transaction shows a not-found message',
      (tester) async {
    await tester.pumpWidget(buildApp('does-not-exist'));
    await tester.pumpAndSettle();

    expect(find.text('Cash transaction not found'), findsOneWidget);
  });
}
