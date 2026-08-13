# Per-batch stock with expiry — StockBatch replaces CostLayer and Stock

**Status:** done
**Type:** feature

## Problem Statement

Expiry is modelled on the Product, but a product's expiry is really a property of the
stock it received, not of the product itself: two deliveries of the same product can
expire on different dates. Today the operator can only set a single product-level expiry
in the product form, receiving never captures expiry at all, and the dashboard's
"Expiring" alerts key off that single product date — so the stock actually on the shelf
is misrepresented. Meanwhile the cost authority lives in a separate `InventoryCostLayer`
table (per-receipt FIFO batches of quantity, unit cost, and received date) that is
structurally almost identical to a stock batch — two tables modelling the same per-batch
reality, plus a `Stock` table holding a running per-product total that duplicates what the
layers already know. The model is split across three places.

## Solution

Make the batch the single per-batch record: `StockBatch` stores original quantity,
remaining quantity, unit cost, received date, and expiry date, and **is** the FIFO cost
authority. The separate `InventoryCostLayer` and `Stock` tables are removed; a product's
on-hand quantity is derived as the sum of its batches' remaining quantities. Products gain
a `hasExpiryDate` flag that controls whether receiving asks for an expiry per batch. A
sale automatically consumes the correct batches (FEFO — soonest expiry first — for
expiry-tracked products, FIFO by received date otherwise) and persists which batches it
consumed in a `SaleItemBatch` ledger, invisible to the operator, making the system
traceable. Sale void restores the exact batches the sale consumed.

## User Stories

1. As an operator, I want to enter an expiry date when receiving a batch of a product
   that expires, so that each received batch carries its own expiry.
2. As an operator, I want products that don't expire to receive without any expiry
   prompt, so that the flow stays fast for non-perishables.
3. As an operator, I want to receive the same product on different days with different
   expiry dates, so that the app reflects what is actually on the shelf.
4. As an operator, I want a receipt line to show the expiry I entered for that batch, so
   that I can confirm what I captured.
5. As an owner, I want the dashboard "Expiring" alert to list batches (product, remaining
   quantity, expiry date) rather than whole products, so that I know how much stock needs
   to move.
6. As an owner, I want batches that are already past their expiry date flagged as
   expired, so that I can pull them.
7. As an owner, I want a product's summary to show the soonest expiry among its batches
   on the shelf, so that I can see risk at a glance.
8. As an operator, I want sales to automatically draw from the soonest-expiring batch
   first for expiry-tracked products, so that I never have to think about rotation.
9. As an operator, I want to sell expired stock without a hard block, so that I can still
   move stale goods (e.g. at a discount) while the system has told me it's expired.
10. As an owner, I want each sale line to record which batches it consumed and how much,
    so that I can trace exactly which expiry batches were sold to whom.
11. As an owner, I want a voided sale to put back exactly the batches it consumed, so
    that batch remaining quantities and on-hand totals stay exact after a void.
12. As an owner, I want the stock list to show each product's current on-hand quantity and
    how many open batches it has, so that I can see the aggregate at a glance.
13. As an owner, I want to drill into a product's batches — remaining quantity, unit
    cost, received date, and expiry — so that I can see the per-batch detail behind the
    total.
14. As an owner, I want a stock count correction up to open a batch and a correction down
    to consume batches, so that adjustments keep the batch model coherent.
15. As an owner, I want upward-adjustment batches on expiry-tracked products to have no
    forced expiry, so that corrections for unknown-extra stock aren't blocked.
16. As an owner, I want inventory value and profit to come from batch remaining × unit
    cost exactly as they do today, so that accounting behavior is unchanged.
17. As a developer, I want a full data wipe on upgrade, so that early-development data
    doesn't get half-migrated into the new model.

## Implementation Decisions

### Schema (v6, full wipe)

- **`StockBatch` replaces `InventoryCostLayer`**: id, productId, `originalQuantity`,
  `remainingQuantity`, `unitCost`, `receivedAt`, `sourceTransactionId` (kept as today),
  plus nullable `expiryDate` and nullable `receivingItemId`. One row per receiving line
  or upward adjustment. **Batches are never deleted** — `remainingQuantity` only ever
  decrements (and restores on void).
- **`Stock` table is removed.** On-hand quantity is derived: `Σ remainingQuantity` over a
  product's batches. Negative stock is guarded by a pre-check against the derived total
  plus the batch consumer's own insufficient-quantity error.
- **`Product`**: `expiryDate` column removed; `hasExpiryDate` boolean added (default
  false). The `costPrice` convenience copy stays as-is — still updated to the latest
  received cost, still not used for COGS.
- **`SaleItemBatch`** (new): composite primary key `(sale_item_id, batch_id)`; columns
  `consumedQuantity`, `unitCost`, `consumedCost`. Append-only ledger, one row per batch a
  sale item consumed, written inside the sale transaction. Survives void.
- **`StockMovement`** unchanged — product-level movement history, no batch column.
- **Migration**: `schemaVersion` 5→6. On upgrade, `DROP TABLE` all existing tables and
  `createAll()` the new schema. The `from < 6` branch short-circuits to the wipe before
  any legacy renames. Migration test covers v5→v6: a seeded v5 DB comes up as an empty v6
  schema (no `stock`, no `inventory_cost_layer`; `stock_batch` and `sale_item_batch`
  present; `product` has `has_expiry_date` and no `expiry_date`).

### Cost authority and consumption order

- `CostLayerService` is renamed to **`StockBatchService`** and operates on batches.
- Consumption order: **FEFO** for products with `hasExpiryDate` — soonest `expiryDate`
  first, batches with null expiry sorted last, ties broken by `receivedAt` ascending.
  All other products consume **FIFO** by `receivedAt`. Consumption returns the per-batch
  breakdown (batchId, unitCost, consumedQuantity, consumedCost).
- Inventory value and COGS keep today's semantics: `Σ remainingQuantity × unitCost`, and
  sale line `cogs` from consumed batches.

### Business services

- **Sale**: pre-checks the derived on-hand total, consumes batches per the order rule,
  writes one `sale_item_batch` row per consumed batch, computes `cogs` and line values as
  today. Selling when only expired batches remain is allowed with a non-blocking warning
  surfaced in the UI.
- **Sale void**: restore is driven by the ledger — the sale's `sale_item_batch` rows name
  the exact batches to restore, applied in reverse, replacing today's newest-first
  heuristic. Ledger rows are kept (ADR-0005 compensation); `sale_status = voided` marks
  the sale.
- **Receiving**: when the product `hasExpiryDate`, the quantity sheet captures an expiry
  per line (default today+30, past dates allowed); one expiry per product per receipt.
  Each line creates a `StockBatch` with `receivingItemId` and the captured expiry.
  On-the-fly product creation no longer inserts a `Stock` row.
- **Stock adjustment**: `previousQuantity` is derived from batches at adjust time.
  Upward opens a batch (`sourceTransactionId` = adjustment id, expiry null — skipped by
  expiry alerts); downward consumes batches. `StockAdjustment` and `StockMovement`
  records are written as today.
- **Product service**: `createProduct`/`updateProduct` manage `hasExpiryDate` instead of
  `expiryDate`. `getProductsWithStock` derives on-hand from batches. `getExpiringProducts`
  becomes "products with an open batch expiring within the threshold".

### UI

- **Product form**: the expiry-date field is replaced by a `hasExpiryDate` toggle,
  settable anytime; it only affects future receipts.
- **Product list**: expiry badge = soonest open-batch expiry; no batch, no badge.
- **Dashboard**: "Expiring" lists batches — product name, remaining quantity, expiry
  date — within the 30-day window; expired batches flagged; quantity-aware. Inventory
  value and profit unchanged.
- **Stock list**: product-level rows with derived on-hand quantity and open-batch count;
  tapping a product opens a batch-breakdown view (remaining quantity, unit cost, received
  date, expiry) in the inventory feature.
- **Receipt detail**: lines show the captured expiry. **Sale detail**: no batch/expiry
  surfaced (operator-invisible by design).
- **Adjustment**: current-stock display uses the derived total.

### Vocabulary and docs

- Retire "cost layer" from `CONTEXT.md`, ADR-0004, and AGENTS.md in favor of **batch**.
- ADR-0004 rewritten as "batches are the cost authority", noting the FEFO nuance for
  expiry-tracked products.
- A new ADR records this decision: expiry is per-batch; `StockBatch` replaces
  `Stock` + `InventoryCostLayer`; `hasExpiryDate` gates the receiving prompt; the
  `SaleItemBatch` ledger enables traceability and exact void restore.
- AGENTS.md boundaries updated: on-hand comes from batch remaining quantities; batch
  mutation stays inside `StockBatchService`; the receiving prompt and `hasExpiryDate`
  rule noted.

## Testing Decisions

- **What makes a good test**: external behavior only — business operations leave the
  right batch state, the right ledger rows, and the right alerts. Never assert on
  internal helpers.
- **Service seam (primary)**: in-memory DB (`AppDatabase.forTesting`). The existing
  `cost_layer_service_test.dart` is rewritten to `stock_batch_service_test.dart`: CRUD
  immutability, FEFO ordering (soonest expiry first, null-expiry last, ties by received
  date), FIFO for non-expiry products, insufficient-batch errors, inventory valuation,
  exact ledger-driven void restore, per-product isolation, the 100@40 + 50@45 → sell
  120@60 = COGS 4900 / profit 2300 scenario, and new ledger-row assertions.
- **Migration seam**: v5→v6 full-wipe test (seeded v5 DB → empty v6 schema). Prior art:
  `migration_test.dart`.
- **Widget seams**: receiving flow captures expiry per line when `hasExpiryDate`
  (extend `receive_items_test.dart`); create-sale writes ledger rows and still shows
  correct totals (`create_sale_test.dart` GoRouter + provider harness); stock list shows
  derived totals and the batch breakdown (prior art: `create_sale_test.dart` harness).
- Existing tests that assert on `Stock`, `InventoryCostLayer`, or product `expiryDate`
  are updated to the batch model.

## Out of Scope

- A consumption report / batch history screen in settings (the ledger is written and
  queryable; the screen is future work).
- Blocking the sale of expired stock (warn-only in V1).
- Multi-expiry of the same product within a single receipt (one expiry per product per
  receipt; a second receipt covers a second expiry).
- Backfilling or preserving pre-existing data through the wipe.
- Batch-level fields on `StockMovement` or stock adjustments-by-batch.
- Selling-price or product-level expiry defaults beyond the receiving prompt.

## Further Notes

- Terminology entering `CONTEXT.md` during implementation: **batch / stock batch**, **on
  hand** (derived), **hasExpiryDate**, **expiry date**. "Cost layer" is retired.
- Requires `dart run build_runner build` after the schema change and `dart analyze lib/`
  clean, per the repo's conventions. The schema change is a "ask first" item under
  AGENTS.md — this spec is that request.
- App re-onboards once after upgrade and document references restart from 1 — accepted
  consequence of the full wipe.
