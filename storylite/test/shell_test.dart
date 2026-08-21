import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:storylite/app/app_scaffold.dart';
import 'package:storylite/core/database/database.dart';
import 'package:storylite/core/services/session_provider.dart';
import 'package:storylite/l10n/app_localizations.dart';

void main() {
  late AppDatabase db;
  late SessionProvider session;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    session = SessionProvider();
    session.login('u1', 'owner', 'Dama');
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> pumpShell(WidgetTester tester, String initialLocation) async {
    final router = GoRouter(
      initialLocation: initialLocation,
      routes: [
        GoRoute(
          path: '/dashboard',
          pageBuilder: (context, state) => MaterialPage(
            child: ScaffoldWithSidebar(
              title: 'Dashboard',
              body: const Text('dash-body'),
            ),
          ),
        ),
        GoRoute(
          path: '/items',
          pageBuilder: (context, state) => MaterialPage(
            child: ScaffoldWithSidebar(
              title: 'Items',
              body: const Text('items-body'),
            ),
          ),
        ),
        GoRoute(
          path: '/sales/new',
          pageBuilder: (context, state) => MaterialPage(
            child: ScaffoldWithSidebar(
              title: 'New Sale',
              body: const Text('sale-body'),
            ),
          ),
        ),
      ],
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<AppDatabase>.value(value: db),
          ChangeNotifierProvider<SessionProvider>.value(value: session),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> useWideScreen(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<void> useNarrowScreen(WidgetTester tester) async {
    tester.view.physicalSize = const Size(420, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('wide screen shows NavigationRail and no drawer', (tester) async {
    await useWideScreen(tester);
    await pumpShell(tester, '/dashboard');

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(Drawer), findsNothing);
    expect(find.text('Dashboard'), findsOneWidget);
    // No hamburger in the AppBar on wide screens.
    expect(find.byIcon(Icons.menu), findsNothing);
    expect(find.text('dash-body'), findsOneWidget);
  });

  testWidgets('narrow screen keeps the drawer and shows no rail',
      (tester) async {
    await useNarrowScreen(tester);
    await pumpShell(tester, '/dashboard');

    expect(find.byType(NavigationRail), findsNothing);
    // On desktop the closed drawer renders as a controller, not the Drawer
    // subtree (which is only built once opened).
    expect(find.byType(DrawerController, skipOffstage: false), findsOneWidget);
    expect(find.byIcon(Icons.menu), findsOneWidget);
  });

  Finder inAppBar(IconData icon) =>
      find.descendant(of: find.byType(AppBar), matching: find.byIcon(icon));

  testWidgets('rail-reached top-level section shows a Home affordance',
      (tester) async {
    await useWideScreen(tester);
    await pumpShell(tester, '/dashboard');

    // No Home affordance in the AppBar on the dashboard itself (the rail's
    // Home destination icon is not part of the AppBar).
    expect(inAppBar(Icons.home), findsNothing);

    // Navigate via the rail destination (go semantics).
    await tester.tap(find.text('Items'));
    await tester.pumpAndSettle();

    expect(find.text('items-body'), findsOneWidget);
    expect(inAppBar(Icons.home), findsOneWidget);

    // Home takes the user back to the dashboard.
    await tester.tap(inAppBar(Icons.home));
    await tester.pumpAndSettle();

    expect(find.text('dash-body'), findsOneWidget);
    expect(inAppBar(Icons.home), findsNothing);
  });

  testWidgets('collapsed state is persisted in Settings and restores',
      (tester) async {
    await useWideScreen(tester);
    await pumpShell(tester, '/dashboard');

    // Expanded by default: shortcut cards are visible.
    expect(find.text('New Sale'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.store));
    await tester.pumpAndSettle();

    // Collapsed: cards become icon buttons, labels hidden.
    expect(find.text('New Sale'), findsNothing);
    expect(find.byIcon(Icons.add_shopping_cart), findsOneWidget);

    final row = await (db.select(db.settings)
      ..where((s) => s.key.equals('sidebar_collapsed')))
        .getSingle();
    expect(row.value, 'true');

    // Expand again.
    await tester.tap(find.byIcon(Icons.store));
    await tester.pumpAndSettle();

    expect(find.text('New Sale'), findsOneWidget);
    final row2 = await (db.select(db.settings)
      ..where((s) => s.key.equals('sidebar_collapsed')))
        .getSingle();
    expect(row2.value, 'false');
  });

  testWidgets('sidebar shortcuts show today counts', (tester) async {
    await useWideScreen(tester);
    await db.into(db.sale).insert(SaleCompanion.insert(
          id: 's1',
          refNo: 'SALE-1-1',
          createdBy: '',
          totalAmount: 5000,
        ));
    await db.into(db.receiving).insert(ReceivingCompanion.insert(
          id: 'r1',
          refNo: 'REC-1-1',
          createdBy: '',
        ));

    await pumpShell(tester, '/dashboard');

    expect(find.text('New Sale'), findsOneWidget);
    expect(find.text('New Receiving'), findsOneWidget);
    expect(find.text('1 today'), findsNWidgets(2));
  });
}