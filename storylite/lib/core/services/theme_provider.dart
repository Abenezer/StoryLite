import 'package:material_ui/material_ui.dart';
import '../database/database.dart';

class ThemeProvider extends ChangeNotifier {
  static const _key = 'theme_mode';

  final AppDatabase _db;
  ThemeMode _themeMode = ThemeMode.system;

  ThemeProvider(this._db);

  ThemeMode get themeMode => _themeMode;

  Future<void> loadSavedThemeMode() async {
    final rows = await (_db.select(_db.settings)
      ..where((t) => t.key.equals(_key)))
        .get();
    _themeMode = _parse(rows.firstOrNull?.value);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode themeMode) async {
    _themeMode = themeMode;
    notifyListeners();

    await (_db.delete(_db.settings)
      ..where((t) => t.key.equals(_key)))
        .go();
    await _db.into(_db.settings).insert(
          SettingsCompanion.insert(
            key: _key,
            value: _name(themeMode),
          ),
        );
  }

  static String _name(ThemeMode mode) => mode.name;

  static ThemeMode _parse(String? value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }
}
