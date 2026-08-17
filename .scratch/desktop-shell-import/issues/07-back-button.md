# 07 — Top back button when not Home

**What to build:** A visible top back affordance on shell screens that aren't the
dashboard. Semantics (Q17 choice C): on pushed routes the AppBar back arrow pops one level
as it does today; on rail-reached top-level sections (which use `context.go`), show a
"Home" icon instead so the user always has a way back to the dashboard. Applies to
dashboard-and-below only — `/login` and `/onboarding` are excluded.

**Blocked by:** 05

**Status:** ready-for-agent

- [ ] Pushed screens keep the pop-one-level back arrow
- [ ] Rail-reached top-level sections show a Home affordance in the AppBar that goes to `/dashboard`
- [ ] No back affordance on `/login` or `/onboarding`
- [ ] No behavioral change on mobile (drawer navigation unchanged)

**Blocking:** None