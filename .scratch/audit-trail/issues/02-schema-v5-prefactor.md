# 02 — Schema v5 prefactor

**What to build:** The database foundation for the audit trail. Schema version bumps to 5 with no data backfill (app is in development): the outbox event gains a `status` column defaulting to `pending`; `operatorId` is renamed to `createdBy` on Sale, Receiving, and StockAdjustment; Product, ProductCategory, Unit, Supplier, and Customer gain nullable `createdBy` plus a nullable creator-name snapshot column. Child rows (line items, stock movements, cost layers, stock) carry no creator — the actor derives from the parent. Drift code is regenerated and every call site that referenced `operatorId` is updated so the whole app compiles and existing tests pass unchanged. A migration test covers the v4→v5 change.

**Blocked by:** None — can start immediately.

**Status:** done

- [x] Schema v5: `status` on the outbox event (default `pending`), `operatorId` → `createdBy` rename on the three document tables, nullable `createdBy` + creator-name snapshot on the five entity tables
- [x] Drift code regenerated; no stale generated references
- [x] All `operatorId` call sites updated; `dart analyze lib/` has zero errors
- [x] Existing test suite passes (behavior unchanged)
- [x] Migration test covers v4→v5 (new columns, rename, null creators for pre-existing rows)
