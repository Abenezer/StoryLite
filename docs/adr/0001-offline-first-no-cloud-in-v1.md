# Offline-first, no cloud in V1

The app is a pure local SQLite store (via Drift) with no backend and no network calls in V1.
Every business rule, transaction, and report assumes the device is the source of truth, so
the app works fully offline — a hard requirement for small retail shops. A transactional
outbox is written alongside every operation (see ADR-0006) so a future sync backend can be
added without re-architecting the write path.

The "no network calls" doctrine stands for business data — no sync, no cloud backend, no
telemetry, ever, in V1. It is amended to permit two narrow, non-business exceptions:

- **ADR-0012** — the Shorebird updater's patch check on launch (background, non-blocking,
  fails silently offline).
- **ADR-0017** — one-time phone verification during first-run onboarding (send/verify OTP
  against the catch service; the only setup-time network call).

Both exceptions never read or write business data in normal operation.
