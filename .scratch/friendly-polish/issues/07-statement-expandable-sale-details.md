# 07 — Customer statement: expandable sale details

**What to build:** A credit-sale entry on the customer statement currently renders as one collapsed line ("Credit sale · SALE-…"). When a sale has more than one line item, make the entry expandable: tapping it reveals the individual items (name, quantity, unit, unit price, line total). Sales with a single item can stay collapsed and non-expandable; void, payment, and refund entries are unchanged.

**Blocked by:** None — can start immediately

**Status:** ready-for-agent

- [ ] Multi-item credit sales expand/collapse on tap and show their line items
- [ ] Single-item sales and non-sale entries (payment, refund, void) render as before
- [ ] The running-balance column and the rest of the row content stay intact when expanded
