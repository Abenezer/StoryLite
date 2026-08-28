# 02 — VaultService: capture a snapshot, list the vault

**What to build:** the service seam for the Data Vault, verified entirely by tests
against real files in temp directories. Capture stamps `app_info` in the live database,
then copies the database consistently into the vault as a **snapshot** (a full SQLite
copy, `.storylite` extension). Listing reads the vault directory and returns each
snapshot's stamp plus the total vault size. No UI yet.

**Blocked by:** 01.

**Status:** ready-for-agent

- [ ] Capture produces a consistent, openable full-database copy in the vault whose
      stamp reflects capture time, note, device, app version, and schema version
- [ ] Snapshot naming is `{storeSlug}-{yyyyMMdd-HHmmss}[-n].storylite`; same-second
      collisions get a `-2`/`-3` suffix
- [ ] Listing returns snapshots in chronological order with their stamps and the total
      vault size
- [ ] Retention, delete, restore, and import are explicitly out of this ticket
