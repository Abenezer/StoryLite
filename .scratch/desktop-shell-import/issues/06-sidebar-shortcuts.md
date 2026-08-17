# 06 — Sidebar shortcuts: New Sale / New Receiving with today counts

**What to build:** Two shortcut cards at the top of the rail (above the nav items, directly
under the header): **New Sale** and **New Receiving**. Each navigates to `/sales/new` /
`/receiving/new` and shows today's count — sale count on New Sale, receiving count on New
Receiving — fetched via `ActivitySummaryService.getSummary` with the today range
(`DashboardPeriod.today`). Counts only, no money figures. Refresh on route return so the
counts stay current (same reload-on-pop pattern the dashboard uses).

Collapsed rail: the cards become the two leading icon buttons (New Sale, New Receiving)
with tooltips; counts may be dropped in collapsed mode.

**Blocked by:** 05

**Status:** ready-for-agent

- [ ] New Sale / New Receiving cards above the rail nav items (both roles)
- [ ] Today's sale count on New Sale; today's receiving count on New Receiving
- [ ] Tapping navigates to `/sales/new` / `/receiving/new`
- [ ] Counts refresh when returning to the app shell
- [ ] Collapsed rail shows both as tooltipped icon buttons

**Blocking:** None