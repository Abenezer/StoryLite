import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/database/database.dart';
import '../../onboarding/application/onboarding_service.dart';
import '../../../core/services/auth_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  StoreData? _store;
  int _deviceId = 1;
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

    if (mounted) {
      setState(() {
        _store = stores.firstOrNull;
        _deviceId = deviceId;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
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
                Text('Store', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(_store?.name ?? 'Unknown',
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
                Text('Device ID', style: Theme.of(context).textTheme.titleMedium),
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
                Text('Currency', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                const Text('ETB (Ethiopian Birr)',
                    style: TextStyle(fontSize: 16)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.people),
            title: const Text('Manage Users'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/settings/users'),
          ),
        ),
      ],
    );
  }
}
