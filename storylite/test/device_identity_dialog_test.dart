import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:storylite/core/services/vault_service.dart';
import 'package:storylite/features/vault/presentation/device_identity_dialog.dart';
import 'package:storylite/l10n/app_localizations.dart';

void main() {
  Widget buildApp(void Function(BuildContext) open) {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () => open(context),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
  }

  VaultImportInspection inspection({
    String? deviceId = '7',
    List<int> taken = const [7],
  }) {
    return VaultImportInspection(
      check: const VaultImportCheck(null),
      storeName: 'Bonta Shop',
      userCount: 2,
      deviceId: deviceId,
      takenDeviceIds: taken,
    );
  }

  testWidgets('shows the store, user count, incoming identity, and suggestion',
      (tester) async {
    await tester.pumpWidget(
      buildApp((context) => showDeviceIdentityDialog(context, inspection())),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Device identity'), findsOneWidget);
    expect(find.text('Store: Bonta Shop · 2 users'), findsOneWidget);
    expect(
      find.textContaining('numbered with device 7'),
      findsOneWidget,
    );
    expect(find.text('Suggested: 8'), findsOneWidget);
    expect(find.textContaining('history keeps the old identity'),
        findsOneWidget);
    // The field is prefilled with the incoming id (confirm by default).
    expect(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('7'),
      ),
      findsWidgets,
    );
  });

  testWidgets('confirming keeps the incoming identity', (tester) async {
    DeviceIdentityResult? result;
    await tester.pumpWidget(
      buildApp((context) async {
        result = await showDeviceIdentityDialog(context, inspection());
      }),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(result, isNotNull);
    expect(result!.newDeviceId, isNull);
  });

  testWidgets('a taken renumber is refused with a clear error', (tester) async {
    await tester.pumpWidget(
      buildApp((context) =>
          showDeviceIdentityDialog(context, inspection(taken: [3, 7]))),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    // Device 3 was used by an earlier device in the backup's history.
    await tester.enterText(find.byType(TextField), '3');
    await tester.pumpAndSettle();

    expect(find.text('This device ID is already used in the backup'),
        findsOneWidget);
    final continueButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Continue'),
    );
    expect(continueButton.onPressed, isNull);
  });

  testWidgets('a fresh id is returned as a renumber', (tester) async {
    DeviceIdentityResult? result;
    await tester.pumpWidget(
      buildApp((context) async {
        result = await showDeviceIdentityDialog(context, inspection());
      }),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '9');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(result, isNotNull);
    expect(result!.newDeviceId, 9);
  });
}