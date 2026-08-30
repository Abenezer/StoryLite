import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/config/app_config.dart';
import '../../../core/database/database.dart';
import '../../../core/models/store_type.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/catch_otp_service.dart';
import '../../../core/widgets/language_switch.dart';
import '../../../core/widgets/store_type_dropdown.dart';
import '../../../l10n/app_localizations.dart';
import '../../vault/presentation/import_backup_flow.dart';
import '../application/onboarding_service.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, this.otpClient});

  /// Injected in tests; defaults to the real catch HTTP client (ADR-0017).
  final CatchOtpClient? otpClient;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final CatchOtpClient _otpClient =
      widget.otpClient ?? CatchOtpHttpClient();

  final _storeInfoFormKey = GlobalKey<FormState>();
  final _otpFormKey = GlobalKey<FormState>();
  final _pinFormKey = GlobalKey<FormState>();

  final _storeNameController = TextEditingController();
  final _ownerNameController = TextEditingController();
  final _pinController = TextEditingController();
  final _deviceIdController = TextEditingController(text: '1');
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();

  StoreType? _storeType;
  int _step = 0;
  bool _isSubmitting = false;

  bool _otpSent = false;
  bool _phoneVerified = false;
  int _cooldownSeconds = 0;
  Timer? _cooldownTimer;
  String? _otpError;
  String? _otpNotice;

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    _storeNameController.dispose();
    _ownerNameController.dispose();
    _pinController.dispose();
    _deviceIdController.dispose();
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  /// The verified identity catch expects: E.164, identical in send and verify.
  String? get _normalizedPhone => normalizeEthiopianPhone(_phoneController.text);

  /// Account registered with catch on verification: catch creates an
  /// address-book entry (PERSON, catchId = phone) and upserts the account.
  CatchAccount get _account {
    final name = _ownerNameController.text.trim();
    return CatchAccount(
      app: AppConfig.catchAppId,
      name: name.isEmpty ? null : name,
      metaData: {
        'storeName': _storeNameController.text.trim(),
        'storeType': _storeType?.code,
      },
    );
  }

  void _startCooldown(int seconds) {
    _cooldownTimer?.cancel();
    setState(() => _cooldownSeconds = seconds);
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _cooldownSeconds -= 1;
        if (_cooldownSeconds <= 0) {
          timer.cancel();
          _cooldownSeconds = 0;
        }
      });
    });
  }

  Future<void> _sendCode() async {
    final phone = _normalizedPhone;
    if (phone == null) {
      setState(() => _otpError = AppLocalizations.of(context).invalidPhone);
      return;
    }
    setState(() {
      _otpError = null;
      _otpNotice = null;
      _otpController.clear();
    });

    final result = await _otpClient.sendOtp(identity: phone);
    if (!mounted) return;

    switch (result) {
      case OtpSendSuccess():
        setState(() {
          _otpSent = true;
          _otpNotice = AppLocalizations.of(context).codeSentTo(phone);
        });
        _startCooldown(60);
      case OtpCooldownActive(waitSeconds: final seconds):
        setState(() => _otpSent = true);
        _startCooldown(seconds);
      case OtpSendFailure(message: final message):
        setState(() =>
            _otpError = AppLocalizations.of(context).otpSendFailed(message));
    }
  }

  Future<void> _verifyCode() async {
    final phone = _normalizedPhone;
    if (phone == null) {
      setState(() => _otpError = AppLocalizations.of(context).invalidPhone);
      return;
    }
    final code = _otpController.text.trim();
    if (code.length != 6) {
      setState(() => _otpError = AppLocalizations.of(context).invalidOtp);
      return;
    }
    setState(() => _otpError = null);

    final result = await _otpClient.verifyOtp(
      identity: phone,
      otp: code,
      account: _account,
    );
    if (!mounted) return;

    switch (result) {
      case OtpVerifySuccess():
        setState(() => _phoneVerified = true);
        // Verified — advance straight to the PIN step; no separate continue.
        _goToStep(2);
      case OtpInvalidCode(attemptsRemaining: final attempts):
        setState(() => _otpError =
            AppLocalizations.of(context).attemptsRemaining(attempts));
      case OtpTooManyAttempts():
        setState(() {
          _otpError = AppLocalizations.of(context).tooManyAttempts;
          _otpSent = false;
        });
      case OtpExpired():
        setState(() {
          _otpError = AppLocalizations.of(context).codeExpired;
          _otpSent = false;
        });
      case OtpVerifyFailure(message: final message):
        setState(() => _otpError =
            AppLocalizations.of(context).otpVerifyFailed(message));
    }
  }

  void _onPhoneChanged(String _) {
    if (_otpSent || _phoneVerified) {
      setState(() {
        _otpSent = false;
        _phoneVerified = false;
        _otpError = null;
        _otpNotice = null;
        _otpController.clear();
      });
    }
  }

  Future<void> _submit() async {
    if (!_pinFormKey.currentState!.validate()) return;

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
        storeType: _storeType?.code,
        ownerPhone: _normalizedPhone,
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
  /// its own store, users, and identity (ADR-0015), so no phone/OTP is needed.
  Future<void> _openBackupFile() =>
      runImportBackupFlow(context, requireOwnerPin: true);

  void _goToStep(int step) {
    setState(() {
      _step = step;
      _otpError = null;
      _otpNotice = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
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
                  switch (_step) {
                    0 => _buildStoreInfoStep(l10n),
                    1 => _buildOtpStep(l10n),
                    _ => _buildPinStep(l10n),
                  },
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStoreInfoStep(AppLocalizations l10n) {
    return Form(
      key: _storeInfoFormKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const LanguageSwitchButtons(),
          const SizedBox(height: 24),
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
          StoreTypeDropdown(
            value: _storeType,
            onChanged: (v) => setState(() => _storeType = v),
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
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) {
              if (_storeInfoFormKey.currentState!.validate()) _goToStep(1);
            },
          ),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: () {
              if (_storeInfoFormKey.currentState!.validate()) _goToStep(1);
            },
            child: Text(l10n.continueText),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Expanded(child: Divider()),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  l10n.or,
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              const Expanded(child: Divider()),
            ],
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: _isSubmitting ? null : _openBackupFile,
            icon: const Icon(Icons.folder_open),
            label: Text(l10n.openBackupFile),
          ),
        ],
      ),
    );
  }

  Widget _buildOtpStep(AppLocalizations l10n) {
    final errorColor = Theme.of(context).colorScheme.error;
    return Form(
      key: _otpFormKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _phoneController,
            enabled: !_phoneVerified,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              labelText: l10n.phoneNumber,
              hintText: l10n.phoneNumberHint,
            ),
            textInputAction: TextInputAction.next,
            onChanged: _onPhoneChanged,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _otpController,
            enabled: _otpSent && !_phoneVerified,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: l10n.otpCode,
              hintText: l10n.otpHint,
            ),
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) {
              if (_otpSent && !_phoneVerified) _verifyCode();
            },
          ),
          if (_otpNotice != null) ...[
            const SizedBox(height: 8),
            Text(_otpNotice!, style: TextStyle(fontSize: 12)),
          ],
          if (_otpError != null) ...[
            const SizedBox(height: 8),
            Text(
              _otpError!,
              style: TextStyle(fontSize: 12, color: errorColor),
            ),
          ],
          if (_cooldownSeconds > 0 && !_phoneVerified) ...[
            const SizedBox(height: 8),
            Text(
              l10n.resendInSeconds(_cooldownSeconds),
              style: TextStyle(fontSize: 12, color: errorColor),
            ),
          ],
          const SizedBox(height: 24),
          // One button plays all three roles — its label and action morph:
          // "Send OTP" (send) → "Verify And Continue" (verify, then advance).
          ElevatedButton(
            onPressed: _otpSent
                ? (_phoneVerified ? null : _verifyCode)
                : (_cooldownSeconds > 0 ? null : _sendCode),
            child: Text(_otpSent ? l10n.verifyAndContinue : l10n.sendOtp),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => _goToStep(0),
            child: Text(l10n.back),
          ),
        ],
      ),
    );
  }

  Widget _buildPinStep(AppLocalizations l10n) {
    return Form(
      key: _pinFormKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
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
        ],
      ),
    );
  }
}