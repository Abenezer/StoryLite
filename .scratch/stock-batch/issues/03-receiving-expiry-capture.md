# 03 — Receiving: per-batch expiry capture

**What to build:** When a received product has `hasExpiryDate`, the receiving quantity
sheet asks for an expiry date per line (default today+30, past dates allowed); one expiry
per product per receipt. The batch is written with the captured expiry and its receiving
item reference, and receipt detail lines show the expiry that was entered.

**Blocked by:** 01 — StockBatch data layer + service rewrite

**Status:** done

- [x] Quantity sheet gains an expiry field when the product `hasExpiryDate` (default today+30, past allowed)
- [x] One expiry per product per receipt; the receipt posts a batch with `expiryDate` and `receivingItemId`
- [x] Receipt detail shows the captured expiry per line
- [x] Widget test covers the expiry capture flow
