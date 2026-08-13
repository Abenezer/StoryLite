# 04 — Dashboard: batch-level expiring alerts

**What to build:** The dashboard "Expiring" alert lists batches rather than whole
products — product name, remaining quantity, and expiry date — for open batches within
the 30-day window, flagging already-expired batches. Upward-adjustment batches with no
expiry are skipped. Inventory value and profit figures are unchanged.

**Blocked by:** 01 — StockBatch data layer + service rewrite

**Status:** done

- [x] `getExpiringProducts` returns products with an open batch expiring within the threshold, carrying batch quantity and date
- [x] Attention section lists batch-level rows (product, remaining qty, expiry) and flags expired ones
- [x] Null-expiry batches (upward adjustments) excluded from the alerts
