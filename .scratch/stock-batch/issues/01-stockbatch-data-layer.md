# 01 — StockBatch data layer + service rewrite

**What to build:** The whole backend of the batch model. Schema v6 with a full wipe on
upgrade: `StockBatch` replaces `InventoryCostLayer` (adds nullable `expiryDate` and
`receivingItemId`, keeps original/remaining quantity, unit cost, received date, source
transaction) and `Stock` is removed — on-hand quantity is derived as the sum of a
product's batch remaining quantities, guarded against negative. New `SaleItemBatch`
ledger (composite `sale_item_id` + `batch_id`, consumed quantity/cost). `Product` loses
`expiryDate` and gains `hasExpiryDate`. `CostLayerService` becomes `StockBatchService`
consuming FEFO (soonest expiry first, null-expiry last, ties by received date) for
expiry-tracked products and FIFO by received date otherwise. Sale writes ledger rows and
its void restores the exact batches from those rows (kept, per ADR-0005); receiving and
adjustment operate on batches; the app compiles and behaves correctly end-to-end, with
service, migration, and widget tests updated to the batch model.

**Blocked by:** None — can start immediately.

**Status:** done

- [x] Schema v6: `stock_batch` + `sale_item_batch` tables, `product.has_expiry_date`, `stock` and `inventory_cost_layer` removed; drift code regenerated
- [x] v5→v6 full-wipe migration (drop all, recreate); migration test asserts a seeded v5 DB comes up empty with the new schema
- [x] `StockBatchService` with FEFO/FIFO consumption, exact ledger-driven restore, inventory value, derived on-hand aggregation
- [x] Sale creates ledger rows; void restores exactly from the ledger; receiving/adjustment/product services use batches; no `Stock` reads/writes remain
- [x] UI that references removed fields updated so the app compiles (`hasExpiryDate` toggle, batch expiry badges/alerts, derived current stock)
- [x] `dart analyze lib/` zero errors; full test suite green (`stock_batch_service_test` replaces `cost_layer_service_test`, migration, receiving, create-sale)
