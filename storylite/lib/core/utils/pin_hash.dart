import 'dart:convert';

import 'package:crypto/crypto.dart';

/// The user PIN hash scheme: `sha256(pin + salt)`. Single definition so the
/// login path and the import PIN challenge can never drift.
String hashPin(String pin, String salt) =>
    sha256.convert(utf8.encode('$pin$salt')).toString();