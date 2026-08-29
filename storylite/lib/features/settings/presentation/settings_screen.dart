import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/database/database.dart';
import '../../../core/services/locale_provider.dart';
import '../../../core/services/theme_provider.dart';
import '../../../core/services/update_info.dart';
import '../../../core/utils/app_info.dart';
import '../../../l10n/app_localizations.dart';
import '../../onboarding/application/onboarding_service.dart';
import '../../../core/services/auth_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, this.updateInfoSource});

  /// Read-only Shorebird patch info; injectable for tests.
  ///
  /// Defaults to the platform-appropriate implementation (a no-op stub on
  /// web, see ADR-0012).
  final UpdateInfoSource? updateInfoSource;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  StoreData? _store;
  int _deviceId = 1;
  int? _patchNumber;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final db = context.read<AppDatabase>();
    final authService = AuthService(db);
    final onboardingService = OnboardingService(db, authService);

    final stores = await db.select(db.store).get();
    final deviceId = await onboardingService.getDeviceId();

    // Reads the Shorebird patch already installed by the engine; never
    // throws, never blocks (web/debug/non-Shorebird builds return null).
    final updateInfo = widget.updateInfoSource ?? createUpdateInfoSource();
    final patchNumber = await updateInfo.currentPatchNumber();

    if (mounted) {
      setState(() {
        _store = stores.firstOrNull;
        _deviceId = deviceId;
        _patchNumber = patchNumber;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    if (_loading) return const Center(child: CircularProgressIndicator());

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.store, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(_store?.name ?? l10n.unknown,
                    style: Theme.of(context).textTheme.bodyLarge),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.deviceId, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text('$_deviceId',
                    style: Theme.of(context).textTheme.bodyLarge),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.currency, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(l10n.currencyValue,
                    style: const TextStyle(fontSize: 16)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.language, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Consumer<LocaleProvider>(
                  builder: (context, lp, _) {
                    return SegmentedButton<String>(
                      segments: [
                        ButtonSegment(value: 'en', label: Text(l10n.english)),
                        ButtonSegment(value: 'am', label: const Text('አማርኛ')),
                      ],
                      selected: {lp.locale.languageCode},
                      onSelectionChanged: (selected) {
                        final code = selected.first;
                        lp.setLocale(Locale(code));
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.theme, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Consumer<ThemeProvider>(
                  builder: (context, tp, _) {
                    return SegmentedButton<String>(
                      segments: [
                        ButtonSegment(
                          value: 'system',
                          label: Text(l10n.themeSystem),
                          icon: const Icon(Icons.brightness_auto),
                        ),
                        ButtonSegment(
                          value: 'light',
                          label: Text(l10n.themeLight),
                          icon: const Icon(Icons.light_mode),
                        ),
                        ButtonSegment(
                          value: 'dark',
                          label: Text(l10n.themeDark),
                          icon: const Icon(Icons.dark_mode),
                        ),
                      ],
                      selected: {tp.themeMode.name},
                      onSelectionChanged: (selected) {
                        final name = selected.first;
                        tp.setThemeMode(
                          name == 'light'
                              ? ThemeMode.light
                              : name == 'dark'
                                  ? ThemeMode.dark
                                  : ThemeMode.system,
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.history),
            title: Text(l10n.activity),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/settings/activity'),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.people),
            title: Text(l10n.manageUsers),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/settings/users'),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(l10n.version),
            // Read-only build info: app version plus the Shorebird patch
            // number when one is installed. No check button — updates are
            // automatic (ADR-0012).
            subtitle: Text(
              _patchNumber == null
                  ? AppInfo.versionLabel
                  : '${AppInfo.versionLabel} · ${l10n.patchNumber(_patchNumber!)}',
            ),
          ),
        ),
      ],
    );
  }
}
