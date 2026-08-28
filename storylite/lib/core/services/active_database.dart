import 'package:flutter/foundation.dart';

import '../database/database.dart';

/// Holds the database this app instance currently runs on. The Data Vault's
/// restore swaps it for a fresh database bound to the restored file
/// (ADR-0014); widgets re-read it through the provider tree when the swap
/// notifies.
class ActiveDatabase extends ChangeNotifier {
  AppDatabase _db;

  ActiveDatabase(this._db);

  AppDatabase get db => _db;

  /// Swaps in [next]. The previous database must already be closed by the
  /// caller — a restore closes it before replacing its file.
  void replace(AppDatabase next) {
    _db = next;
    notifyListeners();
  }
}
