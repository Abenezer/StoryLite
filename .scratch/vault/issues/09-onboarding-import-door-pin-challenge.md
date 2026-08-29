# 09 — Onboarding door for Import: file picker + PIN challenge

**What to build:** the device-transfer path needs a door before any users exist. On the
onboarding screen, beside the wizard, offer **"Open backup file"**. Choosing it **fully
discards the wizard** — the import path is a fork, not a parallel flow, so none of the
wizard's fields (store name, owner, PIN, provisional device id) survive. Picking a
`.storylite` file runs the Import path (per ticket 07), preceded by a **PIN challenge**:
the owner PIN is verified against the incoming file's own user table, read-only, before
any side effect. A successful import auto-completes onboarding (the `onboardingComplete`
flag lives inside the adopted database — `onboarding_service.dart`) and lands on the
login screen; a refusal (wrong PIN, invalid file, schema mismatch) changes nothing and
returns to the wizard. The vault door keeps its session gating — no challenge there.

**Blocked by:** 07.

**Status:** ready-for-agent

- [ ] Onboarding screen gains an "Open backup file" path beside the wizard fields
      (file picker; works wherever the platform's picker does — web installs get their
      one vault entry here)
- [ ] PIN challenge: read the incoming file read-only, fetch its owner user (exactly one
      per database — onboarding creates it, user management only creates operators) and
      verify the entered PIN against the file's stored hash, before any side effect
- [ ] Confirmation step showing the incoming store name and user count before adopting
- [ ] Refusal paths leave the blank install untouched and return to the wizard (wrong
      PIN, corrupt file, schema mismatch)
- [ ] Successful import auto-completes onboarding and lands on the login screen with the
      imported store live, and the imported file present in Version History as a manual
      snapshot
- [ ] Tests: wrong PIN refused with zero side effects; right PIN imports; refusal
      returns to the wizard (service + widget, GoRouter/provider harness per
      `create_sale_test.dart`)
## Comments

Implemented with ADR-0015/0016: `VaultService.inspectImport`, `verifyImportOwnerPin`, and the `newDeviceId` renumber in `importAndRestore`; the shared `runImportBackupFlow` (onboarding door = `requireOwnerPin: true`, vault door = false) and `showDeviceIdentityDialog`. Covered by `vault_import_test.dart`, `onboarding_import_test.dart`, `device_identity_dialog_test.dart`. Full suite green, `dart analyze lib/` zero errors.
