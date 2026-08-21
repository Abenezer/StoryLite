import 'package:shorebird_code_push/shorebird_code_push.dart';

import 'update_info.dart';

/// Shorebird-backed [UpdateInfoSource] for installed platforms (Android, iOS,
/// macOS, Windows, Linux).
///
/// The Shorebird engine performs the patch check on launch in a background
/// thread; this implementation only reads back what is already installed, so
/// it makes no network call of its own and is safe on every screen it is used
/// on.
class ShorebirdUpdateInfoSource implements UpdateInfoSource {
  /// [updater] is injectable so tests can substitute a fake.
  ShorebirdUpdateInfoSource({ShorebirdUpdater? updater})
      : _updater = updater ?? ShorebirdUpdater();

  final ShorebirdUpdater _updater;

  @override
  Future<int?> currentPatchNumber() async {
    if (!_updater.isAvailable) return null;
    try {
      return (await _updater.readCurrentPatch())?.number;
    } on Exception {
      // Fail silently and keep the row read-only: a patch-read problem must
      // never surface in Settings or block app startup (ADR-0012).
      return null;
    }
  }
}

UpdateInfoSource createUpdateInfoSource() => ShorebirdUpdateInfoSource();