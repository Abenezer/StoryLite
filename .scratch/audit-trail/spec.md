# Audit trail via the outbox

**Status:** ready-for-agent
**Type:** feature

## Problem Statement

The owner has no way to see who did what. Price edits, product changes, and user
management leave no trace at all; the money/stock documents carry an actor id, but
inconsistently (sale falls back to first user, receiving to owner, adjustment to first
user) and only at the document level. There is no durable event record that could survive
to a future sync backend — the outbox exists but its payloads hold only a refNo, with no
actor, device, or change detail, and ADR-0006 forbids reading it.

## Solution

Make the outbox the audit log. Every business operation writes an enriched event
in-transaction — actor, device, and before/after detail where meaningful — and events are
guarded by a `status` so that a future sync marks them processed without ever deleting
them. Add a uniform, nullable `createdBy` stamp to every top-level entity. The owner gets
an activity screen that reads the outbox directly; `createdBy` powers a lightweight
"Created by …" label on record detail pages. ADR-0006 is amended to permit the owner
activity read and to document the status lifecycle.

## User Stories

1. As an owner, I want a chronological list of everything that happens in the shop, so
   that I can oversee what operators do.
2. As an owner, I want each activity entry to name the person who did it, so that I can
   hold operators accountable.
3. As an owner, I want to know which device an action happened on, so that I can
   correlate events across devices.
4. As an owner, I want to see the detail of a change (e.g. a price going from 100 to
   120), so that I can audit exactly what changed.
5. As an owner, I want the activity view to include actions that leave no document
   (price edits, product/category/unit changes, user management), so that nothing is
   invisible.
6. As an owner, I want the activity record to survive a future sync, so that history is
   not lost when events are pushed to a backend.
7. As an owner, I want to see activity for events that have already been synced, so that
   the local log is a permanent record.
8. As an owner, I want the activity view to be available only to me, so that operators
   cannot tamper with the record.
9. As an owner, I want to filter the activity list by event type, so that I can find a
   specific kind of action quickly.
10. As an operator, I want my identity captured automatically when I do my work, so that
    the audit trail costs me nothing and can't be skipped.
11. As a user, I want to see who created a record on its detail page (sale, receiving,
    adjustment, product, …), so that provenance is visible at a glance.
12. As an owner, I want deleted users' actions to still show their name, so that history
    stays readable after staff leave.
13. As a user, I want the existing dashboard activity summary to keep working unchanged,
    so that nothing regresses when the audit log lands.

## Implementation Decisions

### Outbox becomes the audit log

- The outbox remains write-in-transaction (ADR-0006), but its role is now dual: the
  future sync's drain source **and** the local audit log. Events are **never deleted**.
- **ADR-0006 is amended** to read roughly: *V1 writes events in-transaction; the owner
  activity view may read them; a future sync marks events `processed` after dispatch;
  events are never deleted — the outbox doubles as the local audit log.*
- **New `status` column** on `OutboxEvent` (text, default `pending`, values
  `pending | processed`). Nothing in V1 ever sets `processed` — that transition belongs
  to the future sync. The owner activity view shows all events regardless of status.
- **Enriched payload contract** — every event payload carries, in addition to existing
  fields: `actorId`, `actorName` (snapshot, so deleted users still resolve),
  `deviceId`, and — where meaningful — a `detail` object with before/after values
  (price change, quantity change, PIN change, active/inactive toggle, etc.). `refNo`
  is retained where a document exists.
- **Event coverage** — existing events (`sale_created`, `sale_voided`,
  `receiving_created`, `stock_adjusted`) are enriched in place. New events:
  `product_created`, `product_updated` (includes price edits with before/after),
  `category_created`/`updated`, `unit_created`/`updated`, `user_created`,
  `user_deleted`, `pin_changed`. `AuthService` gains the in-transaction event write
  (a new write path — it has none today).

### Uniform actor attribution

- `createdBy` **replaces `operatorId`** on Sale, Receiving, StockAdjustment, and is
  **added, nullable** to Product, ProductCategory, Unit, Supplier, Customer.
- `createdBy` is **nullable**: null means seed/system rows (preset units, seeded
  categories). The bootstrap owner created during onboarding gets its own id.
- A nullable creator-name snapshot accompanies `createdBy` on each of these tables so
  detail pages keep displaying a name after the user is deleted.
- **Child rows do not carry `createdBy`** — SaleItem, ReceivingItem, StockMovement,
  Stock, InventoryCostLayer derive the actor from their parent document.
- **Actor resolution is now uniform**: always the id from the active session, no
  fallback (work requires login). This resolves the known operator-fallback
  inconsistency.

### UI

- **Owner activity screen** (owner-only, reachable from Settings): reads only the
  outbox; lists events newest-first with actor name, event type label (localized),
  device, and document refNo; supports filtering by event type.
- **`createdBy` inline display**: record detail pages (sale, receiving, adjustment,
  product) show "Created by <name>" from the stored snapshot. No change to the
  dashboard activity summary — it keeps reading persisted documents.

### Schema and migration

- **Schema v5**: add `OutboxEvent.status`; rename `operatorId` → `createdBy` on the
  three document tables; add nullable `createdBy` + creator-name columns to the five
  entity tables. **No data backfill** — the app is in development; existing rows keep
  nulls. Drift regeneration (`build_runner`) required, and this trips the repo's
  "ask first" gate for schema changes and a new migration.

## Testing Decisions

- **What makes a good test**: external behaviour only — that business operations
  produce an enriched, `pending` audit event inside the same transaction, and that the
  activity read returns correct chronological items with names resolved. Never assert
  on payload-internal layout beyond the agreed contract.
- **Service seam (primary)**: in-memory DB (`AppDatabase.forTesting`). Write-side
  tests assert each business service (sale, void, receiving, adjustment, product
  create/edit, category/unit change, user create/delete, PIN change) leaves a single
  event with the full payload contract and `status: pending`. Read-side tests assert
  the activity service orders, filters, and resolves names, including for deleted
  users. Prior art: `cost_layer_service_test.dart`, `counterparty_service_test.dart`.
- **Migration seam**: v5 — new columns/rename apply, seed/system rows get null
  `createdBy`. Prior art: `migration_test.dart`.
- **Widget seam**: owner activity screen renders events and is owner-gated. Prior art:
  `create_sale_test.dart` (GoRouter + provider harness).

## Out of Scope

- Cloud sync / backend and the `pending → processed` transition (V2) — only the
  status column and never-delete rule are built now.
- Login / failed-login events.
- A generic field-level diff engine — before/after detail is captured ad hoc per
  event type where meaningful.
- Editing, deleting, or purging audit entries; retention jobs.
- Per-record history panes on document detail pages (deferred — `createdBy` label is
  the only per-record surface in V1).
- Backfilling `createdBy` or audit events for pre-existing data.

## Further Notes

- Terminology to enter into `CONTEXT.md` during implementation: **audit log** (the
  outbox in its record-keeping role), **createdBy** (the creator stamp), **activity
  log** (the owner screen). A new ADR or an amended ADR-0006 records the status
  lifecycle and never-delete rule.
- Resolves the known gap of inconsistent operator fallback on document creation.
- Requires `dart analyze lib/` clean and a new test file (or extension) per the repo's
  testing conventions.
