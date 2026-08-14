# 02 — Stock counting

**What to build:** The stock-count reconciliation flow. The `StockCount` and
`StockCountItem` tables already exist from ticket 01's v7 schema; this ticket builds the
service and UI on top. A `StockCountService` creates a count session, records each counted
product as a `StockCountItem` with its `systemQtySnapshot` captured at count time but
hidden during the blind-count step, and `applyReconciliation` turns every non-zero
difference into the appropriate signed adjustment through the existing stock-adjustment
path — all in one transaction (negative difference consumes batches, positive opens a
batch, one adjustment per counted product). `SCOUNT` refNos minted per count, and
`stock_count_created` / `stock_count_applied` outbox events written in-transaction. The
UI starts from the stock list: the operator picks which products to count, then blind
counts each (system on hand hidden to avoid bias), reviews a grid revealing system vs
counted vs difference, applies the reconciliation, and returns to the stock list which
reloads on pop per the repo convention.

**Blocked by:** 01 — Cash ledger, credit, and cash counting (supplies the v7 `StockCount` / `StockCountItem` tables)

**Status:** ready-for-agent

- [x] `StockCountService`: create session, record items with the captured-but-hidden `systemQtySnapshot`, list counts and their items
- [x] `applyReconciliation` creates one per-product signed adjustment per non-zero difference via the existing adjustment path in a single transaction — negative consumes batches, positive opens a batch — and mutates on-hand correctly
- [x] `SCOUNT` refNo minting and the `stock_count_created` / `stock_count_applied` in-transaction outbox events
- [x] Stock count UI: start from the stock list, pick products, blind-count each with system on hand hidden, review grid (system vs counted vs difference), apply, and return to a reloaded stock list
- [x] `stock_count_test.dart`: snapshot captured but hidden, review reveals differences, reconciliation creates signed adjustments and mutates batch on hand; widget flow test covers the pick → blind-count → review → apply path
- [x] `dart analyze lib/` zero errors; full test suite green
