import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/database/database.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/session_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../onboarding/application/onboarding_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  List<UserData> _users = [];
  UserData? _selectedUser;
  final _pinController = TextEditingController();
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _checkOnboarding();
  }

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _checkOnboarding() async {
    final db = context.read<AppDatabase>();
    final authService = AuthService(db);
    final onboardingService = OnboardingService(db, authService);

    final complete = await onboardingService.isOnboardingComplete();
    if (!complete) {
      if (mounted) context.go('/onboarding');
      return;
    }

    final users = await authService.getUsers();
    if (mounted) {
      setState(() {
        _users = users;
        _loading = false;
        if (users.isNotEmpty) _selectedUser = users.first;
      });
    }
  }

  Future<void> _login() async {
    if (_selectedUser == null) return;

    final pin = _pinController.text.trim();
    if (pin.isEmpty) {
      setState(() => _error = AppLocalizations.of(context).enterPin);
      return;
    }

    final db = context.read<AppDatabase>();
    final authService = AuthService(db);

    final user = await authService.verifyPin(_selectedUser!.id, pin);
    if (!mounted) return;

    if (user != null) {
      _pinController.clear();
      setState(() => _error = null);

      context.read<SessionProvider>().login(user.id, user.role, user.name);

      context.go('/dashboard');
    } else {
      setState(() => _error = AppLocalizations.of(context).incorrectPin);
      _pinController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.appName,
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),
                if (_users.length > 1) ...[
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 16,
                    runSpacing: 16,
                    children: [
                      for (final user in _users)
                        _AccountTile(
                          name: user.name,
                          selected: _selectedUser?.id == user.id,
                          onTap: () {
                            setState(() {
                              _selectedUser = user;
                              _error = null;
                              _pinController.clear();
                            });
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ] else ...[
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Text(
                      _selectedUser?.name ?? '',
                      style: const TextStyle(fontSize: 20),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
                TextFormField(
                  controller: _pinController,
                  decoration: InputDecoration(
                    labelText: l10n.pin,
                    errorText: _error,
                  ),
                  keyboardType: TextInputType.number,
                  obscureText: true,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _login(),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _login,
                  child: Text(l10n.unlock),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A Netflix-style account tile: an initial-based avatar with the user's name
/// beneath it. Selected tiles are outlined so the active account is obvious.
class _AccountTile extends StatelessWidget {
  final String name;
  final bool selected;
  final VoidCallback onTap;

  const _AccountTile({
    required this.name,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final initial = name.isEmpty ? '?' : name[0].toUpperCase();
    final radius = BorderRadius.circular(12);

    return InkWell(
      onTap: onTap,
      borderRadius: radius,
      child: Container(
        width: 110,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: radius,
          color: selected
              ? theme.colorScheme.primaryContainer.withAlpha(80)
              : theme.colorScheme.surfaceContainerHighest,
          border: Border.all(
            color: selected
                ? theme.colorScheme.primary
                : theme.colorScheme.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: selected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.surfaceContainerHighest,
              child: Text(
                initial,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: selected
                      ? theme.colorScheme.onPrimary
                      : theme.colorScheme.primary,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: selected ? FontWeight.w600 : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
