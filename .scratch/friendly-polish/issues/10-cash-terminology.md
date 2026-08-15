# 10 — Cash terminology: Drawer → Cash

**What to build:** Users may run their cash through bank or wallet transfers, so "drawer" wording is misleading. Replace user-facing "drawer" terms with plain "Cash": the cash-ledger header "Drawer balance" becomes "Cash balance", the reconcile screen's input label "Cash physically counted" becomes "Cash Available", and any other user-visible "drawer" strings are cleaned up. Internal doc comments may stay.

**Blocked by:** None — can start immediately

**Status:** ready-for-agent

- [ ] No user-facing "Drawer" strings remain in the cash screens (ledger, reconcile, book-transaction helper text)
- [ ] The reconcile input label reads "Cash Available"
- [ ] Behavior is unchanged — labels only
