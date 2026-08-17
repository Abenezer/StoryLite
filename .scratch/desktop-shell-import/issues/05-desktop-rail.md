# 05 — Desktop rail shell

**What to build:** Responsive app shell. Replace the unconditional `Drawer`
(app_scaffold.dart:32) with a `NavigationRail` at widths ≥1024px and keep the drawer below
that. On wide screens the hamburger disappears from the AppBar but the AppBar (title +
screen actions) stays.

Rail features:
- Default **expanded** (full-width tiles with labels); a toggle collapses to icon-only —
  never hidden on wide screens
- Collapsed state persisted in `Settings` under key `sidebar_collapsed` (per device; the
  table is already key-value, tables.dart:54-60)
- Compact rail header (store icon, app name, user role) replacing the tall `DrawerHeader`;
  logout icon pinned to the rail's bottom
- Same nav items as today, same selected-state logic, plus the shortcuts from ticket 06
  when landed

**Blocked by:** None — can start immediately

**Status:** ready-for-agent

- [ ] `NavigationRail` at ≥1024px; drawer below; no hamburger on wide screens
- [ ] Expanded/collapsed toggle; collapsed state is icon-only with tooltips
- [ ] `sidebar_collapsed` persisted in Settings and honored on restart
- [ ] Compact rail header + bottom-pinned logout icon
- [ ] Drawer content and rail content share one item source (no divergent nav lists)
- [ ] Existing navigation behavior unchanged (push semantics, selection highlighting)

**Blocking:** 06, 07