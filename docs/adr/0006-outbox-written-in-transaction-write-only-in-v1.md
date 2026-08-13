# Outbox written in-transaction, readable as the local audit log

Every business operation writes an outbox event inside the same transaction as the operation
itself. In V1 the only reader is the owner's activity view, which reads events to render the
audit trail; nothing dispatches them — the outbox exists so a future sync backend can drain
it without changing the write path. Events are never deleted; a future sync marks them
`processed` after dispatch (see ADR-0009). Reporting that computes business figures (the
dashboard activity summary, cost reports) reads the persisted documents directly, never the
outbox.
