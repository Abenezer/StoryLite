# StoryLite

Offline-first store management app for small retail businesses. Flutter + Drift + SQLite. No
backend, no cloud sync in V1.

## Tech Stack

- Flutter 3.47.1, Dart 3.13.1
- drift 2.31.0, drift_flutter 0.2.8, sqlite3_flutter_libs 0.5.42
- go_router 14.8.1, provider 6.1.5, uuid 4.6.0, crypto 3.0.7, intl 0.20.3
- material_ui 1.0.1 (Material decoupled from core SDK; see ADR-0013)

## Commands

- Analyze: `dart analyze lib/`
- Regenerate drift code: `dart run build_runner build`
- Build web: `flutter build web --release --wasm`
- Serve web: `python3 tool/serve_web.py 8080`
- Build + serve: `flutter build web --release --wasm && (pkill -f "serve_web.py" || true) && sleep 1 && python3 tool/serve_web.py 8080`
- Run on Chrome: `flutter run -d chrome --web-port=8080 --web-header=Cross-Origin-Opener-Policy=same-origin --web-header=Cross-Origin-Embedder-Policy=require-corp`

## Architecture

```
lib/
├── app/           — App shell: router, scaffold with drawer, theme
├── core/
│   ├── database/  — Drift tables + generated code + seed data
│   ├── services/  — Auth (PIN + SHA-256 hash), SessionProvider (ChangeNotifier), Outbox
│   └── utils/     — money.dart (ETB minor units), date_format.dart, ref_no.dart
└── features/
    ├── onboarding/     — First-run wizard: store name, owner, PIN, device ID
    ├── auth/           — PIN login, user selection
    ├── dashboard/      — Owner: sales/revenue/profit/stock alerts. Operator: action cards
    ├── items/          — CRUD, categories, units, hasExpiryDate flag, active/inactive filter
    ├── sales/          — Create sale (transactional), void sale (compensating movements)
    ├── receiving/      — Receive items (per-batch expiry capture), on-the-fly item creation
    ├── inventory/      — Stock list + batch breakdown, stock adjustment (transactional)
    └── settings/       — Store info, user management (owner-only)
```

## Domain model

The domain vocabulary lives in `CONTEXT.md` — the single source of truth for terms. The
architectural decisions behind them live in `docs/adr/`:

- `0001` — offline-first, no cloud in V1
- `0002` — money as integer minor units (Birr × 100), quantities as doubles
- `0003` — UUIDv7 ids + per-device refNos (`SALE-{deviceId}-{sequence}`)
- `0004` — stock batches are the cost authority for COGS and inventory value (FEFO when expiry is tracked)
- `0005` — sale void is compensation, not deletion
- `0006` — outbox written in-transaction, write-only in V1
- `0007` — receiving is the on-the-fly item creation path
- `0008` — suppliers and customers are name-only parties with nullable document links
- `0010` — `StockBatch` replaces `Stock` + `InventoryCostLayer`; expiry is per batch; `SaleItemBatch` ledger enables exact void restore

The operational rules these decisions imply are in the Boundaries section below.

## Testing

Run the whole suite with `flutter test`. Tests use an in-memory SQLite DB via
`AppDatabase.forTesting(NativeDatabase.memory())`, seeded per-test, and torn down after.

- `test/stock_batch_service_test.dart` — batch unit tests: CRUD immutability, oldest-first
  FIFO and FEFO (soonest-expiry first, untracked batches last) consumption,
  insufficient-stock errors, inventory valuation, exact void restore, per-item
  isolation, expiring-batch queries, and an end-to-end scenario
  (100@40 + 50@45 → sell 120@60 = COGS 4900, profit 2300).
- `test/sale_void_ledger_test.dart` — `SaleItemBatch` ledger rows per consumed batch, exact
  batch restore on void (ledger kept append-only), expired-stock sale warning.
- `test/stock_list_test.dart` — stock list shows derived on-hand + open-batch count and
  navigates to the batch breakdown screen.
- `test/receive_items_test.dart` — receiving widget flow, including on-the-fly item creation.
- `test/create_sale_test.dart` — create-sale widget flow with a `GoRouter` + provider test harness.
- `test/receiving_overflow_test.dart` — receiving quantity overflow guard.
- `test/counterparty_service_test.dart` — supplier/customer look-up-or-create, autocomplete
  search, and capture on receiving and sale documents.
- `test/migration_test.dart` — schema migrations: v5→v6 full wipe (no legacy `stock`/
  `inventory_cost_layer` tables survive).

Add a test file (or extend an existing one) whenever you change a business service or the
batch layer. For manual app checks, build + serve as above and open `http://localhost:8080`.

## Boundaries

**Always do:**
- Use `dart analyze lib/` before committing — must have zero errors (warnings OK).
- Regenerate drift code (`dart run build_runner build`) after changing tables.dart.
- Use `await context.push()` and reload data on return for list screens.
- Create outbox events inside the same transaction as the business operation (ADR-0006).
- Guard against negative stock before a transaction commits (sale, adjustment, batch consumption).
- Open stock batches inside the same transaction as the receiving/adjustment operation.

**Never do:**
- Re-read Item prices when computing SaleItem values — use historical snapshots (ADR-0004).
- Mutate `StockBatch.remainingQuantity` (or read historical Item prices) outside
  `StockBatchService` — batches are the cost authority (ADR-0004, ADR-0010).
- Use npm, yarn, or pip — this is a pure Flutter/Dart project managed by `flutter pub`.
- Introduce cloud sync, backend, or network calls in V1 — except the two narrow
  exceptions in ADR-0012 (Shorebird patch check on launch) and ADR-0017 (one-time
  OTP verification during onboarding).

**Ask first:**
- Adding new tables or columns — requires build_runner regeneration and migration planning.
- Changing the Drift schema version.

## Agent skills

### Issue tracker

Issues and specs live as markdown files under `.scratch/<feature>/` in this repo. See
`docs/agents/issue-tracker.md`.

### Triage labels

The five canonical roles with default label strings (`needs-triage`, `needs-info`,
`ready-for-agent`, `ready-for-human`, `wontfix`). See `docs/agents/triage-labels.md`.

### Domain docs

Single-context: one `CONTEXT.md` + `docs/adr/` at the repo root. See `docs/agents/domain.md`.
