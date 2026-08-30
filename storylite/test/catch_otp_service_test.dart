import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:storylite/core/services/catch_otp_service.dart';

void main() {
  group('normalizeEthiopianPhone', () {
    test('normalizes common Ethiopian formats to E.164', () {
      expect(normalizeEthiopianPhone('0911222333'), '251911222333');
      expect(normalizeEthiopianPhone('+251911222333'), '251911222333');
      expect(normalizeEthiopianPhone('00251911222333'), '251911222333');
      expect(normalizeEthiopianPhone(' 251911222333 '), '251911222333');
    });

    test('rejects non-Ethiopian and malformed numbers', () {
      expect(normalizeEthiopianPhone('+254911222333'), isNull);
      expect(normalizeEthiopianPhone('12345'), isNull);
      expect(normalizeEthiopianPhone(''), isNull);
      expect(normalizeEthiopianPhone('   '), isNull);
      expect(normalizeEthiopianPhone('abc'), isNull);
      expect(normalizeEthiopianPhone('091122233'), isNull);
    });
  });

  group('sendOtp', () {
    test('posts the identity over SMS with the API key and service name',
        () async {
      late http.Request captured;
      final client = CatchOtpHttpClient(
        baseUrl: 'https://catch.example',
        apiKey: 'secret-key',
        serviceName: 'StoryLite',
        client: MockClient((request) async {
          captured = request;
          return http.Response(
            jsonEncode({'success': true, 'identity': '251911222333'}),
            200,
          );
        }),
      );

      final result = await client.sendOtp(identity: '251911222333');

      expect(result, isA<OtpSendSuccess>());
      expect(captured.url.path, '/otp/sendOTP');
      expect(captured.headers['X-API-KEY'], 'secret-key');
      final body = jsonDecode(captured.body) as Map<String, dynamic>;
      expect(body['identity'], '251911222333');
      expect(body['channel'], 'SMS');
      expect(body['serviceName'], 'StoryLite');
    });

    test('maps the cooldown message to a typed result with the wait time',
        () async {
      final client = CatchOtpHttpClient(
        baseUrl: 'https://catch.example',
        apiKey: 'k',
        client: MockClient((_) async => http.Response(
              jsonEncode({
                'success': false,
                'message': 'Please wait 45s before requesting another OTP'
              }),
              400,
            )),
      );

      final result = await client.sendOtp(identity: '251911222333');

      expect(result, isA<OtpCooldownActive>());
      expect((result as OtpCooldownActive).waitSeconds, 45);
    });

    test('an auth failure surfaces as a send failure', () async {
      final client = CatchOtpHttpClient(
        baseUrl: 'https://catch.example',
        apiKey: 'bad',
        client: MockClient((_) async =>
            http.Response('Unauthorized: Invalid API Key', 401)),
      );

      final result = await client.sendOtp(identity: '251911222333');

      expect(result, isA<OtpSendFailure>());
    });
  });

  group('verifyOtp', () {
    test('success includes the account object when provided', () async {
      late http.Request captured;
      final client = CatchOtpHttpClient(
        baseUrl: 'https://catch.example',
        apiKey: 'k',
        client: MockClient((request) async {
          captured = request;
          return http.Response(
            jsonEncode({'success': true, 'identity': '251911222333'}),
            200,
          );
        }),
      );

      final result = await client.verifyOtp(
        identity: '251911222333',
        otp: '123456',
        account: const CatchAccount(
          app: 'StoryLite',
          name: 'Alem Teshale',
          metaData: {'storeName': 'Abebe Shop', 'storeType': 'hardware_store'},
        ),
      );

      expect(result, isA<OtpVerifySuccess>());
      expect(captured.url.path, '/otp/verifyOTP');
      final body = jsonDecode(captured.body) as Map<String, dynamic>;
      expect(body['identity'], '251911222333');
      expect(body['otp'], '123456');
      final account = body['account'] as Map<String, dynamic>;
      expect(account['app'], 'StoryLite');
      expect(account['name'], 'Alem Teshale');
      expect(account['metaData'],
          {'storeName': 'Abebe Shop', 'storeType': 'hardware_store'});
    });

    test('omits the account key when none is provided', () async {
      late http.Request captured;
      final client = CatchOtpHttpClient(
        baseUrl: 'https://catch.example',
        apiKey: 'k',
        client: MockClient((request) async {
          captured = request;
          return http.Response(
            jsonEncode({'success': true, 'identity': '251911222333'}),
            200,
          );
        }),
      );

      await client.verifyOtp(identity: '251911222333', otp: '123456');

      final body = jsonDecode(captured.body) as Map<String, dynamic>;
      expect(body.containsKey('account'), isFalse);
    });

    test('wrong code maps to the reported attempts remaining', () async {
      final client = CatchOtpHttpClient(
        baseUrl: 'https://catch.example',
        apiKey: 'k',
        client: MockClient((_) async => http.Response(
              jsonEncode({
                'success': false,
                'message': 'Invalid OTP. 2 attempt(s) remaining.'
              }),
              400,
            )),
      );

      final result =
          await client.verifyOtp(identity: '251911222333', otp: '000000');

      expect(result, isA<OtpInvalidCode>());
      expect((result as OtpInvalidCode).attemptsRemaining, 2);
    });

    test('the third wrong attempt invalidates the OTP', () async {
      final client = CatchOtpHttpClient(
        baseUrl: 'https://catch.example',
        apiKey: 'k',
        client: MockClient((_) async => http.Response(
              jsonEncode({
                'success': false,
                'message': 'Too many failed attempts. Please request a new OTP.'
              }),
              400,
            )),
      );

      final result =
          await client.verifyOtp(identity: '251911222333', otp: '000000');

      expect(result, isA<OtpTooManyAttempts>());
    });

    test('an expired or unsent code maps to expired', () async {
      final client = CatchOtpHttpClient(
        baseUrl: 'https://catch.example',
        apiKey: 'k',
        client: MockClient((_) async => http.Response(
              jsonEncode({
                'success': false,
                'message': 'OTP not found or already expired'
              }),
              400,
            )),
      );

      final result =
          await client.verifyOtp(identity: '251911222333', otp: '123456');

      expect(result, isA<OtpExpired>());
    });

    test('an auth failure surfaces as a verify failure', () async {
      final client = CatchOtpHttpClient(
        baseUrl: 'https://catch.example',
        apiKey: 'bad',
        client: MockClient((_) async =>
            http.Response('Unauthorized: Invalid API Key', 401)),
      );

      final result =
          await client.verifyOtp(identity: '251911222333', otp: '123456');

      expect(result, isA<OtpVerifyFailure>());
    });
  });
}