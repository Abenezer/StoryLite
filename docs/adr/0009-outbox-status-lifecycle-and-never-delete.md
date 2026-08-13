# Outbox event status lifecycle and never-delete rule

The outbox doubles as the local audit log (ADR-0006). Every event is written `pending`
inside the same transaction as the operation that created it. In V1 nothing transitions an
event out of `pending` — a future sync backend marks an event `processed` once it has been
dispatched. Events are never deleted, whether pending or processed: the local outbox is the
permanent record of what happened on the device, and a processed event remains readable in
the owner's activity view.
