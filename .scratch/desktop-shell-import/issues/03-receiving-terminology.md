# 03 — receiving/receipt terminology sweep

**What to build:** Replace user-facing "receipt(s)" with "receiving" across the app — the
domain term already canonized in CONTEXT.md. This is a rename only; no behavior change.

Sites (from the Round-3 audit):
- Drawer label "Receipts" → "Receiving" (app_scaffold.dart:69) and its route
- Routes `/receipts` + `/receipts/:id` merged into `/receiving`; the stub `/receiving`
  (router.dart:206-217) is deleted and the real list + detail move there
- Filenames `receipt_list.dart`/`receipt_detail.dart` → `receiving_list.dart`/`receiving_detail.dart`
- l10n keys `receipts`, `receiptDetails`, `newReceipt`, `postReceipt`, `receiptDate`,
  `noReceiptsYet`, `receiptsCount` → receiving equivalents, in both `app_en.arb` and `app_am.arb`
- Hardcoded strings: "Post Receipt" (receive_items.dart:812, 920), "Receipt Date"
  (receive_items.dart:1001), "Receipt not found" (receipt_detail.dart:74)
- Dashboard hardcode `'${summary.receivingCount} receipts'` → "receivings"
  (dashboard_activity_sheet.dart:124)

**Not** renamed: "cash receipt" (the drawer side of a cash sale, CONTEXT.md Payment
method) and the sale **invoice** PDF — neither is the receiving document.

**Blocked by:** 01

**Status:** ready-for-agent

- [ ] No user-facing "Receipt(s)" referring to the receiving document remains in l10n, routes, drawer, or hardcoded strings
- [ ] `/receiving` serves the real history list; `/receipts` routes removed
- [ ] Files renamed to `receiving_list.dart` / `receiving_detail.dart`
- [ ] Dashboard activity tiles and detail navigation use `/receiving`
- [ ] `dart analyze lib/` clean; `flutter test` passes