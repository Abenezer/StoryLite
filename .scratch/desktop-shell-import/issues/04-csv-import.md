# 04 — CSV item import with template

**What to build:** Import items from a `.csv` file with a downloadable template, on the
items list screen. This is the largest ticket — split into two commits if helpful: the
template download, then the import pipeline.

**Template & parsing.** Two AppBar actions on the item list: Download Template
(`file_download`) and Import (`upload_file`). Template columns (header row):
`Name*, Category, Unit*, Description, Cost Price (ETB)*, Selling Price (ETB)*, Low Stock
Threshold, Track Expiry (yes/no), Initial Stock Quantity, Allow Price Override` — blank
`Allow Price Override` → `false`. Prices parsed as ETB major units (25.50 → 2550 minor),
quantities as doubles, `Track Expiry` as `yes`/`no`/empty (empty → false). Template
download reuses the `shareOrSavePdf` save/share pattern (web download via browser, mobile
via share).

**Matching.** Upsert by **normalized name** — lowercase + strip all spaces (so "Coca Cola"
and "CocaCola" are the same item). Category and unit matched the same normalized way and
auto-created when missing. Inactive items: update fields, leave `isActive` untouched.

**Flow.** Parse → dry-run preview screen (X create / Y update / Z errors, each error listed
with its row number and reason) → confirm → one all-or-nothing transaction. On commit,
write one `item_created`/`item_updated` outbox event per item, inside the transaction
(ADR-0006). Initial Stock Quantity > 0 opens a stock batch via the existing
`StockService.adjustStock` path.

**Blocked by:** 01, 02

**Status:** ready-for-agent

- [ ] `csv` + `file_picker` deps added (`flutter pub add`)
- [ ] Download Template produces a header-row CSV and shares/saves it
- [ ] Import picks a `.csv`, parses, and shows a preview screen with per-row create/update/error breakdown
- [ ] Confirm commits in one transaction with per-item outbox events; batch opened for positive initial stock
- [ ] Rows with blank Name/Unit or unparseable money fail validation with a row number
- [ ] Template + import work on web and desktop (and mobile if testable)
- [ ] Test file: import happy path (create + update + auto-created category/unit), error reporting, no partial commit on a failing row