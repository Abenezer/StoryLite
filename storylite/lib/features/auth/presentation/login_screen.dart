import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/database/database.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/session_provider.dart';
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
      setState(() => _error = 'Enter PIN');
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

      if (user.role == 'owner') {
        context.go('/dashboard/owner');
      } else {
        context.go('/dashboard/operator');
      }
    } else {
      setState(() => _error = 'Incorrect PIN');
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

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'StoryLite',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),
                if (_users.length > 1) ...[
                  DropdownButtonFormField<UserData>(
                    initialValue: _selectedUser,
                    decoration: const InputDecoration(
                      labelText: 'User',
                    ),
                    items: _users.map((u) {
                      return DropdownMenuItem(
                        value: u,
                        child: Text(u.name),
                      );
                    }).toList(),
                    onChanged: (u) {
                      setState(() {
                        _selectedUser = u;
                        _error = null;
                        _pinController.clear();
                      });
                    },
                  ),
                  const SizedBox(height: 16),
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
                    labelText: 'PIN',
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
                  child: const Text('Unlock'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
