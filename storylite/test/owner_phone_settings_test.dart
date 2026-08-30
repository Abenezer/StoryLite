import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';

import 'package:storylite/core/database/database.dart';
import 'package:storylite/core/services/auth_service.dart';
import 'package:storylite/core/services/session_provider.dart';
import 'package:storylite/features/settings/presentation/user_management.dart';
import 'package:storylite/l10n/app_localizations.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  Widget buildApp() {
    return MultiProvider(
      providers: [
        Provider<AppDatabase>.value(value: db),
        ChangeNotifierProvider(create: (_) => SessionProvider()),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: UserManagementScreen()),
      ),
    );
  }

  testWidgets('the owner entry shows the verified phone, read-only',
      (tester) async {
    await AuthService(db).createUser(
      name: 'Alem Teshale',
      pin: '1234',
      role: 'owner',
      phone: '251911222333',
    );

    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(find.text('Alem Teshale'), findsOneWidget);
    expect(find.text('Owner · +251 91 122 2333'), findsOneWidget);
    // No edit affordance — read-only by construction.
    expect(find.byIcon(Icons.edit), findsNothing);
  });

  testWidgets('a phone-less owner (imported store) renders without a phone',
      (tester) async {
    await AuthService(db).createUser(
      name: 'Owner',
      pin: '1234',
      role: 'owner',
    );

    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.admin_panel_settings), findsOneWidget);
    expect(find.textContaining('+251'), findsNothing);
  });
}