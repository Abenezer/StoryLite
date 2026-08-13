# 05 — Activity read + owner screen

**What to build:** The owner's window onto the audit trail. A read service queries the outbox and returns chronological activity items — actor name (from the payload snapshot, so deleted users still resolve), event type label, device, and document refNo — with the ability to filter by event type. A new owner-only screen (reachable from Settings) renders the list newest-first with localized labels, showing all events regardless of status. The existing dashboard activity summary is untouched and keeps reading persisted documents.

**Blocked by:** 03 — Enriched document events + uniform actor, 04 — New audit events + entity creator capture

**Status:** done

- [x] Read service returns chronological, filterable activity items with names resolved from the payload snapshot
- [x] Owner-only screen under Settings shows the list newest-first with localized event-type labels; all statuses shown
- [x] Widget tests: owner sees events, operator does not see the screen; read-service tests cover ordering and filtering
- [x] Dashboard activity summary unchanged
