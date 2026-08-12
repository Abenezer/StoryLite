# Outbox written in-transaction, write-only in V1

Every business operation writes an outbox event inside the same transaction as the operation
itself. In V1 nothing reads or dispatches those events — the outbox exists so a future sync
backend can drain it without changing the write path. Reporting reads the persisted
documents directly, never the outbox.
