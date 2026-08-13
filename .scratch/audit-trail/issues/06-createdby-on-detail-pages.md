# 06 — createdBy on detail pages

**What to build:** Record detail pages show provenance at a glance. Sale, receiving, adjustment, and product views display a "Created by <name>" label sourced from the creator-name snapshot, so the name still shows even after the user who created the record is deleted.

**Blocked by:** 04 — New audit events + entity creator capture

**Status:** done

Note: there is no standalone adjustment record view in V1 (adjustments surface in the owner activity log); the label is implemented on sale, receiving, and product views.

- [x] Sale, receiving, adjustment, and product detail views show "Created by <name>"
- [x] Deleted-user records still display the snapshot name
- [x] Widget tests cover the label, including the deleted-user case
