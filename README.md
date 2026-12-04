# StoryLite

**Offline-first store management for small retail businesses.**

StoryLite is a desktop-class point-of-sale and inventory application that runs entirely on the
shop's own machine. It records what the store owns, what it sold, what it paid, and who did
it — with no server, no cloud account, and no internet connection required.

Built with Flutter · Drift (SQLite) · Dart

[![License: Apache-2.0](https://img.shields.io/badge/License-Apache_2.0-blue.svg)](LICENSE)

---

## Contents

- [Concept](#concept)
- [Product scope](#product-scope)
- [Why offline-first](#why-offline-first)
- [Why Flutter](#why-flutter)
- [Architecture](#architecture)
- [Domain model and invariants](#domain-model-and-invariants)
- [Write-path walkthrough](#write-path-walkthrough)
- [Platform targets](#platform-targets)
- [Getting started](#getting-started)
- [Testing](#testing)
- [Project layout](#project-layout)
- [Documentation](#documentation)
- [Status and scope](#status-and-scope)

---

## Concept

A small shop — a boutique, a hardware store, a pharmacy, a café — does not need a cloud ERP.
It needs to answer five questions accurately, every day:

1. **What do I have?** — on-hand stock, per item and per received batch.
2. **What did I sell, and what did it cost me?** — line-item revenue and true cost of goods.
3. **Where is my cash?** — drawer balance, credit owed by customers, and the difference.
4. **What changed, and who changed it?** — an append-only trail of every business operation.
5. **Can I recover?** — point-in-time snapshots and a portable backup file.

StoryLite answers those questions on the device that already sits on the counter. The device
is the source of truth. There is no sync conflict to resolve, no outage to wait out, and no
monthly hosting bill.

The product is deliberately narrow: one store, one database, two roles.

| Role         | Can do                                                                                     |
| ------------ | ------------------------------------------------------------------------------------------ |
| **Owner**    | Everything: sales, receiving, stock, cash, settings, user management, Data Vault, activity |
| **Operator** | Daily operations: sales, receiving, stock adjustments and counts, cash entries             |

Access is gated by a per-user PIN (salted SHA-256), and the owner's session unlocks
administrative surfaces.

## Product scope

- **Catalogue** — items, categories, units of measure, optional per-item expiry tracking, and
  atomic CSV import with a preview and rollback.
- **Receiving** — inbound stock recorded as costed batches, with per-batch expiry dates; new
  items can be created on the fly.
- **Sales** — multi-line cart, cash or credit settlement, price overrides where permitted,
  printable PDF sale documents, and compensation-based voiding.
- **Inventory** — derived on-hand quantities, batch breakdown, signed adjustments, and guided
  physical stock counts that post every difference in one transaction.
- **Cash and credit** — an append-only cash ledger, informative drawer counts, customer credit
  balances, statements, and payments.
- **Audit** — every write emits an in-transaction outbox event; the owner can read the trail
  chronologically.
- **Data Vault** — whole-database snapshots, `.storylite` backup files, restore, and
  device transfer without any cloud.
- **Localization** — English and Amharic, with locale-aware money, quantity, and date formats.

---

## Why offline-first

Retail stalls and small shops frequently operate with unreliable power and connectivity. A
system that blocks a sale while it waits for a server is worse than a paper notebook.

StoryLite makes the local database the authority (see
[ADR-0001](docs/adr/0001-offline-first-no-cloud-in-v1.md)). Every business rule, transaction,
and report assumes the device is the system of record, so the app is fully functional in a
basement with no signal.

This is not a temporary simplification. The write path is designed so a future sync backend
can be layered on without re-architecting it: every operation writes a structured outbox event
in the same transaction as the business change ([ADR-0006](docs/adr/0006-outbox-written-in-transaction-write-only-in-v1.md)).
In V1 those events serve as the audit log; later they can be replayed to a server.

There are exactly two network exceptions, both non-business and both documented:

- the Shorebird over-the-air patch check on launch ([ADR-0012](docs/adr/0012-over-the-air-updates-via-shorebird.md));
- one-time owner phone verification during first-run onboarding ([ADR-0017](docs/adr/0017-one-time-phone-verification-at-onboarding.md)).

Neither ever reads or writes business data.

---

## Why Flutter

Flutter is the load-bearing choice in this project, not a cosmetic one.

**1. One codebase across the form factors a shop actually uses.**
The primary target is a Windows desktop or laptop on the counter; owners also use Android
phones, and the web build supports browser-based use and evaluation. Flutter compiles the same
Dart source to all of them, so the sale screen, batch logic, and validation rules are literally
the same code — not three drifting implementations.

**2. A real, local SQL database on every target.**
Business software lives or dies on its data layer. Drift gives StoryLite a single schema and a
single set of typed queries over SQLite: `sqlite3` with FFI on Windows, Android, and desktop,
and SQLite compiled to WebAssembly in the browser. That means the same migrations, the same
transactions, and the same constraints everywhere. An Electron or React Native stack would
either need a second data layer or a bridge; Flutter's FFI and Wasm paths keep one.

**3. Compile-time safety for a rule-heavy domain.**
StoryLite encodes real accounting invariants: integer minor units for money, immutable batch
costs, append-only ledgers, derived balances, and transactional boundaries. Dart's sound null
safety, exhaustive pattern matching, and strong typing make those invariants expressible in
the type system. The same language covers UI, services, and tests, so refactors are checked
end to end.

**4. Dense, responsive operational UI.**
Inventory and cash screens are tables, not brochures: many rows, inline editing, keyboard
input, and immediate recomputation. Flutter's retained-mode renderer handles this without a
webview, and the responsive shell adapts from a desktop sidebar to a phone layout with the
same widgets.

**5. Testability as a first-class property.**
`flutter test` runs business services against an in-memory SQLite database and drives full
widget flows through a `GoRouter` harness. The suite covers batch consumption, void restore,
cash reconciliation, migrations, vault restore, and the receiving/sale screens. Because the
data layer is the same on every platform, a green suite is meaningful evidence, not a mock
theatre.

**6. Patch delivery without an app store.**
Small shops will not visit a store page to install a fix. Shorebird lets StoryLite ship Dart
code patches over the air while the application stays fully offline for business data.

**7. Operational simplicity.**
The deliverable is a Windows installer or a portable folder — no runtime, no server, no
database service, no Node modules. The dependency graph is Flutter, SQLite, and a small set of
focused packages. That is a support burden a small team can actually carry.

**Trade-offs, stated honestly.** Flutter desktop does not inherit native platform widgets, the
release binary is larger than a hand-written native app, and the Wasm web target requires
cross-origin isolation (COOP/COEP headers) for SQLite. Those costs are acceptable because the
alternative — multiple codebases for a two-role, single-store product — is higher.

The UI layer uses `material_ui` rather than the SDK-bundled Material library, following
Flutter's decoupling of the design system ([ADR-0013](docs/adr/0013-adopt-standalone-material-ui.md)).

---

## Architecture

StoryLite is a layered, feature-first Flutter application. Dependencies point inward: screens
depend on application services; application services depend on the database and core services;
nothing in the data layer knows about widgets.

```
┌──────────────────────────────────────────────────────────────┐
│  Presentation                                                │
│  features/*/presentation · app/ (router, shell, theme)       │
│  go_router · provider · material_ui                          │
├──────────────────────────────────────────────────────────────┤
│  Application                                                 │
│  features/*/application                                      │
│  sale_service · receiving_service · stock_count_service ·    │
│  csv_import_service · item_service · onboarding_service      │
├──────────────────────────────────────────────────────────────┤
│  Core services                                               │
│  auth · session · outbox · stock_batch · cash · vault ·      │
│  counterparty · cash_count · activity · locale/theme         │
├──────────────────────────────────────────────────────────────┤
│  Data access                                                 │
│  Drift tables + generated queries (database.g.dart)          │
├──────────────────────────────────────────────────────────────┤
│  SQLite                                                      │
│  native file (desktop/mobile) · sqlite3.wasm (web)           │
└──────────────────────────────────────────────────────────────┘
```

### Responsibilities

**`app/`** owns the shell: a `go_router` route table, a responsive scaffold that becomes a
sidebar on wide screens, the theme, and the session-aware navigation guards.

**`features/`** is organized by business capability, not by technical layer. Each feature has
its own `presentation/` widgets and, where needed, an `application/` service that coordinates
the transaction. Widgets never talk to the database directly.

**`core/services/`** holds cross-cutting and domain-critical services that several features
share:

| Service               | Responsibility                                                            |
| --------------------- | ------------------------------------------------------------------------- |
| `StockBatchService`   | The only writer of batch quantities: create, FIFO/FEFO consume, restore    |
| `OutboxService`       | Builds audit/sync events inside the caller's transaction                   |
| `AuthService`         | PIN hashing and verification, user creation                               |
| `SessionProvider`     | Current user and role, exposed as a `ChangeNotifier`                      |
| `VaultService`        | Whole-database snapshots, export, restore, pre-upgrade safety snapshots    |
| `CashService`         | Append-only cash ledger; drawer balance and expected cash are derived      |
| `CounterpartyService` | Look-up-or-create for suppliers and customers by normalized name          |

**`core/database/`** contains the Drift table definitions, the generated query layer, seed
data, and the platform-specific connection setup (`native.dart`, `web.dart`).

**`core/utils/`** holds the small, heavily reused primitives: money and quantity formatting,
date formatting, reference-number minting, PIN hashing, and PDF document assembly.

### Data flow

Screens call an application service and await a result. The service opens a single Drift
transaction, performs every write for the operation — document rows, batch consumption,
stock movements, cash rows, outbox events — and commits. On return, screens reload their data.
This is the consistent pattern across receiving, sales, voids, adjustments, counts, cash, and
imports.

Because lists are derived from the database rather than cached in memory, a failed transaction
leaves no partial state to clean up: either the whole operation is visible or none of it is.

---

## Domain model and invariants

The vocabulary is defined once in [`CONTEXT.md`](CONTEXT.md); the reasoning lives in
[`docs/adr/`](docs/adr). The invariants below are the load-bearing rules of the codebase.

**Money and quantities.** All money is stored as integer minor units (Birr × 100); all
quantities are doubles. No floating-point currency ([ADR-0002](docs/adr/0002-money-as-integer-minor-units.md)).

**Identity.** Primary keys are UUIDv7. Human-readable document references are minted per
device and per document type (`SALE-{deviceId}-{sequence}`), so two offline devices never
collide ([ADR-0003](docs/adr/0003-uuidv7-ids-and-per-device-refnos.md)).

**Batches are the cost authority.** Each received batch carries an immutable unit cost and a
remaining quantity. COGS and inventory value are computed from batches, never from the item's
convenience cost price. On-hand is derived as the sum of open batch balances and is never
stored ([ADR-0004](docs/adr/0004-fifo-cost-layers-are-the-cost-authority.md),
[ADR-0010](docs/adr/0010-stock-batches-replace-stock-and-inventory-cost-layer.md)).

**Consumption.** Items without expiry consume FIFO (oldest first). Items with the
`hasExpiryDate` flag consume FEFO (soonest expiry first), with untracked batches last. An
expired batch may still complete a sale, but the screen surfaces a warning naming the item.

**Documents snapshot history.** Sale and receiving line items store the item's name, price,
unit, and cost at the moment of the document. Re-reads of the item record must never rewrite
history.

**Void is compensation, not deletion.** A `SaleItemBatch` ledger records exactly which batch
and how much each sale line consumed. Voiding a sale restores stock to those precise batches,
returns the COGS, and leaves the ledger append-only
([ADR-0005](docs/adr/0005-sale-void-is-compensation-not-deletion.md)).

**Everything material is append-only.** Stock movements, cash transactions, batch consumption,
and outbox events are written once. Balances — on-hand, drawer balance, credit balance — are
derived queries, not mutable columns. That eliminates a whole class of drift bugs.

**Transactions define operations.** A sale, receiving, adjustment, stock count, and cash
reconciliation each commit as one transaction. Negative stock is guarded before commit, and
outbox events are written inside the same transaction as the change they describe.

**Recovery is local too.** The Data Vault stores whole-database snapshots and exports
`.storylite` files. A snapshot is taken automatically before schema migrations, imports, and
restores, so a restore is itself reversible ([ADR-0014](docs/adr/0014-data-vault-is-whole-database-snapshots.md)).

### Key decisions

| ADR  | Decision                                                        |
| ---- | --------------------------------------------------------------- |
| 0001 | Offline-first; no cloud or business network calls in V1          |
| 0002 | Money as integer minor units; quantities as doubles             |
| 0003 | UUIDv7 identifiers and per-device refNos                        |
| 0004 | FIFO cost layers are the cost authority                         |
| 0005 | Sale void is compensation, not deletion                         |
| 0006 | Outbox is written in-transaction and write-only in V1           |
| 0007 | Receiving is the on-the-fly item creation path                  |
| 0008 | Suppliers and customers are name-only parties                   |
| 0009 | Outbox status lifecycle; events are never deleted                |
| 0010 | `StockBatch` replaces `Stock` and `InventoryCostLayer`          |
| 0011 | Cash ledger, credit balance, and informative counts             |
| 0012 | Over-the-air updates via Shorebird                              |
| 0013 | Adopt the standalone `material_ui` package                      |
| 0014 | Data Vault is whole-database snapshots                          |
| 0015 | Import door during onboarding, gated by a PIN challenge         |
| 0016 | Import may renumber the device identity                         |
| 0017 | One-time phone verification at onboarding                       |

---

## Write-path walkthrough

A sale demonstrates the architecture better than any diagram:

1. The cart assembles line items in memory; nothing is written.
2. `SaleService.createSale` opens one Drift transaction.
3. The sale and its line items are inserted with snapshot prices, units, and costs.
4. For each line, `StockBatchService.consumeBatches` selects open batches (FIFO or FEFO),
   decrements `remainingQuantity`, and returns the per-batch cost.
5. Each consumption writes a `SaleItemBatch` ledger row; each line writes a `StockMovement`.
6. The sale's COGS and profit are derived from the ledger rows, not recomputed from item
   prices.
7. Cash settlement writes a `CashTransaction`; a credit sale writes none and instead affects
   the customer's derived balance.
8. An outbox event records the operation, actor, device, and payload.
9. The transaction commits. The screen reloads from the database.
10. A void later replays the ledger in reverse — restoring the exact batches — inside a new
    transaction, and writes its own outbox event.

If any step throws, the transaction rolls back and the database is unchanged.

---

## Platform targets

| Target            | Status            | Notes                                                            |
| ----------------- | ----------------- | ---------------------------------------------------------------- |
| **Windows**       | Primary desktop   | Portable build and NSIS installer produced by CI                  |
| **Android**       | Supported         | Local SQLite via FFI                                              |
| **Web**           | Supported         | Wasm build; requires COOP/COEP for `sqlite3.wasm`                 |
| iOS / macOS / Linux | Scaffolded      | Toolchain targets present; not part of the current release matrix |

The web deployment is served through Netlify (`netlify.toml`), with cross-origin isolation
headers and immutable caching for content-addressed assets.

---

## Getting started

### Prerequisites

- Flutter 3.47.1 (Dart 3.13.1)
- No backend, database server, or Node toolchain

```bash
git clone https://github.com/Abenezer/StoryLite.git
cd StoryLite/storylite
flutter pub get
```

### Build-time configuration

The one-time phone verification in onboarding talks to the catch service. Its
endpoint defaults to the hosted instance; its credential is read from
`CATCH_API_KEY` and is never committed. Pass it as a Dart define when building a
binary that must complete onboarding:

```bash
flutter run --dart-define=CATCH_API_KEY=<key>
```

CI (`.github/workflows/build-windows.yml`) and Netlify inject the value from
their secret stores. Local builds without it still run; only the OTP step will
fail.

### Run

```bash
# Desktop / mobile (choose a connected device)
flutter run

# Chrome with the cross-origin headers SQLite-Wasm needs
flutter run -d chrome --web-port=8080 \
  --web-header=Cross-Origin-Opener-Policy=same-origin \
  --web-header=Cross-Origin-Embedder-Policy=require-corp
```

### Build

```bash
# Web (Wasm) — serve it with the provided helper to get COOP/COEP
flutter build web --release --wasm
python3 tool/serve_web.py 8080

# Windows (from the storylite/ directory)
flutter build windows --release
```

The GitHub Actions workflow `.github/workflows/build-windows.yml` builds both a portable zip
and an NSIS installer on demand.

### Regenerate database code

After editing `lib/core/database/tables.dart`:

```bash
dart run build_runner build
```

The schema is versioned; migrations live with the database definition. Any schema change
requires planning and a vault safety snapshot, so treat it as a deliberate change, not a
routine edit.

### Static analysis

```bash
dart analyze lib/
```

The project bar is zero errors (warnings are tolerated). Run it before every commit.

---

## Testing

```bash
flutter test
```

Tests use a real in-memory SQLite database via
`AppDatabase.forTesting(NativeDatabase.memory())`, seeded per test and torn down after. There
are no mocked repositories: the code under test writes actual rows, runs actual transactions,
and is read back with actual queries.

Coverage is concentrated where the business risk is:

- batch CRUD, FIFO/FEFO consumption, insufficient-stock errors, valuation, and exact void
  restore (`stock_batch_service_test.dart`, `sale_void_ledger_test.dart`);
- sale and receiving widget flows, including on-the-fly item creation and overflow guards;
- cash ledger, counts, credit balances, and statements;
- CSV import, stock counts, migrations, audit trail, and Data Vault restore;
- onboarding, PIN login, role-aware shell, and responsive layouts.

Add or extend a test whenever a business service or the batch layer changes. For manual
verification, build and serve the web target as shown above and exercise the flow in a browser.

---

## Project layout

```
.
├── CONTEXT.md                 # Domain vocabulary — the single source of truth
├── README.md
├── LICENSE                    # Apache-2.0
├── docs/
│   ├── adr/                   # Architecture decision records (0001–0017)
│   └── agents/                # Issue tracking, triage, and domain-doc conventions
├── netlify.toml               # Web deployment (Wasm + COOP/COEP)
└── storylite/                 # Flutter application
    ├── lib/
    │   ├── app/               # Router, responsive shell, theme
    │   ├── core/
    │   │   ├── database/      # Drift tables, generated code, seed, platform IO
    │   │   ├── services/      # Auth, session, outbox, batches, cash, vault
    │   │   ├── models/        # Enumerations and small value types
    │   │   ├── utils/         # Money, quantity, dates, refNos, PDF
    │   │   └── widgets/       # Shared form and layout widgets
    │   ├── features/
    │   │   ├── onboarding/    # First-run wizard, store type, phone verification
    │   │   ├── auth/          # PIN login and user selection
    │   │   ├── dashboard/     # Owner metrics and operator action cards
    │   │   ├── items/         # Catalogue, categories, units, CSV import
    │   │   ├── sales/         # Cart, posting, void, documents
    │   │   ├── receiving/     # Batches, expiry capture, item creation
    │   │   ├── inventory/     # Stock list, batches, adjustments, counts
    │   │   ├── cash/          # Ledger, counts, credit and statements
    │   │   ├── settings/      # Store, users, activity log
    │   │   └── vault/         # Snapshots, backup files, import/restore
    │   └── l10n/              # English and Amharic ARB resources
    ├── test/                  # Service, widget, and migration tests
    ├── tool/                  # Web server, Netlify build, icon and patch scripts
    ├── android/ ios/ linux/ macos/ web/ windows/
    └── pubspec.yaml
```

---

## Documentation

- [`CONTEXT.md`](CONTEXT.md) — the ubiquitous language: items, batches, documents, money,
  parties, vault, and audit.
- [`docs/adr/`](docs/adr) — the decisions and their consequences, short enough to read in one
  sitting.
- [`AGENTS.md`](AGENTS.md) — engineering boundaries, commands, and the rules an agent or new
  contributor must not break.
- [`storylite/pubspec.yaml`](storylite/pubspec.yaml) — the exact dependency set.

---

## Status and scope

StoryLite is in active V1 development (schema version 11). It is intentionally single-store,
single-database, and offline. Cloud sync, multi-store tenancy, and a server-side API are out of
scope for V1; the outbox and per-device identity exist to make them additive later rather than
a rewrite.

Released under the [Apache License 2.0](LICENSE).
