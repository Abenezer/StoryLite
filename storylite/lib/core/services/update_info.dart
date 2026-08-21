import 'update_info_io.dart'
    if (dart.library.js_interop) 'update_info_web.dart' as impl;

/// Read-only build/update info shown in Settings.
///
/// Implements the single network call ADR-0012 permits: the Shorebird updater's
/// patch check on launch (background thread, non-blocking, fails silently
/// offline). This service never initiates a check itself — it only reads the
/// patch the Shorebird engine already installed — so it is wired only for
/// display, conforming to the "no manual check button, no mandatory gate"
/// rules of the ADR.
///
/// Every platform is safe by construction:
/// * **Web** — replaced by a no-op stub via conditional import; the app never
///   touches the Shorebird engine on web (web is updated by redeploying static
///   files, ADR-0012).
/// * **Debug / non-Shorebird builds** — `isAvailable` is false, reads return
///   null without errors.
abstract interface class UpdateInfoSource {
  /// The Shorebird patch number the currently installed release is running.
  ///
  /// Returns `null` when there is no patch, when Shorebird is unavailable
  /// (web, debug, or a plain `flutter` build), or when the read fails — this
  /// service never throws and never blocks the UI.
  Future<int?> currentPatchNumber();
}

/// Creates the platform-appropriate [UpdateInfoSource].
UpdateInfoSource createUpdateInfoSource() => impl.createUpdateInfoSource();