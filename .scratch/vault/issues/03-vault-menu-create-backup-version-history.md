# 03 — Data Vault menu + Create Backup + Version History

**What to build:** the first demoable slice: an owner-gated **Data Vault** section in
the drawer. Create Backup prompts for an optional note and captures a **manual
snapshot**; **Version History** lists the vault chronologically — date, note, device,
app version per entry — with a total-vault-size header and an empty state. Hidden on
the web build (native-only in V1).

**Blocked by:** 01, 02.

**Status:** ready-for-agent

- [ ] Owner sees Data Vault in the drawer; an operator does not; the web build hides it
- [ ] Create Backup with an optional note produces a manual snapshot that immediately
      appears in Version History (reload-on-return per repo convention)
- [ ] Version History shows date, note, device, and app version for each snapshot plus
      the total vault size; empty state when the vault is empty
- [ ] Widget tests cover the owner gate and the create-backup flow (GoRouter + provider
      harness)
