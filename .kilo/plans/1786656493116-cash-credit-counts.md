# Cash, Credit & Counts

Three sequenced, independently testable workstreams built on top of the existing
offline-first banking engine in `storylite/lib/`.

| WS | Area | Lands |
|----|------|-------|
| A  | Cash & Credit ledger | CashTransaction table + `Sale.paymentMethod` + credit sales + customer balance/statement |
| B  | Cash Reconciliation | CashCount table + expected/actual/difference snapshot |
| C  | Stock Count/Reconciliation | StockCount + StockCountItem + blind count + auto-adjustment |

All three land under a **single `schemaVersion = 7`** (Q14). Workstreams share one
migration pass; implementation is staged WS-by-WS but keeps one version number.
Pre-release app: **6→7 upgrade nukes data and recreates the schema** (matches
existing v6 wipe behavior; there is no user data of value yet).

---

## Grass-locked decisions (from the grilling session)

- **Keystone (Q2)** — New `Sale.paymentMethod` `TEXT` `CASH|CREDIT`, default `CASH`.
  A cash sale authors a `CashTransaction(IN, SALE, +total, saleId, customerId?)`.
  A credit sale authors **no** cash row.
- **Void reversal (Q3/Q4)** — A cash-sale void authors a **new** `CashTransaction(OUT,
  type=REFUND, saleId=<saleId>, amount=total)` (append-only compensation, ADR-0005).
  `REFUND` + `saleId` set ⇒ sale-void reversal; `REFUND` + `saleId` null ⇒ manual refund.
  Voiding a **credit** sale: no cash row (it has none) — the balance formula simply
  drops `saleStatus='voided'` sales (Q11).
- **Schema (Q5)** — `CashTransaction` below.
- **Expected cash (Q6)** — `expectedCash` = sum of **all** `CashTransaction` rows
  (void reversals self-cancel) in `[prevCount.date, thisCount.date)`, stored immutably
  on the `CashCount`. First count bounds from store start.
- **Single-pot (Q7)** — sum all types equally, no per-type slicing.
- **actualCash (Q8)** — manual minor-unit total entry.
- **Count is informational (Q9)** — posting stores expected/actual/difference; never
  fabricates a cash row. Owner books any explanatory movement manually afterward.
- **Roles (Q10)** — operators book **all** cash motions (payments, owner withdrawal/
  deposit, expense, manual refund, sales). **Owner-only = visibility** of cash reports,
  reconciliation, balances/statements. Owner can also do operator actions.
- **Balance (Q11)** — `Σ(active credit sales) − Σ(IN, CUSTOMER_PAYMENT, cust)
  + Σ(OUT, REFUND, cust)`.
- **Statement share (Q12)** — shareable generated export (copy/text + PDF via native
  share). **No** `Customer.phone` field, **no** in-app SMS/Telegram/WhatsApp delivery
  (offline-first, ADR-0001). Contact + delivery is a future separate workstream.
- **Payment (Q13)** — binary only; payments hit aggregate balance (not per-invoice);
  operators create credit sales.
- **Migration (Q14)** — single `schemaVersion = 7`, nuke-if-necessary, extend
  `migration_test.dart` allowlist.
- **Sale UI (Q15)** — Cash/Credit segmented toggle, **Cash default**; **Credit requires
  a customer** (blocks checkout until set).
- **Modularity (Q16)** — new `features/cash/` module + a **Cash** drawer item
  (owner-gated visibility surfaces). Stock Count lives under existing inventory feature.

---

## Schema changes (`tables.dart`, `database.dart`)

### New tables

Add to `tables.dart`, register in `@DriftDatabase(tables: [...])`.

```dart
class CashTransaction extends Table {
  TextColumn get id => text()();
  TextColumn get refNo => text()();
  TextColumn get direction => text()();               // IN | OUT
  TextColumn get type => text()();   // SALE | CUSTOMER_PAYMENT | EXPENSE
       // | OWNER_WITHDRAWAL | OWNER_DEPOSIT | REFUND | OTHER
  IntColumn get amount => integer()();                 // minor units, always +ve
  TextColumn get saleId => text().nullable()();
  TextColumn get customerId => text().nullable()();
  TextColumn get note => text().nullable()();
  TextColumn get createdBy => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class CashCount extends Table {
  TextColumn get id => text()();
  TextColumn get refNo => text()();
  DateTimeColumn get countDate => dateTime()();
  IntColumn get expectedCash => integer()();
  IntColumn get actualCash => integer()();
  IntColumn get difference => integer()();
  TextColumn get note => text().nullable()();
  TextColumn get countedBy => text()();
  DateTimeColumn get countedAt => dateTime().withDefault(currentDateAndTime)();
}

class StockCount extends Table {
  TextColumn get id => text()();
  TextColumn get refNo => text()();
  DateTimeColumn get countDate => dateTime()();
  TextColumn get countedBy => text()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class StockCountItem extends Table {
  TextColumn get id => text()();
  TextColumn get stockCountId => text()();
  TextColumn get productId => text()();
  RealColumn get systemQtySnapshot => real()();
  RealColumn get countedQty => real()();
  RealColumn get difference => real()();
}
```

### `Sale` column change

```dart
// Sale (tables.dart)
TextColumn get paymentMethod => text().withDefault(const Constant('cash'))();
// 'cash' | 'credit'
```

### Migration (`database.dart`)

- Bump `schemaVersion` 6 → 7.
- Extend `onUpgrade` wipe guard from `from < 6` to `from < 7` so a real 6→7 upgrade
  drops all tables and recreates with the current schema (incl. new tables + column).
- Add `CASH`, `COUNT`, `SCOUNT` prefixes to `refNoPrefix` in
  `lib/core/utils/ref_no.dart` (currently returns `UNK` for these).
  - `cash_transaction` → `CASH`
  - `cash_count` → `COUNT`
  - `stock_count` → `SCOUNT`

### `migration_test.dart`

Update the hardcoded `_v6Tables` allowlist (→ rename to `_v7Tables`) to include the new
tables, and assert the wipe reproduces them. Keep all existing migrations passing.

---

## Workstream A — Cash & Credit

### Service: `CashService`
`lib/core/services/cash_service.dart` (or `features/cash/application/cash_service.dart`).

In-transaction helpers following the existing `_db.transaction(() async {...})`
pattern + in-transaction outbox write (ADR-0006):

- `bookCashMovement({direction, type, amount, saleId?, customerId?, note?, createdBy})` —
  mint CASH refNo, insert `CashTransaction`, write `cash_movement_booked` outbox event.
  Amount is positive minor units; direction carries sign.
- `createCustomerPayment({customerId, amount, note?, createdBy})` —
  `bookCashMovement(IN, CUSTOMER_PAYMENT, amount, customerId)`.
- `createExpense({amount, note, createdBy})` →
  `bookCashMovement(OUT, EXPENSE, ...)`.
- `ownerWithdrawal({amount, note, createdBy})` → `(OUT, OWNER_WITHDRAWAL)`.
- `ownerDeposit({amount, note, createdBy})` → `(IN, OWNER_DEPOSIT)`.
- `manualRefund({amount, customerId?, note, createdBy})` →
  `(OUT, REFUND, customerId?)`.
- Queries: `getBalance()`, `getTransactions({from, to})`, `getLedger()`.

### `SaleService` changes
`lib/features/sales/application/sale_service.dart`

- `createSale({..., required paymentMethod, ...})` (`cash` default; `credit` allowed).
- If `paymentMethod == 'cash'`: after inserting the `Sale`, `bookCashMovement(IN, SALE,
  amount: totalAmount, saleId: saleId, customerId: customerId, createdBy)`. Same
  transaction.
- `voidSale`: after marking voided + batch restore, if the origin sale was cash
  (`sale.paymentMethod == 'cash'`), `bookCashMovement(OUT, REFUND, amount:
  sale.totalAmount, saleId: saleId, customerId, createdBy)`. **Do not** book a cash row
  for a voided credit sale. No balance table to update (fully derived).
- Credit sale: authors no cash transaction. `totalAmount` persists on the Sale as
  today.

### Balance & statement (derived, no tables)
`lib/core/services/customer_balance_service.dart`

- `getCustomerBalance(customerId)`:
  `Σ totalAmount where customerId & saleStatus='active' & paymentMethod='credit'`
  `− Σ amount where type='CUSTOMER_PAYMENT' & customerId`
  `+ Σ amount where type='REFUND' & customerId`.
- `getCustomerStatement(customerId)` → chrono list of {date, label, sign, amount}
  from active credit sales (label "Credit Sale") + customer payments (label "Payment")
  + refunds, with running outstanding balance.
- `getStatementSummary()`/`getAllCustomerBalances()` for the balances list screen.

### UI: `features/cash/` module
- `features/cash/presentation/` — Cash ledger screen, book-cash-movement form,
  customer balances list, customer statement screen (shareable copy/text + PDF export
  via native share; clipboard fallback).
- Add a **Cash** `_DrawerItem` in `lib/app/app_scaffold.dart` + GoRoutes in
  `lib/app/router.dart` (e.g. `/cash`, `/cash/balances`, `/cash/customers/:id`).
- **Owner-gate** the cash visibility surfaces (report/balance/statement/count views)
  by `session.userRole == 'owner'`; operators can still book movements.

### UI: sale `paymentMethod`
`lib/features/sales/presentation/create_sale.dart`
- Segmented Cash/Credit toggle, **Cash default**.
- When Credit selected, customer field becomes **required** — block checkout/complete
  with a validation message until a customer is set.

---

## Workstream B — Cash Reconciliation

### Service: `CashCountService` (`features/cash/application/` or core)
- `createCashCount({countDate, actualCash, note, countedBy})`:
  in-transaction, compute `expectedCash` = `SUM(amount)` over `CashTransaction` where
  `createdAt >= prevCount.countedAt` (or store start if first) and `< countDate`.
  Store `expectedCash`, `difference = expectedCash - actualCash`. **No cash row
  fabricated** (Q9). Mint COUNT refNo. Write `cash_count_created` outbox event.
- `getCounts()`, `getCount(id)`.

### UI
- Cash → "Count drawer" screen: shows expected, operator enters actualCash, review
  difference, save. Owner-only view/list of past counts. No auto-correction of drawer.

---

## Workstream C — Stock Count & Reconciliation

Reuses existing `StockService.adjustStock` (stock batches are the authority, ADR-0004).

### Service: `StockCountService` (`features/inventory/application/`)
- `createStockCount({countDate, note, countedBy})` → mint SCOUNT refNo.
- `addCountedItem(id, productId, countedQty)`: capture `systemQtySnapshot` =
  `StockBatchService.getQuantityOnHand(productId)` (captured but **hidden** during blind
  count Q3), store `countedQty`, `difference = systemQtySnapshot - countedQty`.
- `applyReconciliation({countId, createdBy})`: for each item with nonzero
  `difference`, call `StockService.adjustStock(quantityChange: -difference,
  reason: 'stock count $refNo', createdBy)`. Do it **in one transaction** grouping all
  item adjustments (single Adjustment per product, matching per-product `StockAdjustment`).
  `difference = system - counted`; if count has fewer than system, quantityChange is
  negative (consume), if more, positive (open batch).
- `getCounts()`, `getCount(id)`, `getCountItems(countId)`.

### UI (under inventory feature)
- Stock list gets a "Start count" action.
- Count session flow: pick products → **blind count** (product name + input, system qty
  hidden) → review (system vs counted vs diff now visible) → apply reconciliation →
  back to stock list, reload-on-pop (`await context.push(...)` + refresh per AGENTS.md).

---

## Validation

- `dart analyze lib/` → zero errors (warnings OK).
- `dart run build_runner build` after `tables.dart`/`database.dart` changes.
- `flutter test` — existing suite must stay green (esp. `migration_test.dart`,
  `create_sale_test.dart`, `counterparty_service_test.dart`, `sale_void_ledger_test.dart`).
- New tests (extend existing files per AGENTS.md testing section):
  - `cash_service_test.dart` — book each movement type; balance formula (incl. voided
    credit sales excluded, refunds added); statement running balance; refNo minting.
  - `cash_count_test.dart` — expectedCash window [prev, now], first count from store
    start, difference snapshot, no auto cash row (Q9), append-only immutability.
  - `sale_void_cash_test.dart` (extend `sale_void_ledger_test.dart`) — cash sale authors
    IN row; voiding cash sale authors OUT/REFUND/saleId row and nets to zero; voiding
    credit sale authors no cash row; balance reflects both.
  - `stock_count_test.dart` — blind count snapshot hidden/review revealed, reconciliation
    creates per-product adjustments with correct sign, insufficient/differential edge.
  - `migration_test.dart` update for v7 wipe + `_v7Tables` allowlist.

---

## Key risks / callouts

- **refNo prefixes** are hardcoded in `ref_no.dart`; missing new entity types silently
  return `UNK` — must add `CASH`/`COUNT`/`SCOUNT` (and the `generateRefNo` entityType
  strings used by the new services).
- **`onUpgrade` guard is `from < 6`**: a naive 6→7 bump would otherwise run *no*
  migration. Must change to `from < 7` (keep `migration_test.dart` in sync).
- **Void ordering**: the cash reversal row must be inside the same transaction as the
  `Sale` void so a crash mid-void can't leave the drawer ledger inconsistent
  (ADR-0006 — outbox + business row written together).
- **Balance fully derived, never stored** — keep it that way; do not add a balance
  column (Q11, ADR-0005-style authority).
- **Sharing scope** is export/copy only — no network calls (ADR-0001), no schema change.
- Stock reconciliation and cash reconciliation are **both informational-to-owner** at
  the accounting level, but stock reconciliation *does* create adjustments (it fixes
  stock truth); cash count does *not* fix the drawer automatically.
