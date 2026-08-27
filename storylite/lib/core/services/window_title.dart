import 'window_title_io.dart'
    if (dart.library.js_interop) 'window_title_web.dart' as impl;

/// Sets the OS-level window title (title bar + taskbar entry on Windows) or
/// the browser tab title on web.
///
/// Safe to call on any platform: unsupported platforms (and failures) are
/// silent no-ops. Pure Dart/FFI against system DLLs — no plugin/native code
/// involved, so changes here can ship as Shorebird patches (ADR-0012).
Future<void> setWindowTitle(String title) => impl.setWindowTitle(title);
