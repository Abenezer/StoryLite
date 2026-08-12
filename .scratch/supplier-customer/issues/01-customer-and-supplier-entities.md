# Supplier and Customer entities for V1

**Status:** needs-triage
**Type:** feature

Supplier (for receiving) and Customer (for sales) were meant to be part of V1 but were cut.
Today the supplier is folded into a `"Supplier: <name>"` line inside `Receiving.notes`
(`receiving_service.dart:54-60`) and sales have no customer at all.

## Requirements (design resolved in grilling)

- Two new tables: **Supplier** (receiving) and **Customer** (sales) — separate tables, not a
  shared Party table. V1 scope is **name only**.
- Nullable FK columns: `Receiving.supplierId`, `Sale.customerId`. Optional — auto-create fires
  only when a name is typed; legacy rows stay null.
- Look-up-or-create in the business service, inside the same transaction: `receiveItems` /
  `createSale` take a name, resolve-or-create, then write the FK. The UI only does read-only
  autocomplete lookups. No standalone management screens in V1.
- Match = trimmed, case-insensitive exact; no DB unique constraint in V1.
- Migration (schemaVersion 4): add tables + columns, backfill — parse existing
  `Supplier: <name>` notes lines into Supplier records, link them, strip the line from notes.
- Terminology: **Supplier** (receiving), **Customer** (sales) — entered into `CONTEXT.md`.

## Comments

_Recorded and design-resolved during docs-formalization grilling (StoryLite)._
