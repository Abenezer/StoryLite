# 03 — Enriched document events + uniform actor

**What to build:** The four existing outbox events — `sale_created`, `sale_voided`, `receiving_created`, `stock_adjusted` — are enriched so they are a real audit record. Each payload carries `actorId` and a `actorName` snapshot (so the name survives user deletion), `deviceId`, and a structured `detail` with before/after values where meaningful (e.g. a stock adjustment's previous and new quantity). The actor is resolved uniformly from the active session — no more fallback to "first user" or "owner" when no session is set — which also resolves the known operator-fallback inconsistency. All events are written in the same transaction as the operation, and stay `pending`.

**Blocked by:** 02 — Schema v5 prefactor

**Status:** done

- [x] Each document event payload carries actor id, actor name snapshot, device id, and detail where meaningful
- [x] Actor resolution is uniform across sale, receiving, and adjustment writes (session user, no fallback)
- [x] Events remain written in-transaction and stay `pending`
- [x] Write-side service tests assert the enriched payload contract per event type
