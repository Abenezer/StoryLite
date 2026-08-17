# Desktop shell, item import, and receiving terminology

One spec covering four coupled changes: the desktop shell (rail sidebar, shortcuts, back
button), item description, CSV item import, and the receiving/receipt terminology sweep.
They share a schema bump (v9) and the app shell, so they ship together.

## Decisions

- **Item description**: nullable free text on `Item`, no length cap, multiline field in the
  item form. Shown on the item form and item list subtitle; searchable. Never carried onto
  line items. _Glossary:_ captured in CONTEXT.md as "Item description".
- **CSV import**: `.csv` only. Template columns: Name*, Category, Unit*, Description, Cost
  Price (ETB)*, Selling Price (ETB)*, Low Stock Threshold, Track Expiry (yes/no), Initial
  Stock Quantity, Allow Price Override (blank → false). Prices in ETB major units (25.50),
  quantities plain numbers. **Upsert by normalized name** (lowercase + strip all spaces;
  "Coca Cola" ≡ "CocaCola" — spacing difference is a typo). Category/unit matched the same
  way, auto-created when missing. Inactive items: update fields, leave `isActive` untouched.
  Dry-run preview (X create / Y update / Z errors, row numbers), then one all-or-nothing
  transaction. Outbox: one `item_created`/`item_updated` event per item, in-transaction
  (ADR-0006). All platforms; template download reuses the `shareOrSavePdf` mechanism.
- **Desktop sidebar**: `NavigationRail` at ≥1024px, drawer below. Default expanded,
  collapse to icon-only; preference persisted in `Settings` (`sidebar_collapsed`, per
  device). Compact rail header (store icon, app name, role); logout icon pinned bottom.
  Keep AppBar (title + actions) on wide screens, drop only the hamburger.
- **Sidebar shortcuts**: New Sale / New Receiving cards above the nav items; counts only
  (today's sale/receiving counts via `ActivitySummaryService` today range). Collapsed →
  two icon buttons with tooltips.
- **Back button**: pops one level where possible; "Home" icon on rail-reached sections.
  Dashboard-and-below only (login/onboarding excluded).
- **receiving/receipt rename (full sweep)**: DB column `Receiving.receiptDate` →
  `receivingDate`; routes `/receipts`→`/receiving` (stub deleted); files
  `receipt_list.dart`/`receipt_detail.dart` → `receiving_*`; l10n keys + Amharic; "Post
  Receipt"/"Receipt Date" strings; dashboard `'…receipts'` hardcode. "Cash receipt" and
  the sale invoice PDF stay.
- **Migration**: v9, destructive `from < 9` wipe (consistent with existing pre-release
  stance). Migration test updated.

## Out of scope

- CSV export of items.
- `.xlsx` support.
- Description on line items or on-the-fly receiving dialog.
- Revenue/profit in the sidebar shortcuts (counts only).
- Persisting rail width.

## Traceability

- Ticket `01` — schema v9 (add `description`, rename `receiptDate`) — blocks `02`, `03`,
  `04`.
- Ticket `02` — item description UI — depends on `01`.
- Ticket `03` — receiving/receipt terminology sweep — depends on `01`.
- Ticket `04` — CSV import — depends on `01` and `02`.
- Ticket `05` — desktop rail shell — foundational UI, no schema dependency.
- Ticket `06` — sidebar shortcuts — depends on `05`.
- Ticket `07` — back button / Home icon — depends on `05`.

## Verified facts

- Schema is v8; `onUpgrade` wipes everything for `from < 8` (database.dart:47, 55-71).
- `Receiving.receiptDate` nullable (tables.dart:118); `/receiving` is a stub
  (router.dart:206-217), real history at `/receipts` (router.dart:218-242).
- No responsive logic exists; `ScaffoldWithSidebar` drawer is unconditional
  (app_scaffold.dart:32).
- `Settings` is a key-value table (tables.dart:54-60).
- `ActivitySummaryService.getSummary` computes today's counts via `DashboardPeriod`.
- No CSV/Excel/file-picker deps in `pubspec.yaml`.