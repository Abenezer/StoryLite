# StoryLite

Offline-first store management app for small retail businesses. Flutter + Drift + SQLite. No
backend, no cloud sync in V1.

## Tech Stack

- Flutter 3.44.9, Dart 3.12.2
- drift 2.31.0, drift_flutter 0.2.8, sqlite3_flutter_libs 0.5.42
- go_router 14.8.1, provider 6.1.5, uuid 4.6.0

## Commands

- Analyze: `dart analyze lib/`
- Regenerate drift code: `dart run build_runner build`
- Build web: `flutter build web --no-pub`
- Serve web: `python3 -m http.server 8080 -d build/web`
- Build + serve: `flutter build web --no-pub && (pkill -f "python3.*8080" || true) && sleep 1 && python3 -m http.server 8080 -d build/web`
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
    ├── products/       — CRUD, categories, units, expiry dates, active/inactive filter
    ├── sales/          — Create sale (transactional), void sale (compensating movements)
    ├── receiving/      — Receive items, on-the-fly product creation
    ├── inventory/      — Stock list, stock adjustment (transactional)
    └── settings/       — Store info, user management (owner-only)
```

## Domain Rules

- All monetary values are `int` (ETB × 100 santim). Display via `formatEtb()`.
- All PKs are UUIDv7 (text). Human display IDs use refNo: `SALE-{deviceId}-{sequence}`.
- Stock quantity changes ONLY through transactional business operations (receiving, sales,
  voids, adjustments). UI code must never mutate Stock directly.
- SaleItem snapshots historical price/unit data at sale time. Never re-read Product for pricing.
- Receiving creates products on-the-fly: `sellingPrice` defaults to 0, owner sets later.
- Negative stock is prevented before transaction commit.
- Sale void: marks original sale as voided, creates compensating StockMovement rows with
  type=sale_void, restores stock. No new refNo consumed.
- Outbox events are created inside the same transaction as the operation.

## Testing

- No test suite yet. To run the app for manual testing, use the Build + serve command above
  and open `http://localhost:8080`.

## Boundaries

**Always do:**
- Use `dart analyze lib/` before committing — must have zero errors (warnings OK).
- Regenerate drift code (`dart run build_runner build`) after changing tables.dart.
- Use `await context.push()` and reload data on return for list screens.

**Never do:**
- Re-read Product prices when computing SaleItem values — use historical snapshots.
- Mutate Stock.quantityOnHand outside a business service transaction.
- Use npm, yarn, or pip — this is a pure Flutter/Dart project managed by `flutter pub`.
- Introduce cloud sync, backend, or network calls in V1.

**Ask first:**
- Adding new tables or columns — requires build_runner regeneration and migration planning.
- Changing the Drift schema version.
