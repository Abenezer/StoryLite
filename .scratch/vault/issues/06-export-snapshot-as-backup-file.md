# 06 — Export a snapshot as a `.storylite` backup file

**What to build:** the out-half of device transfer: an **Export** action on Backup
Details that writes/shares the snapshot's file out of the vault as a backup file,
following the existing share-or-save precedent used for PDF documents.

**Blocked by:** 04.

**Status:** ready-for-agent

- [ ] Export saves/shares the snapshot's `.storylite` file with its vault filename
- [ ] The exported file's content matches the vault snapshot byte-for-byte
- [ ] Works on both V1 native platforms (Android + Windows)
