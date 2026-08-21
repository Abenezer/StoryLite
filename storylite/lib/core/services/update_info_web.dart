import 'update_info.dart';

/// No-op [UpdateInfoSource] for web.
///
/// Web is excluded from Shorebird OTA (ADR-0012): it is already live and is
/// updated by redeploying `build/web` as static files. This stub also keeps
/// the web bundle free of the Shorebird FFI code, which does not support web.
class _NoopUpdateInfoSource implements UpdateInfoSource {
  @override
  Future<int?> currentPatchNumber() async => null;
}

UpdateInfoSource createUpdateInfoSource() => _NoopUpdateInfoSource();