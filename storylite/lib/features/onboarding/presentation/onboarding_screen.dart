import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/database/database.dart';
import '../../../core/services/auth_service.dart';
import '../../../l10n/app_localizations.dart';
import '../../vault/presentation/import_backup_flow.dart';
import '../application/onboarding_service.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _storeNameController = TextEditingController();
  final _ownerNameController = TextEditingController();
  final _pinController = TextEditingController();
  final _deviceIdController = TextEditingController(text: '1');
  bool _isSubmitting = false;

  @override
  void dispose() {
    _storeNameController.dispose();
    _ownerNameController.dispose();
    _pinController.dispose();
    _deviceIdController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final db = context.read<AppDatabase>();
      final authService = AuthService(db);
      final onboardingService = OnboardingService(db, authService);

      await onboardingService.completeOnboarding(
        storeName: _storeNameController.text.trim(),
        ownerName: _ownerNameController.text.trim(),
        pin: _pinController.text.trim(),
        deviceId: int.tryParse(_deviceIdController.text.trim()) ?? 1,
      );

      if (mounted) context.go('/login');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content:
                  Text(AppLocalizations.of(context).setupFailedDetail('$e'))),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  /// The device-transfer door: open a `.storylite` file instead of setting up
  /// a new store. The wizard is fully discarded — the imported database brings
  /// its own store, users, and identity (ADR-0015).
  Future<void> _openBackupFile() =>
      runImportBackupFlow(context, requireOwnerPin: true);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.welcomeToStoryLite,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.setupYourStore,
                    style: TextStyle(
                      fontSize: 16,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 40),
                  TextFormField(
                    controller: _storeNameController,
                    decoration: InputDecoration(
                      labelText: l10n.storeName,
                      hintText: l10n.storeNameHint,
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? l10n.required : null,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _ownerNameController,
                    decoration: InputDecoration(
                      labelText: l10n.yourName,
                      hintText: l10n.ownerNameHint,
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? l10n.required : null,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _pinController,
                    decoration: InputDecoration(
                      labelText: l10n.pin,
                      hintText: l10n.pinHint,
                    ),
                    keyboardType: TextInputType.number,
                    obscureText: true,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return l10n.required;
                      if (v.trim().length < 4) return l10n.pinMinLength;
                      return null;
                    },
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _deviceIdController,
                    decoration: InputDecoration(
                      labelText: l10n.deviceId,
                      hintText: l10n.deviceIdHint,
                    ),
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return l10n.required;
                      final id = int.tryParse(v.trim());
                      if (id == null || id < 1) {
                        return l10n.mustBePositiveNumber;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.deviceIdDescription,
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: _isSubmitting ? null : _submit,
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(l10n.start),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _isSubmitting ? null : _openBackupFile,
                    icon: const Icon(Icons.folder_open),
                    label: Text(l10n.openBackupFile),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
