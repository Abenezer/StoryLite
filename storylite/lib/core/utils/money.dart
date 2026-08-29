import 'package:intl/intl.dart';

int toMinorUnits(double amount) => (amount * 100).round();

double fromMinorUnits(int amount) => amount / 100.0;

final NumberFormat _etbNumberFormat = NumberFormat('#,##0.00', 'en_US');

String formatEtb(int amount) => 'ETB ${_etbNumberFormat.format(fromMinorUnits(amount))}';
