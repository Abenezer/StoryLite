import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';

import 'package:storylite/app/app.dart';
import 'package:storylite/core/database/database.dart';
import 'package:storylite/features/auth/presentation/login_screen.dart';
import 'package:storylite/features/onboarding/presentation/onboarding_screen.dart';

void main() {
  testWidgets('fresh (empty) database lands on onboarding, not a spinner',
      (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    await tester.pumpWidget(StoryLiteApp(database: db));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    // The login screen must not linger on its loading spinner: the router is
    // created once (not per-build), so the onboarding redirect is not thrown
    // away by a recreated GoRouter resetting to /login.
    expect(find.byType(LoginScreen), findsNothing);
    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.text('Welcome to StoryLite'), findsOneWidget);

    await db.close();
  });
}
