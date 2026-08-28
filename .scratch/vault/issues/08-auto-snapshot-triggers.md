# 08 — Auto snapshot triggers (pre-migration, pre-CSV item import)

**What to build:** automatic protection before risky operations, independent of the UI
tickets. At startup — before drift opens the database — a raw `user_version` read
detects an older schema and captures "Auto Snapshot — Before Update" (with Shorebird
OTA there is no pre-upgrade hook; this is the upgrade protection). CSV item import is
preceded by an auto snapshot as well. Both are kind `auto`, so they count toward the
20-cap.

**Blocked by:** 02.

**Status:** ready-for-agent

- [ ] Opening an older-schema database at startup captures "Auto Snapshot — Before
      Update" before any migration runs (test with a simulated older-schema file)
- [ ] A matching-schema startup captures nothing
- [ ] CSV item import is preceded by an auto snapshot
- [ ] The new files land in Version History once the UI exists (no UI in this ticket)
