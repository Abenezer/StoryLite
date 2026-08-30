import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';

import 'package:storylite/core/database/database.dart';
import 'package:storylite/core/models/store_type.dart';
import 'package:storylite/core/services/catch_otp_service.dart';
import 'package:storylite/core/services/locale_provider.dart';
import 'package:storylite/core/services/session_provider.dart';
import 'package:storylite/features/onboarding/presentation/onboarding_screen.dart';
import 'package:storylite/l10n/app_localizations.dart';

import 'test_helpers.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  Widget buildApp(FakeOtpClient otpClient) {
    final router = GoRouter(
      initialLocation: '/onboarding',
      routes: [
        GoRoute(
          path: '/onboarding',
          builder: (context, state) =>
              Scaffold(body: OnboardingScreen(otpClient: otpClient)),
        ),
        GoRoute(
          path: '/login',
          builder: (context, state) => const Scaffold(body: Text('login-page')),
        ),
      ],
    );
    return MultiProvider(
      providers: [
        Provider<AppDatabase>.value(value: db),
        ChangeNotifierProvider(create: (_) => LocaleProvider(db)),
        ChangeNotifierProvider(create: (_) => SessionProvider()),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
  }

  /// Walks step ① (store info) into step ② (phone + OTP).
  Future<void> fillStoreInfo(WidgetTester tester) async {
    await tester.enterText(find.byType(TextFormField).at(0), 'Abebe Shop');
    await tester.tap(find.byType(DropdownButtonFormField<StoreType>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hardware Store').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(1), 'Alem Teshale');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
  }

  /// Sends a code and verifies it on step ② with the single morphing button.
  /// The fake succeeds, so this auto-advances to step ③ (PIN).
  Future<void> verifyPhone(WidgetTester tester, FakeOtpClient otp) async {
    await tester.enterText(find.byType(TextFormField).at(0), '0911222333');
    await tester.tap(find.text('Send OTP'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(1), '123456');
    await tester.tap(find.text('Verify And Continue'));
    await tester.pumpAndSettle();
  }

  testWidgets('the wizard completes and writes store, owner, and phone',
      (tester) async {
    final otp = FakeOtpClient();
    await tester.pumpWidget(buildApp(otp));
    await tester.pumpAndSettle();

    await fillStoreInfo(tester);
    await verifyPhone(tester, otp);

    // Verification auto-advances to step ③ — no separate Continue.
    expect(find.text('Start'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), '1234');
    await tester.enterText(find.byType(TextFormField).at(1), '1');
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();

    expect(find.text('login-page'), findsOneWidget);

    final store = await (db.select(db.store)).getSingle();
    expect(store.name, 'Abebe Shop');
    expect(store.storeType, StoreType.hardwareStore.code);

    final owner = await (db.select(db.user)).getSingle();
    expect(owner.name, 'Alem Teshale');
    expect(owner.role, 'owner');
    expect(owner.phone, '251911222333');

    // Catch received the identity and the account object.
    expect(otp.lastIdentity, '251911222333');
    expect(otp.lastAccount?.app, 'StoryLite');
    expect(otp.lastAccount?.name, 'Alem Teshale');
    expect(otp.lastAccount?.metaData,
        {'storeName': 'Abebe Shop', 'storeType': 'hardware_store'});
  });

  testWidgets('step ① shows the or separator and the construction supply type',
      (tester) async {
    final otp = FakeOtpClient();
    await tester.pumpWidget(buildApp(otp));
    await tester.pumpAndSettle();

    expect(find.text('or'), findsOneWidget);
    expect(find.text('Open backup file'), findsOneWidget);

    await tester.tap(find.byType(DropdownButtonFormField<StoreType>));
    await tester.pumpAndSettle();
    expect(find.text('Construction Supply'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the language buttons switch and persist the locale',
      (tester) async {
    final otp = FakeOtpClient();
    await tester.pumpWidget(buildApp(otp));
    await tester.pumpAndSettle();

    // English is active by default.
    expect(find.widgetWithText(FilledButton, 'English'), findsOneWidget);

    await tester.tap(find.widgetWithText(OutlinedButton, 'አማርኛ'));
    await tester.pumpAndSettle();

    // Amharic is now the filled/active choice.
    expect(find.widgetWithText(FilledButton, 'አማርኛ'), findsOneWidget);
    expect(find.widgetWithText(OutlinedButton, 'English'), findsOneWidget);

    // The choice is persisted to settings (read back by LocaleProvider).
    final rows = await (db.select(db.settings)
          ..where((s) => s.key.equals('locale')))
        .get();
    expect(rows, hasLength(1));
    expect(rows.first.value, 'am');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('store type is required on step ① — Continue is refused',
      (tester) async {
    final otp = FakeOtpClient();
    await tester.pumpWidget(buildApp(otp));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'Abebe Shop');
    await tester.enterText(find.byType(TextFormField).at(1), 'Alem Teshale');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Required'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
    expect(otp.sendCount, 0);

    final stores = await (db.select(db.store)).get();
    expect(stores, isEmpty);
  });

  testWidgets('an invalid phone is refused before any code is sent',
      (tester) async {
    final otp = FakeOtpClient();
    await tester.pumpWidget(buildApp(otp));
    await tester.pumpAndSettle();

    await fillStoreInfo(tester);

    await tester.enterText(find.byType(TextFormField).at(0), '+254911222333');
    await tester.tap(find.text('Send OTP'));
    await tester.pumpAndSettle();

    expect(find.text('Enter a valid Ethiopian phone number'), findsOneWidget);
    expect(otp.sendCount, 0);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a wrong code reports attempts remaining and stays on step ②',
      (tester) async {
    final otp = FakeOtpClient()..onVerify = () => const OtpInvalidCode(2);
    await tester.pumpWidget(buildApp(otp));
    await tester.pumpAndSettle();

    await fillStoreInfo(tester);
    await verifyPhone(tester, otp);

    expect(find.text('Wrong code. 2 attempt(s) remaining.'), findsOneWidget);
    // The single button stays on verify — retry is allowed, no advance.
    expect(find.text('Verify And Continue'), findsOneWidget);
    expect(find.text('Start'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the third wrong attempt offers a new code', (tester) async {
    final otp = FakeOtpClient()..onVerify = () => const OtpTooManyAttempts();
    await tester.pumpWidget(buildApp(otp));
    await tester.pumpAndSettle();

    await fillStoreInfo(tester);
    await verifyPhone(tester, otp);

    expect(find.text('Too many attempts. Send a new code.'), findsOneWidget);
    // The OTP field is locked again and a fresh code can be requested.
    expect(find.text('Send OTP'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the resend cooldown counts down after sending', (tester) async {
    final otp = FakeOtpClient();
    await tester.pumpWidget(buildApp(otp));
    await tester.pumpAndSettle();

    await fillStoreInfo(tester);
    await tester.enterText(find.byType(TextFormField).at(0), '0911222333');
    await tester.tap(find.text('Send OTP'));
    await tester.pumpAndSettle();

    expect(find.text('Resend in 60s'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    expect(find.text('Resend in 55s'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('abandoning mid-wizard leaves the database empty',
      (tester) async {
    final otp = FakeOtpClient();
    await tester.pumpWidget(buildApp(otp));
    await tester.pumpAndSettle();

    await fillStoreInfo(tester);
    await verifyPhone(tester, otp);

    // Auto-advanced to the PIN step, but nothing committed.
    expect(find.text('Start'), findsOneWidget);
    final stores = await (db.select(db.store)).get();
    expect(stores, isEmpty);
    final users = await (db.select(db.user)).get();
    expect(users, isEmpty);
    final settings = await (db.select(db.settings)).get();
    expect(settings, isEmpty);

    await tester.pumpWidget(const SizedBox());
  });
}