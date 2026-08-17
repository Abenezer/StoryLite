# 01 — Schema v9: Item.description + Receiving.receiptDate rename

**What to build:** Bump the schema to v9. Add `description` (nullable text) to the `Item`
table and rename `Receiving.receiptDate` → `receivingDate`. Keep the destructive migration
stance: `onUpgrade` wipes all tables and recreates for any `from < 9` (matches the existing
pre-release behavior at database.dart:55-71 — the user explicitly chose wipe over an
additive ALTER for this bump). Regenerate drift code and update the migration test.

**Blocked by:** None — can start immediately

**Status:** ready-for-agent

- [ ] `Item.description` nullable text column in tables.dart
- [ ] `Receiving.receiptDate` renamed to `receivingDate` in tables.dart
- [ ] `schemaVersion` → 9 and `onUpgrade` wipes for `from < 9`
- [ ] `dart run build_runner build` regenerates database.g.dart
- [ ] All `receiptDate` usages compile against the renamed column (receive_items.dart, receipt_list.dart, receiving_service.dart)
- [ ] Migration test updated to expect the v9 wipe

**Blocking:** 02, 03, 04