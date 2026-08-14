# Cash, credit and counts — CashTransaction, customer credit, cash count and stock count

**Status:** ready-for-agent
**Type:** feature

## Problem Statement

The store's money and stock have no reconciliation story. A sale is recorded only as a
`Sale` with a `totalAmount`; the app cannot tell a cash sale from a credit sale, has no
record of what cash flowed in and out of the drawer, and cannot answer "how much cash
should be in the drawer, and how much is actually there?" Customers have no credit
balance visible anywhere, so the store cannot see who owes what or produce a statement to
share with them. Separately, physical stock can drift from system on hand, and the only
way to correct it today is a per-product manual adjustment — there is no structured,
auditable stock count that captures what was physically seen and reconciles it in one
deliberate step.

The money problem and the stock problem are the same shape: the system has a running
truth (the cash ledger on one side, the derived on-hand quantity on the other) with no
way to snap a physical count against it and record the difference.

## Solution

Introduce a single **Cash transaction** ledger — one table for every cash movement —
which becomes the authority for what is in the drawer. Sales gain a `paymentMethod`
(cash or credit): a cash sale writes a cash receipt into the ledger; a credit sale
writes no cash row. A **sale void** compensates by writing a reverse cash row, never by
deleting the original. Customer **credit balance** is always derived (active credit
sales minus payments plus refunds paid to the customer) — never stored. A statement is
generated from those same rows and can be shared as a text/PDF export.

A **cash count** snaps the drawer: the expected cash is computed from the ledger since
the previous count, the operator enters the actual cash physically found, and the
difference is recorded as an immutable audit snapshot. Reconciliations are informational
— a count never fabricates a ledger row; the owner books any explanatory movement
themselves afterwards.

A **stock count** does the same for inventory: the operator blind-counts selected
products (system on hand hidden to avoid bias), reviews the differences, then applies the
reconciliation, which automatically creates the corresponding signed stock adjustments —
up opens a stock batch, down consumes batches (the existing Adjustment rule).

Roles: operators can book every cash movement and start counts; the **owner** is the
only role with *visibility* of cash reports, reconciliation, and customer balances, and
can additionally do anything an operator can.

## User Stories

1. As an operator, I want every cash sale to automatically record a cash receipt in the
   drawer ledger, so that the ledger always reflects money that actually arrived.
2. As an operator, I want to choose whether each sale is cash or credit at checkout, so
   that the system records the truth about how the customer paid.
3. As an operator, I want credit sales to record no cash receipt, so that the drawer
   ledger only counts cash actually received.
4. As an owner, I want a sale I void that was paid in cash to automatically write a
   reversing cash row, so that the drawer ledger returns to needing no cash I didn't
   really have.
5. As an owner, I want voiding a credit sale to write no cash row, so that no cash
   movement is invented for a sale that never moved cash.
6. As an operator, I want to book a customer's payment against their credit balance, so
   that money received against money owed is recorded.
7. As an operator, I want to record store expenses, owner withdrawals, owner deposits,
   and manual refunds as cash movements, so that every drawer inflow and outflow is
   captured.
8. As an owner, I want to see a customer's credit balance at any time, so that I know how
   much each customer owes.
9. As an owner, I want that credit balance to update automatically from credit sales,
   customer payments, and refunds, so that I never have to maintain it by hand.
10. As an owner, I want a customer statement listing their credit sales and payments with
    a running outstanding balance, so that I can show the customer exactly what they owe.
11. As an owner, I want a customer statement I can share as exported text or PDF, so that
    I can send it to a customer through whatever channel they use.
12. As an operator, I want to record a cash count of what is physically in the drawer at
    a point in time, so that a physical count can be compared to the system's expectation.
13. As an owner, I want the app to show the expected cash (from the ledger since the
    previous count), the cash I count, and the difference, so that I can reconcile the
    drawer.
14. As an owner, I want a cash count to record its expected, actual, and difference as an
    immutable snapshot, so that there is an audit trail of what happened.
15. As an owner, I want a cash count to never create a cash movement on its own, so that
    the ledger is only ever changed by deliberate human-booked entries.
16. As an owner, I want to start a stock count and pick which products to count, so that I
    don't have to count the entire catalogue at once.
17. As an operator, I want to blind-count a product (system on-hand hidden while I count)
    so that my count is not biased by the system's number.
18. As an owner, I want the review step to show system on hand, my counted quantity, and
    the difference for each counted product, so that I can see the discrepancies.
19. As an owner, I want to apply the stock-count reconciliation and have the system
    automatically create the stock adjustments (up opens a batch, down consumes batches),
    so that on hand comes to match what was physically counted.
20. As an owner, I want cash counts, stock counts, and adjustments to each carry refNo
    and be recorded in the audit log, so that every reconciliation is traceable.

## Implementation Decisions

### Schema (v7, full wipe)

One single `schemaVersion` bump to **7**. Because the app is pre-release and v6 already
wiped on upgrade, the 6→7 upgrade recreates the schema from scratch rather than
row-migrating. A new column on an existing table and several new tables all land under
this one version.

- **`Sale.paymentMethod`** (new column, default `cash`): `TEXT`, one of `cash` | `credit`.
  This is the only existing table touched.
- **`CashTransaction`** (new): id, refNo (`CASH-{device}-{seq}`), `direction`
  (`in` | `out`), `type` (`sale` | `customer_payment` | `expense` |
  `owner_withdrawal` | `owner_deposit` | `refund` | `other`), `amount` (minor units,
  always positive — `direction` carries the sign), nullable `saleId` (pairs a sale's
  cash receipt to its void reversal), nullable `customerId` (required when booking a
  `customer_payment` or a refund to a customer), nullable `note`, `createdBy`,
  `createdAt`. Append-only; nothing is ever mutated or deleted.
  - `type = refund` with `saleId` set means a sale-void reversal; `type = refund`
    with `saleId` null means a manual refund.
  - A **cash sale** writes `(in, sale, +total, saleId, customerId?)`. A **credit
    sale** writes no row.
  - A **cash-sale void** writes `(out, refund, −total, saleId, customerId?)` in the
    same transaction as the void. A credit-sale void writes no cash row.
- **`CashCount`** (new): id, refNo (`COUNT-{device}-{seq}`), `countDate`, `expectedCash`,
  `actualCash`, `difference` (minor units), nullable `note`, `countedBy`, `countedAt`.
  `expected`/`actual`/`difference` are immutable snapshots taken at count time.
- **`StockCount`** (new): id, refNo (`SCOUNT-{device}-{seq}`), `countDate`, `countedBy`,
  nullable `note`, `createdAt`.
- **`StockCountItem`** (new): id, `stockCountId`, `productId`, `systemQtySnapshot`,
  `countedQty`, `difference` (quantities as real). `systemQtySnapshot` is captured at
  count time but **hidden during the blind-count** step.
- **Migration**: `schemaVersion` 6→7, full wipe (`from < 7` branch drops all tables and
  `createAll()`s the new schema, extending today's `from < 6` guard). `refNoPrefix` in
  `ref_no.dart` gains `CASH`, `COUNT`, `SCOUNT` mappings. Migration test updates the
  hardcoded v6 table allowlist to v7 and asserts the new tables + `paymentMethod`
  column exist after upgrade.

### Ledger and cash authority

- `CashService` owns every `CashTransaction` write and the derived drawer balance. All
  cash rows are created exclusively through it — nothing writes to `CashTransaction`
  directly from a widget.
- Drawer balance (cash authority) is derived: `Σ the cash ledger` over a window. The
  reconciliation expected-cash query sums **all** `CashTransaction` rows in
  `[previousCount.date, thisCount.date)` — void reversals self-cancel, so no row is
  special-cased. The very first count bounds from the store's creation.
- In-transaction outbox events (`cash_movement_booked`, `cash_count_created`,
  `stock_count_created`, `stock_count_applied`) are written alongside the business rows,
  matching the existing audit-log pattern.

### Credit balance and statement (derived, never stored)

- No balance table and no balance column. `CustomerBalanceService` derives everything:
  - Balance = `Σ{active credit sales to the customer}` − `Σ{inflow customer_payment}`
    + `Σ{outflow refund to the customer}`.
  - "Active" means `saleStatus = active` — voided credit sales drop out automatically
    (a voided credit sale has no cash row, so its only effect is vanishing from the
    sales sum).
  - Customer payments and refunds are matched by `customerId` on the cash rows.
- `CustomerStatementService`/method produces the chrono statement (credit sales as
  "Credit sale", payments as "Payment", refunds as "Refund") with a running outstanding
  balance, starting from the derived balance for ordering.
- Sharing is an **export** (copy as text; native share for PDF). No `Customer` schema
  change, no in-app SMS/Telegram/WhatsApp delivery — consistent with offline-first
  (ADR-0001). Capturing a customer contact and real delivery is out of scope (further
  work).

### Services

- **`SaleService`** changes: `createSale` takes a `paymentMethod` (default `cash`);
  when `cash`, it books `(in, sale)` in the same transaction as the sale. `voidSale`
  books the `(out, refund, saleId)` reversal only when the origin sale was `cash`;
  a voided credit sale writes no cash row. No balance table is touched — balances are
  derived.
- **`CashService`** (new): `bookCashMovement` (single in-transaction helper covering
  sale receipts, customer payments, expenses, owner withdrawals/deposits, manual
  refunds) plus the ledger/balance queries.
- **`CashCountService`** (new): `createCashCount` computes `expectedCash` over the
  window, stores the snapshot, writes the audit event. Posting never fabricates a cash
  row.
- **`StockCountService`** (new, inventory feature): creates a count session, records
  each `StockCountItem` with the captured-but-hidden `systemQtySnapshot`, and
  `applyReconciliation` turns each non-zero difference into the appropriate signed
  adjustment via the existing stock-adjustment path — all in one transaction. Because
  `StockAdjustment` is per-product, one adjustment is created per counted product.
  `difference = systemQtySnapshot − countedQty`; negative difference consumes batches,
  positive opens a batch.

### UI

- **Sale screen**: a Cash/Credit segmented toggle, **Cash default**; choosing Credit
  makes the customer field **required** (checkout is blocked until a customer is chosen,
  so credit balances attach to a named customer).
- New **Cash** drawer section (owner-gated for visibility surfaces — ledger reports,
  reconciliation, customer balances/statement): the owner sees all; operators can still
  book movements. Routing slots for the ledger, the reconciliation, customer balances,
  and a customer statement.
- **Cash reconciliation** screen: shows expected cash (computed at count time), prompts
  for the manually entered actual cash, shows the difference before saving, and lists
  past counts.
- **Stock count** (under the inventory feature): start from the stock list, pick
  products, then blind-count each (quantity input, system on hand hidden), then a review
  grid revealing system vs counted vs difference, then apply reconciliation and return
  to the stock list (reload on pop per the repo convention).

## Testing Decisions

- **What makes a good test**: external behavior only — a business operation leaves the
  right ledger rows, the right derived balance/statement, the right count snapshot, and
  the right adjustments. Never assert on internal helpers.
- **Service seam (primary)**: in-memory DB (`AppDatabase.forTesting`), the same seam as
  `stock_batch_service_test.dart` and `counterparty_service_test.dart`. New service tests:
  `cash_service_test.dart` (each movement type books the right `CashTransaction`;
  balance formula with voided credit sales excluded and refunds to a customer added;
  statement running balance; `CASH` refNo minting), `cash_count_test.dart` (expected-cash
  window `[previous count → this count]`, first count from store start, immutable
  snapshot, no auto cash row), and `stock_count_test.dart` (snapshot captured but hidden,
  review reveals differences, reconciliation creates per-product signed adjustments and
  mutates batch on hand correctly).
- **Widget seams**: extend `create_sale_test.dart` (GoRouter + provider harness) for the
  Cash/Credit toggle and the Credit-requires-customer rule; a reconciliation/count widget
  flow test follows the existing receiving/sale flow harness pattern.
- **Migration seam**: extend `migration_test.dart` — seeded v6 DB comes up as an empty
  v7 schema with the new tables and the `payment_method` column, hardcoded allowlist
  renamed to the v7 set.
- Prior art for all of the above: the existing `stock_batch_service_test.dart`,
  `sale_void_ledger_test.dart` (extend for the cash void reversal), `counterparty_service_test.dart`,
  `migration_test.dart`, and `create_sale_test.dart` GoRouter harness.

## Out of Scope

- Customer phone/contact capture and in-app message delivery (Telegram/WhatsApp/SMS) —
  the statement is exported text/PDF only; contact + delivery is a future, separate
  change.
- Partial-payment sales (a sale split cash + credit) — `paymentMethod` is binary; a split
  is future work modelled as separate sales.
- Per-invoice payment allocation — customer payments reduce the customer's aggregate
  balance, not a specific sale.
- Denomination-based cash counting — `actualCash` is a manually entered total; a
  per-denomination breakdown is a future enhancement that changes only how `actualCash`
  is produced.
- Auto-correcting the drawer from a cash count — counts are informational; the owner
  books corrective movements deliberately.
- Backfilling or preserving data through the v6→v7 wipe — the re-onboard after upgrade
  is accepted, and references restart from 1.

## Further Notes

- Terminology entering `CONTEXT.md` during implementation: **cash transaction** (the
  ledger row), **payment method** (cash | credit), **credit balance** (derived), **cash
  count** / **stock count**, **expected cash**. These terms should be pinned in the
  glossary as the feature lands, and this feature's ADR written (offline-first cash
  ledger; derived credit balance; informative counts; compensation on sale-void cash).
- `paymentMethod` on a credit sale is the signal that drives the whole cash-sales branch:
  `cash` ≡ "this sale moved cash", `credit` ≡ "this sale moved no cash yet". The ledger
  stays the single cash authority.
- Requires `dart run build_runner build` after the schema change and `dart analyze lib/`
  clean, per the repo conventions. The schema change is an "ask first" item under
  AGENTS.md — this spec is that request.
