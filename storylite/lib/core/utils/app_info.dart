/// Single source of truth for app metadata shown in the UI.
///
/// Keep `pubspec.yaml`'s `version:` field in sync with [version] so the
/// Android `versionName`, iOS `CFBundleShortVersionString`, and the value
/// displayed in Settings always agree.
class AppInfo {
  AppInfo._();

  /// Display version shown in the UI, e.g. `v0.0.1`.
  static const String versionLabel = 'v0.0.1';

  /// Semantic version without the `v` prefix.
  static const String version = '0.0.1';

  /// Build number, matches the `+N` suffix in pubspec.yaml.
  static const int buildNumber = 1;
}
