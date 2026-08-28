# 07 — Import: validation gate + device transfer

**What to build:** the in-half of device transfer: **Import Backup** accepts a
`.storylite` file and, only after a **zero-side-effects validation gate run against a
temporary copy**, captures it into the vault as a manual snapshot ("Imported from
<filename>") and restores from it — one code path with restore. On failure nothing
changes: no safety snapshot, no vault write, no database touch.

**Blocked by:** 04.

**Status:** ready-for-agent

- [ ] Validation gate, in order: SQLite magic header → opens cleanly → StoryLite shape
      (`app_info` + `Store` present) → schema version exactly matches the running app
- [ ] Newer-schema files are refused with "update the app first"; older-schema files
      with "created by an older version — cannot be opened here"
- [ ] Test matrix asserts zero side effects on failure: corrupt bytes, foreign SQLite
      file without the StoryLite shape, older schema, newer schema
- [ ] A valid import ends on the login screen with the imported store's data live and
      the imported file present in Version History as a manual snapshot
