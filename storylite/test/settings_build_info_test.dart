import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:provider/provider.dart';

import 'package:storylite/core/database/database.dart';
import 'package:storylite/core/services/locale_provider.dart';
import 'package:storylite/core/services/theme_provider.dart';
import 'package:storylite/core/services/update_info.dart';
import 'package:storylite/core/utils/app_info.dart';
import 'package:storylite/features/settings/presentation/settings_screen.dart';
import 'package:storylite/l10n/app_localizations.dart';

/// A fake [UpdateInfoSource] so the Settings build-info row never touches the
/// real Shorebird engine (which is unavailable in tests and on web).
class FakeUpdateInfoSource implements UpdateInfoSource {
  FakeUpdateInfoSource(this.patchNumber);

  final int? patchNumber;

  @override
  Future<int?> currentPatchNumber() async => patchNumber;
}

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> pumpSettings(
    WidgetTester tester, {
    required UpdateInfoSource updateInfoSource,
  }) async {
    // Tall viewport so the whole Settings ListView (including the version
    // card at the bottom) is built — lazy lists skip offscreen children.
    tester.view.physicalSize = const Size(900, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<AppDatabase>.value(value: db),
          ChangeNotifierProvider<LocaleProvider>(
            create: (_) => LocaleProvider(db),
          ),
          ChangeNotifierProvider<ThemeProvider>(
            create: (_) => ThemeProvider(db),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: SettingsScreen(updateInfoSource: updateInfoSource),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows version plus the installed Shorebird patch number',
      (tester) async {
    await pumpSettings(
      tester,
      updateInfoSource: FakeUpdateInfoSource(3),
    );

    final l10n = AppLocalizations.of(tester.element(find.byType(SettingsScreen)));
    expect(
      find.text('${AppInfo.versionLabel} · ${l10n.patchNumber(3)}'),
      findsOneWidget,
    );
  });

  testWidgets('shows plain version when no patch is installed (base release)',
      (tester) async {
    await pumpSettings(tester, updateInfoSource: FakeUpdateInfoSource(null));

    expect(find.text(AppInfo.versionLabel), findsOneWidget);
    // No "Patch N" suffix appears.
    expect(find.textContaining('Patch'), findsNothing);
  });

  testWidgets(
      'renders version-only row when update info is unavailable (web)',
      (tester) async {
    await pumpSettings(tester, updateInfoSource: FakeUpdateInfoSource(null));

    final l10n = AppLocalizations.of(tester.element(find.byType(SettingsScreen)));
    expect(find.text(l10n.version), findsOneWidget);
    expect(find.text(AppInfo.versionLabel), findsOneWidget);
  });
}