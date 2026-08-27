import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';

/// IO/desktop implementation of [setWindowTitle].
///
/// On Windows this locates the Flutter runner window by its well-known window
/// class (`FLUTTER_RUNNER_WIN32_WINDOW`, see `windows/runner/win32_window.cpp`)
/// and calls `SetWindowTextW` — which updates the title bar and the taskbar
/// entry. Every other desktop platform is a no-op. All FFI lookups are lazy
/// and only touched inside the `Platform.isWindows` guard, so importing this
/// library on other platforms is safe.
typedef _SetWindowTextWNative = Int32 Function(IntPtr hWnd, Pointer<Utf16>);
typedef _FindWindowWNative = IntPtr Function(
    Pointer<Utf16> lpClassName, Pointer<Utf16> lpWindowName);

final DynamicLibrary _user32 = DynamicLibrary.open('user32.dll');

final int Function(int, Pointer<Utf16>) _setWindowText = _user32
    .lookup<NativeFunction<_SetWindowTextWNative>>('SetWindowTextW')
    .asFunction();

final int Function(Pointer<Utf16>, Pointer<Utf16>) _findWindow = _user32
    .lookup<NativeFunction<_FindWindowWNative>>('FindWindowW')
    .asFunction();

const String _flutterWindowClass = 'FLUTTER_RUNNER_WIN32_WINDOW';

Future<void> setWindowTitle(String title) async {
  if (!Platform.isWindows) return;
  final classPtr = _flutterWindowClass.toNativeUtf16();
  final titlePtr = title.toNativeUtf16();
  try {
    final hWnd = _findWindow(classPtr, nullptr);
    if (hWnd != 0) _setWindowText(hWnd, titlePtr);
  } catch (_) {
    // Never let a cosmetic title update crash the app.
  } finally {
    calloc.free(classPtr);
    calloc.free(titlePtr);
  }
}
