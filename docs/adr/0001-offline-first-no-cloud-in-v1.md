# Offline-first, no cloud in V1

The app is a pure local SQLite store (via Drift) with no backend and no network calls in V1.
Every business rule, transaction, and report assumes the device is the source of truth, so
the app works fully offline — a hard requirement for small retail shops. A transactional
outbox is written alongside every operation (see ADR-0006) so a future sync backend can be
added without re-architecting the write path.
