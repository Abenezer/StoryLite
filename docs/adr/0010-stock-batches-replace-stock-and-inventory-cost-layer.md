# Stock batches replace Stock + InventoryCostLayer; expiry is per batch

The schema's split between `Stock` (quantity) and `InventoryCostLayer` (cost authority, per
ADR-0004) let the two drift apart and hid that a product's on-hand quantity may span
multiple costs and expiry dates. One `StockBatch` table replaces both: each batch records
`originalQuantity`, `remainingQuantity`, `unitCost`, `receivedAt`, its source document, and
a nullable `expiryDate`. On-hand quantity is derived as the sum of `remainingQuantity` and
is never stored.

Expiry moves from the product record onto individual batches. A product gains a
`hasExpiryDate` flag (default false) that gates the receiving prompt; when set, each
receiving line captures an expiry date per batch and sales consume FEFO (soonest-expiring
first, untracked batches last). Batches created before the flag is set simply have a null
expiry and are consumed as a fallback.

Sale cost tracking becomes a `SaleItemBatch` ledger: one row per batch consumed by each
sale line, recording `consumedQuantity`, `unitCost`, and `consumedCost`. The ledger is
written in the same transaction as the sale, is append-only, and is the basis for exact
sale-void restore — a void returns stock to precisely the batches the sale consumed
(ADR-0005), even when a sale spans multiple batches and costs.

`CostLayerService` is renamed `StockBatchService` and owns all batch mutation
(`createBatch`, `consumeBatches`, `restoreBatches`) plus derived queries (on-hand,
inventory value, expiring batches). Schema version 6 discards all data (development app) so
no backfill of the old `Stock`/`InventoryCostLayer` tables is needed.
