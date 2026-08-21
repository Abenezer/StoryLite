# 01 — Sales screen recap: Items/Sales toggle, per-day aggregates, expandables

**What to build:** Rework `SaleListScreen` (`storylite/lib/features/sales/presentation/sale_list.dart`)
into two segmented views over a shared rolling 7-day window.

- **Items view (default on open):** group by calendar day newest-first for the rolling
  7-day window; show all 7 day headers even if a day had zero sales; each day is an
  expandable, expanded by default; expanding shows aggregated items — `itemName ·
  quantity · revenue` — merged by item across the day's active sales, sorted by
  revenue descending. Voided sales excluded from totals. Day header shows item count +
  revenue.
- **Sales view:** the existing per-sale document list grouped by day (voided sales
  still struck through), now with each sale row expandable to reveal its line items.
- **Show older days:** a trailing control that reveals the next 7-day window,
  collapsed, repeatable until history is exhausted.
- **Shared day grouping** across both views; day headers read *Today / Yesterday /
  weekday* for the window (reuse `formatDayHeader`).

**Blocked by:** None — can start immediately

**Status:** done

- [x] Items view: 7 day headers, expanded by default, aggregated item rows (name/qty/revenue, merged by item, revenue desc, voided excluded)
- [x] Sales view preserved, each sale expandable to line items
- [x] Items/Sales segmented toggle, Items default
- [x] "Show older days" reveals next 7-day window collapsed
- [x] Zero-sale days still show a header
- [x] `dart analyze lib/` clean (zero errors); new tests in `test/sale_daily_item_totals_test.dart`; web build passes

## Notes

- `SaleService.getDailyItemTotals({start, endExclusive})` added — single window query returning
  `Map<dayKey, List<DayItemRow>>` (day → merged item totals), excluding voided sales.
- `SaleListScreen` rebuilt with an Items/Sales segmented toggle; day groups are custom
  expandables so the initial rolling 7-day window is expanded by default while older
  revealed days land collapsed.
- No schema change: aggregation reads existing `Sale`/`SaleItem` columns.
