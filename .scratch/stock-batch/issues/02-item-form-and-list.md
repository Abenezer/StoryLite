# 02 — Item form & list: hasExpiryDate toggle and batch expiry badge

**What to build:** The item form replaces the expiry-date field with a `hasExpiryDate`
toggle (settable anytime; only affects future receipts). The item list shows an expiry
badge for an item's soonest open-batch expiry, and no badge when it has no open
batches. Derived on-hand quantities are shown unchanged.

**Blocked by:** 01 — StockBatch data layer + service rewrite

**Status:** done

- [x] Item form: toggle in place of the expiry date field; create/update persist it
- [x] Item list badge reads the soonest open-batch expiry (none when no batches)
- [x] Item list quantities come from the derived on-hand total
