# Data Vault — whole-database snapshots for rollback, recovery, and device transfer

**Status:** ready-for-agent
**Type:** feature

## Problem Statement

StoryLite is offline-first with no cloud (ADR-0001): the SQLite database is the only
copy of the store's data. A bad CSV item import, an operator's mistake, a botched
update, or a dead laptop means permanent loss, and moving to a new device means
starting over with onboarding. There is no way to roll the store back to a known-good
state, and no way to carry its data between devices.

## Solution

The **Data Vault**: every snapshot is a complete copy of the SQLite database, saved as a
self-describing `.storylite` file in a vault directory *outside* the database. No ZIP,
no `metadata.json`, no custom serialization — a snapshot file *is* a database.

The owner creates **manual snapshots** (optional note); the app creates **auto
snapshots** before risky operations (database migration, restore, import, CSV item
import). **Version History** lists the vault. **Restore** replaces the active database
with a selected snapshot — after automatically taking a **safety snapshot** of the
current state, so every restore can itself be undone. **Import** brings a backup file in
from outside the vault — the device-transfer path (export on one device, send via
Telegram/WhatsApp/Email/USB/Drive, import on another). Import opens at **two doors**: the
vault screen (owner session) and the onboarding screen (no session yet — gated by a
**PIN challenge** against the incoming file's owner). Import also offers
confirm-or-renumber of the incoming device identity, so a store can move to a second
device that keeps trading without colliding refNos.

All decisions below were settled in a grilling session with the owner and are reflected
in `CONTEXT.md` (Data vault section), ADR-0014, ADR-0015 (onboarding door + PIN
challenge), and ADR-0016 (Import may renumber the device identity; Restore may not).

## User Stories

1. As an owner, I want to create a backup with an optional note ("Before Stock Count"),
   so that I can roll back to it later.
2. As an owner, I want a version history of all snapshots with date, note, device, and
   app version, so that I can pick the right one.
3. As an owner, I want the app to snapshot automatically before risky operations, so
   that mistakes are always recoverable.
4. As an owner, I want restoring to first snapshot the current state, so that a restore
   is never a one-way door.
5. As an owner, I want to export a snapshot as a `.storylite` file and share it, so that
   I can move my store to a new device.
6. As an owner, I want to import a `.storylite` file and continue where the other device
   left off, so that transfer just works.
7. As an owner, I want incompatible imports and restores refused with a clear message,
   so that I never corrupt my store.
8. As an owner, I want old auto snapshots evicted (keep 20) while manual ones are kept
   forever, so that the vault stays useful without me babysitting it.
9. As an owner, I want the Data Vault to be owner-only, so that an operator cannot wipe
   the audit trail or swap the user list.
10. As an owner, I want to delete a snapshot myself, so that the vault doesn't grow
    unbounded.
11. As an owner, I want to see the vault's total size, so that I can prune when it
    grows.
12. As an owner, I want a restore to require a fresh login, so that session state never
    outlives the database it came from.
13. As someone setting up a fresh install from an existing backup, I want to open the
    `.storylite` file during onboarding and prove the owner PIN, so that I move my store
    without recreating the store and users.
14. As an owner, I want to confirm or renumber the device identity when importing, so
    that a second device can keep trading without refNo collisions.
15. As an owner importing to a second live device, I want the new identity to mint refs
    afresh from sequence 1 while history keeps the old identity, so that refs stay unique
    in the wild even though the data sets never sync.

## Implementation Decisions

### Core principle

- A backup file is a full SQLite database copy with the `.storylite` extension. No ZIP,
  no JSON sidecar, no custom serialization. Snapshot metadata lives in an `app_info`
  stamp table *inside* the copy, so files are self-describing.

### One concept: Snapshot

- **Snapshot** = a point-in-time full-DB copy held in the vault; kind is `manual` or
  `auto`. **Backup file** = the exported transport form of a snapshot. Terms pinned in
  `CONTEXT.md` under **Data vault**.

### Vault layout

- Vault = a `vault/` directory under the app documents directory (native). One
  `.storylite` file per snapshot. Version History is derived by listing the directory
  and reading each file's `app_info` stamp. **No index table anywhere** — an index
  inside the DB would be erased by the restore it indexes.

### `app_info` stamp (schema 9 → 10)

- New single-row Drift table written immediately before every capture: `store_name`,
  `device_id`, `app_version`, `schema_version`, `captured_at`, `note`.
  `schema_version` mirrors drift's `PRAGMA user_version`. In the live DB the stamp is
  residue/provenance of the last capture or restore — never read for business logic.
- Schema bump **9 → 10, additive** (`m.createAll()` creates the missing table — no
  wipe). This is the first non-wipe migration; `migration_test.dart` gains a 9→10 case
  asserting data survives. This is the AGENTS.md "ask first" item — approved during
  grilling. Requires `dart run build_runner build`.

### File naming

- `{storeSlug}-{yyyyMMdd-HHmmss}[-2|-3…].storylite`, slug of `Store.name`; the numeric
  suffix is added only on collision. An imported file is re-named at its capture time,
  so an incoming name never collides with vault contents. Filenames are cosmetic —
  history renders the stamps, not the names.

### Capture and export

- **Create Backup** = write the `app_info` stamp in the live DB → capture a consistent
  copy into the vault (sqlite3 `VACUUM INTO`, or checkpoint + copy) with the optional
  note; kind `manual`.
- **Export** = share/save the snapshot's file out of the vault via `file_picker` /
  share, following the existing `shareOrSavePdf` precedent. Device transfer =
  Create → Export → Import.

### Auto-snapshot triggers

- **Before database migration** — at startup, before drift opens the DB: read
  `PRAGMA user_version` with a raw sqlite3 connection; if older than the current schema
  version, snapshot "Auto Snapshot — Before Update". With Shorebird OTA (ADR-0012)
  there is no pre-upgrade code hook, so this *is* the app-upgrade protection.
- **Before restore** and **before import** — the safety snapshot.
- **Before CSV item import** (glossary term) — the operation is atomic; the snapshot
  buys after-the-fact undo.
- Dropped from the original design: "before app upgrade" (not hookable) and "before
  stock count" (informative, one transaction).

### Compatibility and import validation

- **Exact schema match required**: newer backup → "created by a newer version of
  StoryLite — update the app first"; older backup → "created by an older version —
  cannot be opened here". No auto-migration: the historical `<9` migration path is a
  full wipe and would destroy an older snapshot.
- Import validation runs the full gate against a temporary copy **before any side
  effect**: (1) SQLite magic header, (2) opens cleanly, (3) StoryLite shape (`app_info`
  and `Store` present), (4) schema version equals the running app's. Failure changes
  nothing — no safety snapshot, no vault write, no DB touch.
- **PIN challenge (onboarding door only)**: where no session can exist, possession of the
  file alone is not the credential. Before adoption the owner PIN is verified against the
  incoming file's own user table (the file has exactly one owner by construction —
  onboarding creates it, user management only creates operators), read-only, before any
  side effect. It is a gate, not a login: a successful import still lands on the login
  screen. The vault door needs no challenge — it already requires an owner session.
- **Renumber validation (both doors)**: if the owner renumbers the incoming device
  identity, the new id must not appear in the incoming data's per-device sequence table
  (the one authority on every device that ever minted a ref). Simplest sufficient check:
  the dialog suggests `max(id) + 1` and refuses a taken id. A device that never minted a
  ref cannot collide, so no deeper scan is needed.

### Restore and import mechanics

- Shared primitive `restoreFrom(snapshotFile)`: safety snapshot of the current state
  ("Auto Snapshot — Before Restore") → close drift cleanly (WAL checkpoint; remove
  `-wal`/`-shm` — stale pages would resurrect the old database) → copy the snapshot
  over `storylite.sqlite` → reopen → reset all in-memory state (session, providers) →
  land on the login screen. **No process restart** — Flutter cannot reliably restart
  itself on Android/desktop; "restart" means reopen + state reset.
- **Import** = validate temp copy → safety snapshot → capture the imported file into
  the vault as a manual snapshot (note "Imported from <filename>") → `restoreFrom` it.
  One code path for both flows. On the onboarding door the PIN challenge precedes this;
  at both doors a confirm-or-renumber step precedes adoption.
- **Adoption — Restore**: the restored DB brings its store name, users/PINs,
  `settings.deviceId`, `DeviceSequence` counters, and audit trail wholesale — the device
  becomes the snapshot's device. Accepted consequences: refNos continue from the
  snapshot's sequences; the previous session's user may not exist → forced login; the
  audit trail rewinds (restore is the one thing that can — see `CONTEXT.md`, Audit log).
- **Adoption — Import identity renumber**: the owner confirms the incoming identity or
  renumbers it. Renumber = set `settings.deviceId` to the new id, seed `DeviceSequence`
  rows for the new id at 0 (next ref mints `{prefix}-{newId}-1`), and leave the old id's
  rows and every minted ref in history untouched. Restore never renumbers — it is
  rollback on the same machine.

### Retention and size

- Keep the **20 most recent `auto` snapshots** (oldest `captured_at` evicted; safety
  snapshots count as auto). Manual snapshots are never auto-deleted but are
  owner-deletable; Delete is available on any snapshot. No other caps — Version History
  shows the total vault size so the owner can prune.

### Access and audit

- The Data Vault menu is **owner-only**. The onboarding door is the one pre-session
  exception: its gate is the PIN challenge, not a session (ADR-0015).
- **No outbox events** from any vault operation — the vault operates below the business
  domain (ADR-0014).

### UI

- Drawer section **Data Vault** (owner-gated): Create Backup, Version History, Import
  Backup.
- **Onboarding door**: on the onboarding screen, a "Open backup file" path beside the
  wizard. Choosing it fully discards the wizard — the import path is a fork, not a
  parallel flow, so none of the wizard's fields survive. Picking a file → PIN challenge
  (owner PIN against the file) → confirmation showing the incoming store name, user
  count, and device id → confirm-or-renumber the device id → import. On success the app
  lands on the login screen with the imported store live (onboarding auto-completes —
  the `onboardingComplete` flag lives inside the adopted database). On refusal the wizard
  continues untouched.
- **Version History**: chronological entries (date, note, device, app version) with a
  total-vault-size header.
- **Backup Details**: business, created, device, app version, schema, note; actions
  Restore / Export / Delete. Restore confirms: "Current data will be replaced. A safety
  snapshot of the current state will be created automatically."
- **Import device id dialog** (both doors): shows the incoming id with `max + 1`
  suggested, accepts a renumber validated against the incoming `DeviceSequence`, and
  states plainly: "Documents will be numbered {id}-… from 1; history keeps the old id."
- **Native only** (Android + Windows) in V1; the web build hides the Data Vault menu.
  The onboarding door shares the vault's native-only, file-path-based flow in V1 (on
  web it reports "Importing is not available here" and leaves the wizard untouched).

### Services

- **`VaultService`** (new): owns all vault file IO — capture (stamp + consistent copy),
  list, delete, retention sweep, export path, import validation, `restoreFrom`. UI
  never touches vault paths or raw DB files. It also owns the two onboarding-door
  additions: reading the incoming file's owner + PIN hash for the challenge (read-only),
  and applying a renumber before adoption (device id + fresh `DeviceSequence` rows).

## Testing Decisions

- **`vault_service_test.dart`** (primary seam; real files via temp directories —
  in-memory DB can't exercise the file layer): capture stamps `app_info` correctly and
  produces a consistent copy; list ordering; retention eviction (20 cap, oldest auto
  first, manual untouched); delete; filename collision suffix; restore swap with WAL
  cleanup; import validation matrix (corrupt bytes, foreign SQLite without `app_info`,
  older schema, newer schema, valid) asserting zero side effects on failure; refNo
  continuity — after restoring a snapshot, the next minted refNo continues the
  snapshot's `DeviceSequence`. **New**: PIN challenge — wrong PIN refused with zero side
  effects, right PIN passes; renumber — adopted id mints `{prefix}-{newId}-1`, old id's
  rows untouched, taken id refused, `max + 1` suggestion.
- **`migration_test.dart`**: 9→10 additive case — existing data survives (first
  non-wipe migration).
- **Widget tests** (GoRouter + provider harness, per `create_sale_test.dart`): vault
  screens behind the owner gate; restore confirm dialog; forced login after restore;
  onboarding door — file picked, PIN challenged, import lands on login; refusal returns
  to the wizard.
- Prior art: `stock_batch_service_test.dart`, `migration_test.dart`,
  `create_sale_test.dart`.

## Out of Scope

- Cloud sync, user accounts, sync server, real-time multi-device updates, conflict
  resolution, data merging — unchanged from the original design (ADR-0001). The vault's
  rollback/recovery/transfer value stands on its own if sync arrives later.
- Web platform vault UI (hidden in V1).
- Encrypted backups; per-table selective restore; scheduled/timed backups; automatic
  upload to Telegram/Drive.
- Partial or filtered restore ("restore stock only").

## Further Notes

- Terms are already pinned in `CONTEXT.md` under **Data vault** (snapshot, manual/auto/
  safety snapshot, backup file, export, import, restore, PIN challenge); the **Audit
  log** entry names restore as the one thing that can rewind the trail.
- ADR-0014 records the architecture decision and its rejected alternatives; ADR-0015
  the onboarding door + PIN challenge; ADR-0016 the Import device-identity renumber.
- Requires `dart run build_runner build` after the schema change and clean
  `dart analyze lib/` per repo conventions.
