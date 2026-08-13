# 01 — ADR + docs update

**What to build:** The outbox's role change and the new vocabulary are recorded in the project's documented memory. ADR-0006 is amended so it reads: V1 writes events in-transaction; the owner activity view may read them; a future sync marks events `processed` after dispatch; events are never deleted — the outbox doubles as the local audit log. A new ADR records the status lifecycle (`pending` → `processed`) and the never-delete rule. `CONTEXT.md` gains the terms **audit log** (the outbox in its record-keeping role), **createdBy** (the creator stamp), and **activity log** (the owner screen).

**Blocked by:** None — can start immediately.

**Status:** done

- [x] ADR-0006 amended with the read-path and status-lifecycle statements
- [x] New ADR written covering the `pending` → `processed` lifecycle and the never-delete rule
- [x] `CONTEXT.md` updated with `audit log`, `createdBy`, `activity log`
