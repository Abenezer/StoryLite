import 'dart:ui';
import 'package:flutter/foundation.dart';
import '../database/database.dart';

class LocaleProvider extends ChangeNotifier {
  final AppDatabase _db;
  Locale _locale = const Locale('en');

  LocaleProvider(this._db);

  Locale get locale => _locale;

  Future<void> loadSavedLocale() async {
    final rows = await (_db.select(_db.settings)
      ..where((t) => t.key.equals('locale')))
        .get();
    if (rows.isNotEmpty && rows.first.value == 'am') {
      _locale = const Locale('am');
    } else {
      _locale = const Locale('en');
    }
    notifyListeners();
  }

  Future<void> setLocale(Locale locale) async {
    _locale = locale;
    notifyListeners();

    await (_db.delete(_db.settings)
      ..where((t) => t.key.equals('locale')))
        .go();
    await _db.into(_db.settings).insert(
          SettingsCompanion.insert(
            key: 'locale',
            value: locale.languageCode,
          ),
        );
  }
}
