/// Configuration for the catch message-center service (ADR-0017).
///
/// The OTP verification during onboarding is the app's only setup-time network
/// call. Both values are build-time configuration (`--dart-define`) and are
/// never committed: supply them from CI secrets (or a local, untracked
/// `--dart-define`).
abstract final class AppConfig {
  static const String catchBaseUrl = String.fromEnvironment(
    'CATCH_BASE_URL',
    defaultValue: 'https://apis4.truwrk.com/catch',
  );

  static const String catchApiKey = String.fromEnvironment('CATCH_API_KEY');

  /// Injected into the catch SMS template as `{{serviceName}}`.
  static const String catchServiceName = 'StoryLite';

  /// The account/app identifier registered with catch on OTP verification.
  static const String catchAppId = 'StoryLite';
}