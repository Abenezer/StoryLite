# 01 — Schema: Owner phone + Store type columns

**What to build:** The database gains two nullable columns — `User.phone` (the owner's verified phone, normalized E.164; only the owner is ever populated) and `Store.storeType` (a stable store-type code; null for imported/restored stores). The drift schema version bumps v6→v7 with an additive migration (both columns nullable, no data rewrite), generated code is regenerated, and the migration test covers the new version. Nothing user-visible yet.

**Blocked by:** None — can start immediately.

**Status:** done

- [ ] `User.phone` (TEXT, nullable) and `Store.storeType` (TEXT, nullable) in `tables.dart`
- [ ] Drift schema version v6→v7 with an additive migration
- [ ] `dart run build_runner build` regenerates cleanly
- [ ] Migration test: a v6 database upgrades to v7 with no data loss and both columns null