# 13 — Products list polish: FAB, title filter, empty-search add

**What to build:** Three small improvements to the products list:

1. **FAB.** Add a floating "+" button in addition to the existing AppBar add action, so creating a product is obvious.
2. **Title dropdown filter.** The AppBar "Products" title becomes a dropdown menu with All / Active / Inactive, replacing the "Inactive" filter chip in the search row.
3. **Empty-search add.** When a search returns no products, show an "Add product" button that opens the new-product form with the searched text pre-filled as the product name, with proper casing.

**Blocked by:** None — can start immediately

**Status:** ready-for-agent

- [ ] A FAB opens the new-product form alongside the existing AppBar action
- [ ] The title dropdown filters by status (All / Active / Inactive) and the old chip is gone
- [ ] Searching with no results shows an "Add product" action that pre-fills the name (title-cased)
- [ ] Existing list behavior (tiles, expiry/low-stock badges, navigation) is unchanged
