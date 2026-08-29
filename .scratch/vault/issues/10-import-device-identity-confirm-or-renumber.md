# 10 — Import: confirm-or-renumber the device identity

**What to build:** a store's data can move to a second device that keeps trading; the
data sets never sync but refNos must stay unique in the wild. Before adopting an import
at **either door**, the owner confirms the incoming device identity or renumbers it. A
renumber sets `settings.deviceId` to the new id, seeds `DeviceSequence` rows for it at 0
(next ref mints `{prefix}-{newId}-1`), and leaves the old id's rows and every minted ref
in history untouched. Validation is the simplest sufficient check: the new id must not
appear in the incoming data's `DeviceSequence` table — the dialog suggests `max + 1` and
refuses a taken id. Restore never renumbers (wholesale adoption, ADR-0016).

**Blocked by:** 07, 09.

**Status:** ready-for-agent

- [ ] Import device-id dialog at both doors: shows the incoming id (default — the wizard
      is discarded, so there is nothing else to prefill from), suggests `max + 1`,
      accepts a renumber, copy states "Documents will be numbered {id}-… from 1; history
      keeps the old id"
- [ ] Renumber validation: new id must be absent from the incoming data's
      `DeviceSequence` rows; taken id refused
- [ ] Renumber application before adoption: `settings.deviceId` = new id, fresh
      `DeviceSequence` rows at 0, old rows untouched
- [ ] Post-adoption mint check: first new ref is `{prefix}-{newId}-1`; history refs
      unchanged
- [ ] Restore path unchanged — no renumber dialog
- [ ] Tests: renumbered import mints from 1 under the new id; old `DeviceSequence` rows
      untouched; taken id refused; `max + 1` suggestion (extend `vault_service_test.dart`)
## Comments

Implemented with ADR-0016: renumber dialog at both doors, `max + 1` suggestion, `device_sequence`-absence validation, renumber applied before capture (`_renumberDeviceIdentity`). Covered by `vault_import_test.dart`, `device_identity_dialog_test.dart`. Full suite green.
