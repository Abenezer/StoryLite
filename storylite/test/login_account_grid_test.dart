import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:storylite/core/database/database.dart';
import 'package:storylite/l10n/app_localizations.dart';
import 'package:storylite/core/services/auth_service.dart';
import 'package:storylite/core/services/session_provider.dart';
import 'package:storylite/features/auth/presentation/login_screen.dart';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.into(db.settings).insert(SettingsCompanion.insert(
          key: 'onboardingComplete',
          value: 'true',
        ));
    await db.into(db.settings).insert(SettingsCompanion.insert(
          key: 'deviceId',
          value: '1',
        ));
    final auth = AuthService(db);
    await auth.createUser(name: 'Tigist', pin: '1111', role: 'owner');
    await auth.createUser(name: 'Meklit', pin: '2222', role: 'operator');
  });

  tearDown(() async {
    await db.close();
  });

  Widget buildApp() {
    final router = GoRouter(
      initialLocation: '/login',
      routes: [
        GoRoute(
            path: '/login',
            builder: (context, state) => const LoginScreen()),
        GoRoute(
            path: '/dashboard',
            builder: (context, state) =>
                const Scaffold(body: Center(child: Text('dashboard')))),
        GoRoute(
            path: '/onboarding',
            builder: (context, state) =>
                const Scaffold(body: Center(child: Text('onboarding')))),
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

  testWidgets('multiple accounts render as a tappable grid, not a dropdown',
      (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    // No dropdown; both accounts are tiles with their names.
    expect(find.byType(DropdownButtonFormField<UserData>), findsNothing);
    expect(find.text('Tigist'), findsOneWidget);
    expect(find.text('Meklit'), findsOneWidget);
    // Initials-based avatars are present.
    expect(find.text('T'), findsOneWidget);
    expect(find.text('M'), findsOneWidget);
  });

  testWidgets('tapping a tile selects it and unlocks with that PIN',
      (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    // Select Meklit, enter her PIN, and unlock.
    await tester.tap(find.text('Meklit'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'PIN'), '2222');
    await tester.tap(find.text('Unlock'));
    await tester.pumpAndSettle();

    expect(find.text('dashboard'), findsOneWidget);
  });

  testWidgets('a wrong PIN for the selected tile is rejected',
      (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tigist'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'PIN'), '9999');
    await tester.tap(find.text('Unlock'));
    await tester.pumpAndSettle();

    expect(find.text('Incorrect PIN'), findsOneWidget);
    expect(find.text('dashboard'), findsNothing);
  });
}
