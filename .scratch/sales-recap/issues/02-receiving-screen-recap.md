# 02 — Receiving screen recap: mirror the sales screen

**What to build:** Rework `ReceivingListScreen`
(`storylite/lib/features/receiving/presentation/receiving_list.dart`) to mirror the
sales screen recap.

- **Items view (default):** rolling 7-day window, day expandables expanded by default;
  expanding shows aggregated received items — `itemName · quantity · cost value`
  (sum of `costPrice × quantity`) — merged by item across the day's receivings, sorted
  by cost value descending. Day header shows item count + cost value.
- **Receivings view:** the per-document list (cost value as leading title, refNo/time/
  notes as subtitle), each row expandable to reveal its line items.
- **Items/Receivings segmented toggle**, Items default.
- **"Show zero-receiving days"** toggle (default on).
- **Day attribution** uses `receivingDate ?? createdAt` (the editable receiving date),
  matching the previous grouping.
- **No voided concept** for receiving — all receivings count.

**Blocked by:** None

**Status:** done

- [x] Service: `ReceivingService.getDailyReceivingItemTotals` + `getReceivingItemsForIds` bulk loader + `ReceivingDayItem`
- [x] Items view: 7 day headers, expanded by default, aggregated rows (name/qty/cost, merged by item, cost desc)
- [x] Receivings view preserved, each row expandable to line items
- [x] Items/Receivings segmented toggle, Items default
- [x] "Show zero-receiving days" toggle
- [x] "Show older days" reveals next 7-day window collapsed
- [x] Zero-receiving days still show a header (when toggle on)
- [x] `dart analyze lib/` clean (zero errors); new tests in `test/receiving_daily_item_totals_test.dart`; web build passes

## Notes

- `ReceivingItem` has no per-line subtotal; cost value is `costPrice × quantity`, computed
  in the aggregate (minor units).
- No schema change — reads existing `Receiving`/`ReceivingItem` columns.
