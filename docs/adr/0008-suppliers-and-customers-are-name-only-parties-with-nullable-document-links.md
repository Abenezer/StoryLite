# Suppliers and customers are name-only parties with nullable document links

Suppliers and customers are recorded by name alone in V1: they are optional on the
documents that touch them (receiving and sale respectively), and the counterparty is
created on demand when a name is typed — never edited, listed, or managed on their own
screen. The receiving and sale transactions look the name up case-insensitively and reuse
the existing row, or insert a new one, inside the same transaction. No unique constraint
is enforced because there is no UI to reconcile near-duplicate names. This keeps the
counter flow uninterrupted and defers full party management (contacts, contact numbers,
dedupe, merge) to a later version.
