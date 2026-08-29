import '../../../../l10n/app_localizations.dart';

/// Selectable reporting period for the dashboard.
///
/// Strictly resolves into an inclusive [startDate]/[endDate] range. The
/// activity summary service is date-range based and does not assume "today".
enum DashboardPeriod {
  today,
  yesterday,
  thisWeek,
  thisMonth,
  custom;
}

/// Localized label for a dashboard period selector.
String dashboardPeriodLabel(AppLocalizations l10n, DashboardPeriod period) {
  switch (period) {
    case DashboardPeriod.today:
      return l10n.today;
    case DashboardPeriod.yesterday:
      return l10n.yesterday;
    case DashboardPeriod.thisWeek:
      return l10n.thisWeek;
    case DashboardPeriod.thisMonth:
      return l10n.thisMonth;
    case DashboardPeriod.custom:
      return l10n.custom;
  }
}

class DateRange {
  final DateTime startDate;
  final DateTime endDate;

  const DateRange({required this.startDate, required this.endDate});

  bool get isValid => !startDate.isAfter(endDate);
}

/// Resolves a [period] into an inclusive [DateRange], anchored on [anchor]
/// (defaults to the current date/time).
///
/// Boundary handling:
/// - startDate is at 00:00:00.000 of its day.
/// - endDate is at the END of its day (23:59:59.999) so that any transaction
///   recorded within the selected day(s) is included.
DateRange resolveDateRange(DashboardPeriod period, {DateTime? anchor, DateRange? custom}) {
  final now = anchor ?? DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  switch (period) {
    case DashboardPeriod.today:
      return DateRange(startDate: today, endDate: _endOfDay(today));

    case DashboardPeriod.yesterday:
      final yesterday = today.subtract(const Duration(days: 1));
      return DateRange(startDate: yesterday, endDate: _endOfDay(yesterday));

    case DashboardPeriod.thisWeek:
      final startOfWeek = today.subtract(Duration(days: today.weekday - DateTime.monday));
      return DateRange(startDate: startOfWeek, endDate: _endOfDay(today));

    case DashboardPeriod.thisMonth:
      final startOfMonth = DateTime(today.year, today.month, 1);
      return DateRange(startDate: startOfMonth, endDate: _endOfDay(today));

    case DashboardPeriod.custom:
      if (custom == null || !custom.isValid) {
        return DateRange(startDate: today, endDate: _endOfDay(today));
      }
      final start = _startOfDay(custom.startDate);
      final end = _endOfDay(custom.endDate);
      return DateRange(startDate: start, endDate: end);
  }
}

DateTime _startOfDay(DateTime d) => DateTime(d.year, d.month, d.day);

DateTime _endOfDay(DateTime d) => DateTime(d.year, d.month, d.day, 23, 59, 59, 999);
