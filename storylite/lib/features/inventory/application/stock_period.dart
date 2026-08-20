import 'package:drift/drift.dart';
import '../../../core/database/database.dart';

/// The time ranges a stock card's movement figures can cover.
enum StockPeriodOption { sinceLastCount, today, thisWeek, thisMonth, custom }

/// A resolved stock period: an inclusive `from`/`to` window over the movement
/// ledger (null = open bound). `noCountYet` marks a "since last count" period
/// that fell back to all-time because no count has been applied.
class StockPeriod {
  final StockPeriodOption option;
  final DateTime? from;
  final DateTime? to;
  final bool noCountYet;

  const StockPeriod({
    required this.option,
    required this.from,
    required this.to,
    this.noCountYet = false,
  });
}

/// Turns a [StockPeriodOption] into concrete dates. Presets end "now". The
/// since-last-count anchor is the last *applied* count's `appliedAt` — drafts
/// never anchor — and falls back to all-time when none exists.
class StockPeriodResolver {
  final AppDatabase _db;

  StockPeriodResolver(this._db);

  Future<StockPeriod> resolve(
    StockPeriodOption option, {
    DateTime? customFrom,
    DateTime? customTo,
  }) async {
    switch (option) {
      case StockPeriodOption.sinceLastCount:
        final last = await (_db.select(_db.stockCount)
              ..where((c) => c.appliedAt.isNotNull())
              ..orderBy([
                (c) => OrderingTerm(
                      expression: c.appliedAt,
                      mode: OrderingMode.desc,
                    ),
              ])
              ..limit(1))
            .getSingleOrNull();
        if (last == null) {
          return const StockPeriod(
            option: StockPeriodOption.sinceLastCount,
            from: null,
            to: null,
            noCountYet: true,
          );
        }
        return StockPeriod(
          option: option,
          from: last.appliedAt,
          to: null,
        );
      case StockPeriodOption.today:
        final now = DateTime.now();
        return StockPeriod(
          option: option,
          from: DateTime(now.year, now.month, now.day),
          to: null,
        );
      case StockPeriodOption.thisWeek:
        final now = DateTime.now();
        final startOfWeek = DateTime(now.year, now.month, now.day)
            .subtract(Duration(days: now.weekday - DateTime.monday));
        return StockPeriod(
          option: option,
          from: startOfWeek,
          to: null,
        );
      case StockPeriodOption.thisMonth:
        final now = DateTime.now();
        return StockPeriod(
          option: option,
          from: DateTime(now.year, now.month, 1),
          to: null,
        );
      case StockPeriodOption.custom:
        final from =
            DateTime(customFrom!.year, customFrom.month, customFrom.day);
        final to = DateTime(customTo!.year, customTo.month, customTo.day)
            .add(const Duration(days: 1))
            .subtract(const Duration(milliseconds: 1));
        return StockPeriod(option: option, from: from, to: to);
    }
  }
}
