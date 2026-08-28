# 04 — Restore: Backup Details + swap-with-safety

**What to build:** the heart of the vault: tapping a Version History entry opens
**Backup Details** (business, created, device, app version, schema, note) with a
**Restore** action. Restoring confirms ("current data will be replaced; a safety
snapshot of the current state will be created automatically"), then swaps the active
database for the snapshot: safety snapshot → clean database close with WAL checkpoint
and `-wal`/`-shm` removal → file swap → reopen → reset all in-memory state → land on
the login screen. No process restart. The app adopts the snapshot's store, users/PINs,
device identity, refNo sequences, and audit trail wholesale.

**Blocked by:** 03.

**Status:** ready-for-agent

- [ ] Backup Details shows the snapshot's stamp fields; Restore requires the confirm
      dialog
- [ ] Restoring captures a safety snapshot ("Auto Snapshot — Before Restore") first, so
      the restore itself is undoable
- [ ] After restore the database is the snapshot's content; the old database's stale
      WAL/SHM state cannot resurrect it
- [ ] Identity adoption: the next minted refNo continues the snapshot's per-device
      sequence (unit test)
- [ ] A session whose user no longer exists lands on the login screen (widget test)
