# 06 — Docs: retire "cost layer", record the batch decision

**What to build:** The domain vocabulary and architecture records are updated to the
batch model. ADR-0004 is rewritten as "batches are the cost authority" noting the FEFO
nuance for expiry-tracked products. A new ADR records this decision: expiry is per-batch,
`StockBatch` replaces `Stock` + `InventoryCostLayer`, `hasExpiryDate` gates the receiving
prompt, and the `SaleItemBatch` ledger enables traceability and exact void restore.
`CONTEXT.md` gains **batch/stock batch**, **on hand**, **hasExpiryDate**, and **expiry
date**, and retires "cost layer". AGENTS.md boundaries updated to the batch model.

**Blocked by:** 01 — StockBatch data layer + service rewrite

**Status:** done

- [x] ADR-0004 rewritten; new ADR added for the batch decision
- [x] `CONTEXT.md` vocabulary updated ("cost layer" retired)
- [x] AGENTS.md boundaries reference batches and derived on-hand
