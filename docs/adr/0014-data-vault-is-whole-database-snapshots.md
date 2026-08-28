# Data Vault is whole-database snapshots

To give owners rollback, disaster recovery, and device transfer without cloud sync
(ADR-0001), the Data Vault stores every snapshot as a complete copy of the SQLite
database — a self-describing `.storylite` file in a vault directory outside the live
database — and restore replaces the active database wholesale (after an automatic safety
snapshot), adopting the snapshot's store, users, device identity, and audit trail.
Chosen over per-table export or custom serialization because the whole-DB copy is
trivially correct — every table, index, and ledger row comes along, with no mapping code
to drift from the schema.

## Considered Options

- **Per-table export (JSON/CSV) + re-import** — needs custom serialization per table,
  drifts out of sync with the schema, and cannot faithfully carry sequence state and the
  audit trail.
- **Snapshot index table inside the database** — a restore erases the index, so the undo
  loses its undo; the vault must live outside the DB.
- **Copying only "business" tables** — breaks the identity model (users, device
  sequences, audit trail) that makes restore seamless.

## Consequences

- Restore is a storage-layer act below the business domain: it writes no outbox events
  and rewinds the audit trail wholesale — the one thing that can.
- Restore/import adopt the snapshot's device identity and users; the app forces a fresh
  login afterwards.
- Schema compatibility is exact-match: older snapshots are refused (the historical
  migration path is a full wipe and would destroy them), newer ones require an app
  update.
