import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:provider/provider.dart';

import 'package:storylite/app/router.dart';
import 'package:storylite/core/database/database.dart';
import 'package:storylite/core/services/activity_service.dart';
import 'package:storylite/core/services/session_provider.dart';
import 'package:storylite/features/settings/presentation/activity_screen.dart';
import 'package:storylite/l10n/app_localizations.dart';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> insertEvent({
    required String id,
    required String eventType,
    required String aggregateType,
    required String aggregateId,
    required Map<String, dynamic> payload,
    required DateTime createdAt,
  }) async {
    await db.into(db.outboxEvent).insert(OutboxEventCompanion.insert(
      id: id,
      eventType: eventType,
      aggregateType: aggregateType,
      aggregateId: aggregateId,
      payload: jsonEncode(payload),
      createdAt: Value(createdAt),
    ));
  }

  Map<String, dynamic> envelope({
    String? actorName,
    int? deviceId,
    String? refNo,
    Map<String, dynamic>? detail,
  }) {
    return {
      if (actorName != null) 'actorName': actorName,
      if (deviceId != null) 'deviceId': deviceId,
      if (refNo != null) 'refNo': refNo,
      if (detail != null) 'detail': detail,
    };
  }

  group('ActivityService', () {
    test('returns events in chronological order, all statuses', () async {
      await insertEvent(
        id: 'e1',
        eventType: 'sale_created',
        aggregateType: 'sale',
        aggregateId: 's1',
        payload: envelope(actorName: 'Op', deviceId: 1, refNo: 'SALE-1-1'),
        createdAt: DateTime(2026, 1, 1, 9, 0),
      );
      await insertEvent(
        id: 'e2',
        eventType: 'product_updated',
        aggregateType: 'product',
        aggregateId: 'p1',
        payload: envelope(actorName: 'Owner', deviceId: 1),
        createdAt: DateTime(2026, 1, 1, 8, 0),
      );
      await insertEvent(
        id: 'e3',
        eventType: 'user_created',
        aggregateType: 'user',
        aggregateId: 'u1',
        payload: envelope(actorName: 'Owner', deviceId: 1),
        createdAt: DateTime(2026, 1, 1, 10, 0),
      );
      // A processed event still appears in the local log.
      await insertEvent(
        id: 'e4',
        eventType: 'sale_voided',
        aggregateType: 'sale',
        aggregateId: 's1',
        payload: envelope(actorName: 'Op', deviceId: 1, refNo: 'SALE-1-1'),
        createdAt: DateTime(2026, 1, 1, 7, 0),
      );
      await (db.update(db.outboxEvent)..where((e) => e.id.equals('e4')))
          .write(const OutboxEventCompanion(status: Value('processed')));

      final items = await ActivityService(db).getActivity();

      expect(items, hasLength(4));
      expect(items.map((i) => i.eventType).toList(), [
        'sale_voided',
        'product_updated',
        'sale_created',
        'user_created',
      ]);
      expect(items.first.deviceId, 1);
    });

    test('filters by event type', () async {
      await insertEvent(
        id: 'e1',
        eventType: 'sale_created',
        aggregateType: 'sale',
        aggregateId: 's1',
        payload: envelope(refNo: 'SALE-1-1'),
        createdAt: DateTime(2026, 1, 1, 9, 0),
      );
      await insertEvent(
        id: 'e2',
        eventType: 'product_created',
        aggregateType: 'product',
        aggregateId: 'p1',
        payload: envelope(),
        createdAt: DateTime(2026, 1, 1, 10, 0),
      );

      final saleOnly = await ActivityService(db).getActivity(eventType: 'sale_created');
      expect(saleOnly, hasLength(1));
      expect(saleOnly.single.refNo, 'SALE-1-1');
    });

    test('resolves actor names from the payload snapshot even after deletion',
        () async {
      await insertEvent(
        id: 'e1',
        eventType: 'sale_created',
        aggregateType: 'sale',
        aggregateId: 's1',
        payload: envelope(
          actorName: 'Operator One',
          deviceId: 1,
          refNo: 'SALE-1-1',
          detail: {'totalAmount': 5000},
        ),
        createdAt: DateTime(2026, 1, 1, 9, 0),
      );

      // No user row exists for the actor — the snapshot still resolves.
      final items = await ActivityService(db).getActivity();
      expect(items.single.actorName, 'Operator One');
      expect(items.single.detail, {'totalAmount': 5000});
    });
  });

  group('ActivityScreen', () {
    testWidgets('owner sees the activity list with event labels and refNo',
        (tester) async {
      await insertEvent(
        id: 'e1',
        eventType: 'sale_created',
        aggregateType: 'sale',
        aggregateId: 's1',
        payload: envelope(
          actorName: 'Operator One',
          deviceId: 1,
          refNo: 'SALE-1-1',
        ),
        createdAt: DateTime(2026, 1, 1, 9, 0),
      );

      final router = createRouter();
      await tester.pumpWidget(MultiProvider(
        providers: [
          Provider<AppDatabase>.value(value: db),
          ChangeNotifierProvider(create: (_) {
            final s = SessionProvider();
            s.login('op1', 'owner', 'Owner');
            return s;
          }),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ));
      router.go('/settings/activity');
      await tester.pumpAndSettle();

      expect(find.text('Sale created'), findsWidgets);
      expect(find.textContaining('SALE-1-1'), findsOneWidget);
      expect(find.textContaining('Operator One'), findsWidgets);
    });

    testWidgets('operator is not shown the activity screen', (tester) async {
      await insertEvent(
        id: 'e1',
        eventType: 'sale_created',
        aggregateType: 'sale',
        aggregateId: 's1',
        payload: envelope(actorName: 'Operator One', refNo: 'SALE-1-1'),
        createdAt: DateTime(2026, 1, 1, 9, 0),
      );

      final router = createRouter();
      await tester.pumpWidget(MultiProvider(
        providers: [
          Provider<AppDatabase>.value(value: db),
          ChangeNotifierProvider(create: (_) {
            final s = SessionProvider();
            s.login('op1', 'operator', 'Operator One');
            return s;
          }),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ));
      router.go('/settings/activity');
      await tester.pumpAndSettle();

      expect(find.text('Sale created'), findsNothing);
      expect(find.text('No activity yet'), findsNothing);
      expect(find.byType(ActivityScreen), findsNothing);
    });
  });
}
