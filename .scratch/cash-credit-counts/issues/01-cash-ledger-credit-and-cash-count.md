# 01 — Cash ledger, credit, and cash counting

**What to build:** The whole cash world in one slice. Schema bumps to v7 (full wipe) with
`Sale.paymentMethod` (default `cash`) plus the `CashTransaction` and `CashCount` tables —
and, because the spec mandates a single version bump, the `StockCount` / `StockCountItem`
tables land here too even though ticket 02 is the one that uses them. `CASH` and `COUNT`
refNo prefixes join `ref_no.dart`. A `CashService` becomes the sole writer of cash rows
and the ledger/balance query authority; a cash sale books `(in, sale)` in the same
transaction as the sale, a cash-sale void books the `(out, refund, saleId)` reversal in
the same transaction as the void, and a credit sale — or credit-sale void — writes no
cash row. Operators can book every cash movement (expense, owner withdrawal, owner
deposit, manual refund, customer payment) from a book-movement screen; the owner sees the
ledger, the customer credit balances, the statement, and the cash reconciliation. Customer
credit balance is always derived (active credit sales − customer payments + refunds paid
out) and never stored; a statement lists the rows chronologically with a running balance
and exports as text/PDF. A cash count snaps the drawer: expected cash is summed over
`[previous count → this count]` (first count from store start), actual cash is entered
manually, the immutable snapshot is saved, and a count never fabricates a ledger row.
All operations write their outbox events in-transaction.

**Blocked by:** None — can start immediately.

**Status:** ready-for-agent

- [x] Schema v7: `Sale.paymentMethod` (default `cash`), `CashTransaction`, `CashCount`, `StockCount`, `StockCountItem`; v6→v7 full-wipe migration (extended `from < 7` guard); `CASH`/`COUNT`/`SCOUNT` refNo prefixes; drift code regenerated; `migration_test.dart` allowlist updated to v7 and asserts the new tables + `payment_method` column exist after upgrade
- [x] `CashService` is the only path that writes `CashTransaction` rows (no widget writes directly); `bookCashMovement` covers sale receipt, customer payment, expense, owner withdrawal, owner deposit, and manual refund; ledger + derived drawer-balance queries live here
- [x] `createSale` takes `paymentMethod` (default `cash`): a cash sale books `(in, sale)` in-transaction, a credit sale writes no cash row; sale screen has a Cash/Credit toggle (Cash default) and Credit makes the customer field required, blocking checkout until one is chosen
- [x] `voidSale` books the `(out, refund, saleId)` reversal only when the origin sale was cash; a voided credit sale writes nothing; `sale_void_ledger_test.dart` extended to cover the cash reversal
- [x] Operator can book expense, withdrawal, deposit, manual refund, and customer payment from the book-movement screen; the owner-gated Cash drawer section exposes the ledger, and booking/ledger carry refNo and the `cash_movement_booked` outbox event
- [x] `CustomerBalanceService` derives balance as active credit sales − customer payments + refunds (voided credit sales drop out automatically), never stored; owner sees a balances list and a chrono statement with running outstanding balance, exportable as text/PDF; statement and balances are owner-only surfaces
- [x] `CashCountService`: `createCashCount` computes expected cash over `[previous count → this count]` (first count from store start), saves an immutable expected/actual/difference snapshot, never creates a cash row; reconciliation screen shows expected vs entered actual vs difference before saving and lists past counts; `cash_count_created` outbox event
- [x] Service tests (`cash_service_test.dart`, `cash_count_test.dart`) assert ledger rows, the balance formula, statement running balance, the expected-cash window, and immutability; widget tests cover the sale toggle + credit-requires-customer rule and the reconciliation flow
- [x] `dart analyze lib/` zero errors; full test suite green
