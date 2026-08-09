import 'package:flutter/foundation.dart';

class SessionProvider extends ChangeNotifier {
  String? _userId;
  String? _userRole;
  String? _userName;

  String? get userId => _userId;
  String? get userRole => _userRole;
  String? get userName => _userName;
  bool get isLoggedIn => _userId != null;

  void login(String userId, String role, String name) {
    _userId = userId;
    _userRole = role;
    _userName = name;
    notifyListeners();
  }

  void logout() {
    _userId = null;
    _userRole = null;
    _userName = null;
    notifyListeners();
  }
}
