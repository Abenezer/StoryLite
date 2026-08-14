# Cash ledger, derived credit balance, and informative counts

Cash is the store's day-to-day float and a small retail business needs to know two things
about it: what should be in the drawer, and what the ledger says the drawer actually is.
This ADR pins down how those answers are produced without a backend.

## Cash ledger: one table, one writer

A single `CashTransaction` table is the authority on the cash ledger. Each row is an
append-only movement with a direction (`in` or `out`), a positive amount, a type, and the
document or party it touches. The drawer balance is never stored — it is derived as
`Σ in − Σ out`.

`CashService` is the only production writer of cash rows. Widgets never write a
`CashTransaction` directly: sale receipts and sale-void reversals are booked from inside
the sale transaction (called by `SaleService`), and the book-transaction screen calls the
service for every other movement (expense, owner deposit/withdrawal, customer payment,
manual refund, other). Every booking writes a `cash_transaction_booked` outbox event in the
same transaction (ADR-0006).

## Payment method on the sale

A `Sale` carries a `paymentMethod` of `cash` or `credit` (default cash). A cash sale books
an `(in, sale)` receipt in the sale transaction; a credit sale books no cash row — instead
it creates the customer's obligation. Voiding a cash sale books the compensating
`(out, refund)` reversal pointing at the origin sale; voiding a credit sale nets its two
statement halves to zero. Neither a receipt nor a reversal is ever deleted.

## Credit balance is derived, never stored

A customer's outstanding balance is computed on demand from active credit sales minus
customer payments plus manual refunds. A voided credit sale contributes `+total` then
`−total` and drops out of the balance automatically. A sale-void refund reversal never
counts because the origin sale was cash and no credit was extended. Nothing is written
when a balance is read, so a statement can always be rebuilt from the ledger.

## Counts are informative snapshots

A count tells the owner what should be there and what actually is — it does not change the
ledger. A cash count computes the expected cash as the ledger net over the window
`[previous count date → this count date)` (the first count bounds from the store's first
movement), then stores the expected/actual/difference triple. Void reversals self-cancel in
that window, so nothing is special-cased. Because the count never fabricates a ledger row,
fixing a short or surplus drawer is an explicit, deliberate owner action — booking an
explanatory movement.

A stock count works the same way at the batch layer: it opens a count session that captures
each selected product's hidden system on-hand snapshot, records the physical count, and on
apply turns every non-zero difference into the appropriate signed adjustment through the
existing adjustment path, all in one transaction. A count can only be applied once.

## Schema

Version 7 adds `Sale.paymentMethod` plus the `cash_transaction`, `cash_count`,
`stock_count`, and `stock_count_item` tables. As with prior development-stage schema
changes, the migration wipes data; no backfill is needed.
