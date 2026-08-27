import 'package:web/web.dart' as web;

/// Web implementation of [setWindowTitle] — updates the browser tab title.
Future<void> setWindowTitle(String title) async {
  web.document.title = title;
}
