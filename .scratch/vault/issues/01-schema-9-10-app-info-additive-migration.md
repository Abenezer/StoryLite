# 01 — Schema 9→10: `app_info` stamp table + additive migration

**What to build:** the foundation that makes every snapshot self-describing: a new
single-row `app_info` stamp table (store name, device id, app version, schema version,
captured at, note) in the drift schema, with the schema version bumped 9 → 10 as an
**additive** migration — the first non-wipe migration, existing data must survive. This
is the AGENTS.md "ask first" item, already approved during grilling (see
`.scratch/vault/spec.md`).

**Blocked by:** None — can start immediately.

**Status:** ready-for-agent

- [ ] AppDatabase opens at schema version 10; a seeded v9 database upgrades preserving
      all existing data (new migration test case)
- [ ] `app_info` table exists after migration and on fresh installs
- [ ] Drift code regenerated (`build_runner`); `dart analyze lib/` clean
