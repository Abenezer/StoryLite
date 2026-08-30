import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';

/// Normalizes an Ethiopian phone number to E.164 form (`251…`), the identity
/// the catch SMS adapter expects. Accepts local (`09…`), `+251…`, and `00251…`
/// prefixes. Returns null when the number is not a valid Ethiopian number.
///
/// The caller must send exactly this normalized string to both `sendOTP` and
/// `verifyOTP` — catch matches the identity case-sensitively.
String? normalizeEthiopianPhone(String raw) {
  final compact = raw.trim().replaceAll(RegExp(r'[\s\-()]'), '');
  if (compact.isEmpty) return null;

  var digits = compact;
  if (digits.startsWith('+')) {
    digits = digits.substring(1);
  }
  if (digits.startsWith('00')) {
    digits = digits.substring(2);
  }
  if (digits.startsWith('0')) {
    digits = '251${digits.substring(1)}';
  }

  if (!RegExp(r'^251\d{9}$').hasMatch(digits)) return null;
  return digits;
}

/// Formats a stored E.164 phone (`251911222333`) for display as
/// `+251 91 122 2333`. Falls back to the raw value when not a 12-digit
/// Ethiopian number.
String formatEthiopianPhone(String e164) {
  if (RegExp(r'^251\d{9}$').hasMatch(e164)) {
    return '+${e164.substring(0, 3)} ${e164.substring(3, 5)} '
        '${e164.substring(5, 8)} ${e164.substring(8)}';
  }
  return e164;
}

/// Account info attached to an OTP verification (catch `verifyOTP` body).
/// When present and verification succeeds, catch creates an address-book entry
/// (PERSON, catchId = the phone number) and upserts an account keyed by
/// `(catchId + app)`.
class CatchAccount {
  const CatchAccount({
    required this.app,
    this.name,
    this.metaData,
  });

  final String app;
  final String? name;
  final Map<String, Object?>? metaData;

  Map<String, Object?> toJson() => {
        'app': app,
        if (name != null) 'name': name,
        if (metaData != null) 'metaData': metaData,
      };
}

/// Result of a `sendOTP` call.
sealed class OtpSendResult {
  const OtpSendResult();
}

class OtpSendSuccess extends OtpSendResult {
  const OtpSendSuccess();
}

/// The 60s per-identity cooldown is still active.
class OtpCooldownActive extends OtpSendResult {
  const OtpCooldownActive(this.waitSeconds);

  final int waitSeconds;
}

class OtpSendFailure extends OtpSendResult {
  const OtpSendFailure(this.message);

  final String message;
}

/// Result of a `verifyOTP` call.
sealed class OtpVerifyResult {
  const OtpVerifyResult();
}

class OtpVerifySuccess extends OtpVerifyResult {
  const OtpVerifySuccess();
}

/// Wrong code, attempts remaining as reported by catch (1 or 2).
class OtpInvalidCode extends OtpVerifyResult {
  const OtpInvalidCode(this.attemptsRemaining);

  final int attemptsRemaining;
}

/// Third failed attempt — the OTP was invalidated; a new one must be sent.
class OtpTooManyAttempts extends OtpVerifyResult {
  const OtpTooManyAttempts();
}

/// No active OTP for this identity — never sent, or expired after 5 minutes.
class OtpExpired extends OtpVerifyResult {
  const OtpExpired();
}

class OtpVerifyFailure extends OtpVerifyResult {
  const OtpVerifyFailure(this.message);

  final String message;
}

/// The catch OTP gateway. Onboarding depends on this interface so the wizard
/// is testable with a fake — no real network in tests.
abstract interface class CatchOtpClient {
  Future<OtpSendResult> sendOtp({required String identity});

  Future<OtpVerifyResult> verifyOtp({
    required String identity,
    required String otp,
    CatchAccount? account,
  });
}

/// HTTP implementation against the catch REST API (`/otp/sendOTP`,
/// `/otp/verifyOTP`). Authenticates with `X-API-KEY`; sends over SMS.
class CatchOtpHttpClient implements CatchOtpClient {
  CatchOtpHttpClient({
    String? baseUrl,
    String? apiKey,
    String? serviceName,
    http.Client? client,
  })  : _baseUrl = baseUrl ?? AppConfig.catchBaseUrl,
        _apiKey = apiKey ?? AppConfig.catchApiKey,
        _serviceName = serviceName ?? AppConfig.catchServiceName,
        _client = client ?? http.Client();

  final String _baseUrl;
  final String _apiKey;
  final String _serviceName;
  final http.Client _client;

  static final _cooldownRegExp = RegExp(r'wait (\d+)s? before');
  static final _attemptsRegExp = RegExp(r'(\d) attempt');

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'X-API-KEY': _apiKey,
      };

  @override
  Future<OtpSendResult> sendOtp({required String identity}) async {
    final response = await _client.post(
      Uri.parse('$_baseUrl/otp/sendOTP'),
      headers: _headers,
      body: jsonEncode({
        'identity': identity,
        'channel': 'SMS',
        'serviceName': _serviceName,
      }),
    );

    if (response.statusCode == 200) return const OtpSendSuccess();

    final message = _errorMessage(response.body, response.statusCode);
    final cooldown = _cooldownRegExp.firstMatch(message);
    if (cooldown != null) {
      return OtpCooldownActive(int.tryParse(cooldown.group(1)!) ?? 0);
    }
    return OtpSendFailure(message);
  }

  @override
  Future<OtpVerifyResult> verifyOtp({
    required String identity,
    required String otp,
    CatchAccount? account,
  }) async {
    final response = await _client.post(
      Uri.parse('$_baseUrl/otp/verifyOTP'),
      headers: _headers,
      body: jsonEncode({
        'identity': identity,
        'otp': otp,
        if (account != null) 'account': account.toJson(),
      }),
    );

    if (response.statusCode == 200) return const OtpVerifySuccess();

    final message = _errorMessage(response.body, response.statusCode);
    if (message.contains('Too many failed attempts')) {
      return const OtpTooManyAttempts();
    }
    if (message.contains('OTP not found or already expired')) {
      return const OtpExpired();
    }
    final attempts = _attemptsRegExp.firstMatch(message);
    if (message.contains('Invalid OTP') && attempts != null) {
      return OtpInvalidCode(int.tryParse(attempts.group(1)!) ?? 0);
    }
    return OtpVerifyFailure(message);
  }

  static String _errorMessage(String body, int statusCode) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map && decoded['message'] is String) {
        return decoded['message'] as String;
      }
    } catch (_) {}
    return 'HTTP $statusCode';
  }
}