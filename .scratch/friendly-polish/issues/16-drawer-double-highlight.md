# 16 — App shell: fix Stock / Count Stock double highlight

**What to build:** The drawer highlights the active item by path prefix, so being on the Count Stock screen highlights both "Stock" and "Count Stock" (the `/stock` prefix also matches `/stock/count`). Fix the matching so each menu item highlights only for its own routes: "Stock" only for the stock list/batches/adjust routes, "Count Stock" only for count routes.

**Blocked by:** None — can start immediately

**Status:** ready-for-agent

- [ ] On the count-stock screens only "Count Stock" is highlighted
- [ ] On the stock list/batch/adjustment screens only "Stock" is highlighted
- [ ] Other menu items keep their current correct highlighting
