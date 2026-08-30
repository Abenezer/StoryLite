import 'dart:io';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cross_file/cross_file.dart';
import 'package:drift/native.dart';
import 'package:file_picker/file_picker.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:sqlite3/sqlite3.dart';

import 'package:storylite/core/database/database.dart';
import 'package:storylite/core/services/active_database.dart';
import 'package:storylite/core/services/auth_service.dart';
import 'package:storylite/core/services/locale_provider.dart';
import 'package:storylite/core/services/session_provider.dart';
import 'package:storylite/core/services/vault_service.dart';
import 'package:storylite/features/onboarding/presentation/onboarding_screen.dart';
import 'package:storylite/l10n/app_localizations.dart';

/// A [PlatformFile] standing in for a real picked backup file on disk.
base class _FakeFile extends PlatformFile {
  @override
  final String name;
  @override
  final Uri uri;

  _FakeFile({required this.name, required this.uri});

  @override
  XFile get xFile => XFile(uri.toFilePath(), name: name);

  @override
  Future<int> length() async => File(uri.toFilePath()).length();

  @override
  Future<Uint8List> readAsBytes() => File(uri.toFilePath()).readAsBytes();

  @override
  Stream<Uint8List> readAsByteStream() async* {
    yield await readAsBytes();
  }
}

/// A [FilePickerPlatform] that returns [path] without opening any dialog.
class _FakePicker extends FilePickerPlatform {
  final String path;

  _FakePicker(this.path);

  @override
  Future<List<PlatformFile>> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    AndroidOptions androidOptions = const AndroidOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async {
    final uri = Uri.file(path);
    return [_FakeFile(name: uri.pathSegments.last, uri: uri)];
  }
}

void main() {
  late Directory tempDir;
  late Directory vaultDir;
  late File dbFile;
  late AppDatabase db;
  late FilePickerPlatform originalPicker;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('onboarding_import_test');
    vaultDir = Directory('${tempDir.path}/vault');
    dbFile = File('${tempDir.path}/storylite.sqlite');

    final raw = sqlite3.open(dbFile.path);
    db = AppDatabase.forTesting(NativeDatabase.opened(raw));

    originalPicker = FilePickerPlatform.instance;
  });

  tearDown(() async {
    FilePickerPlatform.instance = originalPicker;
    await db.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  Widget buildApp() {
    final router = GoRouter(
      initialLocation: '/onboarding',
      routes: [
        GoRoute(
          path: '/onboarding',
          builder: (context, state) => const Scaffold(body: OnboardingScreen()),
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
        Provider<VaultService>.value(
          value: VaultService(db,
              vaultDir: vaultDir.path,
              databasePath: dbFile.path,
              createDatabase: () {
                final raw = sqlite3.open(dbFile.path);
                return AppDatabase.forTesting(NativeDatabase.opened(raw));
              }),
        ),
        ChangeNotifierProvider<ActiveDatabase>(
          create: (_) => ActiveDatabase(db),
        ),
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

  /// Builds a real backup file on a separate database ("another device") with
  /// an owner user, and returns its path.
  Future<String> buildBackupFile({
    required int deviceId,
    required String storeName,
    required String ownerPin,
  }) async {
    final otherVaultDir = Directory('${tempDir.path}/other-vault');
    final otherDbFile = File('${tempDir.path}/other.sqlite');
    final otherRaw = sqlite3.open(otherDbFile.path);
    final otherDb = AppDatabase.forTesting(NativeDatabase.opened(otherRaw));
    addTearDown(otherDb.close);
    await otherDb.into(otherDb.store).insert(
          StoreCompanion.insert(id: 's1', name: storeName),
        );
    await otherDb.into(otherDb.settings).insert(
          SettingsCompanion.insert(key: 'deviceId', value: '$deviceId'),
        );
    await AuthService(otherDb).createUser(
      name: 'Owner',
      pin: ownerPin,
      role: 'owner',
    );
    await AuthService(otherDb).createUser(
      name: 'Kas',
      pin: '2222',
      role: 'operator',
    );
    final otherVault = VaultService(otherDb,
        vaultDir: otherVaultDir.path, databasePath: otherDbFile.path);
    final backup = await otherVault.capture(kind: vaultManualKind);
    return '${otherVaultDir.path}/${backup.fileName}';
  }

  Finder dialogTextField() => find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      );

  testWidgets('the onboarding screen offers the Open backup file door',
      (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(find.text('Open backup file'), findsOneWidget);
    // The wizard still stands beside it — the import path is a fork.
    expect(find.text('Welcome to StoryLite'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
  });

  testWidgets('opening a file without a picker plugin fails gracefully and '
      'keeps the wizard', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Open backup file'));
    await tester.tap(find.text('Open backup file'));
    await tester.pumpAndSettle();

    // FilePicker is unregistered in the test environment, so the flow reports
    // importing unavailable and leaves the wizard untouched (web/no-plugin).
    expect(find.text('Importing is not available here'), findsOneWidget);
    expect(find.text('Welcome to StoryLite'), findsOneWidget);
  });

  testWidgets('a wrong owner PIN is refused and cancelling returns to the '
      'wizard', (tester) async {
    final backupPath = await buildBackupFile(
      deviceId: 7,
      storeName: 'Bonta Shop',
      ownerPin: '1234',
    );
    FilePickerPlatform.instance = _FakePicker(backupPath);

    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Open backup file'));
    await tester.tap(find.text('Open backup file'));
    await tester.pumpAndSettle();

    // The PIN challenge names the incoming store.
    expect(find.text('Verify owner PIN'), findsOneWidget);
    expect(find.textContaining('Bonta Shop'), findsWidgets);

    await tester.enterText(dialogTextField(), '9999');
    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    await tester.pumpAndSettle();

    // Wrong PIN: the challenge stays open with an error.
    expect(find.text('Incorrect PIN'), findsOneWidget);
    expect(find.text('Verify owner PIN'), findsOneWidget);

    // Cancelling discards the import and the wizard is untouched.
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome to StoryLite'), findsOneWidget);
  });

  testWidgets('the right owner PIN confirms the store and lands on login',
      (tester) async {
    final backupPath = await buildBackupFile(
      deviceId: 7,
      storeName: 'Bonta Shop',
      ownerPin: '1234',
    );
    FilePickerPlatform.instance = _FakePicker(backupPath);

    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Open backup file'));
    await tester.tap(find.text('Open backup file'));
    await tester.pumpAndSettle();

    await tester.enterText(dialogTextField(), '1234');
    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    await tester.pumpAndSettle();

    // The confirmation names the store, its users, and its device identity.
    expect(find.text('Store: Bonta Shop · 2 users'), findsOneWidget);
    expect(find.text('Device identity'), findsOneWidget);

    // Accept the identity and the import completes into a fresh login.
    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    await tester.pumpAndSettle();

    expect(find.text('login-page'), findsOneWidget);
  });
}