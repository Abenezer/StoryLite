# 11 — Reference numbers become links

**What to build:** Every visible reference like `SALE-…` or `CASH-…` should be a link to the record it names. On the customer statement and cash ledger, make refNos tappable: sale refNos navigate to the sale-detail page; cash-transaction refNos navigate to a new cash-transaction detail view showing type, direction, amount, note, customer, date, and refNo. Apply the same linking anywhere else customer-facing records show their refNo (e.g. customer balances). The new cash-transaction detail view may be a page or a bottom sheet, whichever fits the app's navigation pattern.

**Blocked by:** None — can start immediately

**Status:** ready-for-agent

- [ ] Sale refNos on the statement/ledger navigate to the corresponding sale detail
- [ ] Cash-transaction refNos navigate to a new detail view showing the transaction's fields
- [ ] RefNos are visually tappable (styled as links) but the rest of the row keeps its behavior
- [ ] No dangling links — every rendered refNo resolves to an existing record
