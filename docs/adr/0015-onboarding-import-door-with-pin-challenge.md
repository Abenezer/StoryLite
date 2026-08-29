# Onboarding door for Import, gated by a PIN challenge

The device-transfer path needs an entry point before any users exist: a fresh install has
no session, so the owner-only vault is unreachable. We decided the onboarding screen
offers Import, and the credential there is possession of the backup file plus proof of
the owner PIN — verified against the incoming file's own user table before anything is
adopted. Every database has exactly one owner by construction (onboarding creates it;
user management only ever creates operators), so the challenge always has exactly one
target. Import auto-completes onboarding because the `onboardingComplete` flag lives
inside the adopted database. The challenge is a gate, not a session: after import the app
still requires a fresh login.

## Consequences

- Anyone holding a backup file can attempt an import on a fresh install, but cannot get
  in without the owner PIN — and a refused import leaves the blank install untouched
  (validation runs against a temporary copy before any side effects).
- The vault door keeps its session gating; the PIN challenge exists only where no session
  can exist.
