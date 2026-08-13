import 'package:flutter/widgets.dart';
import 'package:storylite/l10n/app_localizations.dart';

String formatDayHeader(BuildContext context, DateTime dt) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final target = DateTime(dt.year, dt.month, dt.day);
  final diffDays = today.difference(target).inDays;

  if (diffDays == 0) return AppLocalizations.of(context).today;
  if (diffDays == 1) return AppLocalizations.of(context).yesterday;
  if (diffDays >= 2 && diffDays <= 6) {
    final weekday = dt.weekday;
    final l10n = AppLocalizations.of(context);
    String weekdayStr;
    switch (weekday) {
      case DateTime.monday:    weekdayStr = l10n.mon; break;
      case DateTime.tuesday:   weekdayStr = l10n.tue; break;
      case DateTime.wednesday: weekdayStr = l10n.wed; break;
      case DateTime.thursday:  weekdayStr = l10n.thu; break;
      case DateTime.friday:    weekdayStr = l10n.fri; break;
      case DateTime.saturday:  weekdayStr = l10n.sat; break;
      case DateTime.sunday:    weekdayStr = l10n.sun; break;
      default:                 weekdayStr = '';
    }
    return '$weekdayStr (${l10n.daysAgo(diffDays)})';
  }
  return formatDate(dt);
}

String formatDateTime(DateTime dt) {
  final hour = dt.hour;
  final minute = dt.minute.toString().padLeft(2, '0');
  final period = hour >= 12 ? 'PM' : 'AM';
  final hour12 = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
  final dateStr =
      '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
  return '$dateStr $hour12:$minute $period';
}

String formatTime(DateTime dt) {
  final hour = dt.hour;
  final minute = dt.minute.toString().padLeft(2, '0');
  final period = hour >= 12 ? 'PM' : 'AM';
  final hour12 = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
  return '$hour12:$minute $period';
}

String formatDate(DateTime dt) {
  return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
}
