# 12 — Sale detail: Share Receipt

**What to build:** Add a **Share Receipt** action on the sale-detail page. It renders the receipt (refNo, date, customer, creator, line items with quantity/unit/price/subtotal/cost, totals, and a voided marker when applicable) as a PDF using the foundation ticket, then shares on mobile and opens the save dialog on desktop/web — matching the customer-statement button.

**Blocked by:** 01 — PDF foundation

**Status:** ready-for-agent

- [ ] A "Share Receipt" action appears on the sale-detail page
- [ ] The PDF shows the sale's header info, all line items, and totals
- [ ] Shares on mobile and opens save dialog on desktop/web
- [ ] Voided sales render appropriately (e.g. marked VOIDED) without erroring
