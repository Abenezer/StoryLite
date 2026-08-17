# 13 — Items list polish: FAB, title filter, empty-search add

**What to build:** Three small improvements to the items list:

1. **FAB.** Add a floating "+" button in addition to the existing AppBar add action, so creating an item is obvious.
2. **Title dropdown filter.** The AppBar "Items" title becomes a dropdown menu with All / Active / Inactive, replacing the "Inactive" filter chip in the search row.
3. **Empty-search add.** When a search returns no items, show an "Add item" button that opens the new-item form with the searched text pre-filled as the item name, with proper casing.

**Blocked by:** None — can start immediately

**Status:** ready-for-agent

- [ ] A FAB opens the new-item form alongside the existing AppBar action
- [ ] The title dropdown filters by status (All / Active / Inactive) and the old chip is gone
- [ ] Searching with no results shows an "Add item" action that pre-fills the name (title-cased)
- [ ] Existing list behavior (tiles, expiry/low-stock badges, navigation) is unchanged
