# One-time phone verification at onboarding (amends ADR-0001)

Small shops need proof that the person setting up the store controls a phone number before
the app lets them in. The catch service exposes an OTP API (`POST /otp/sendOTP`,
`POST /otp/verifyOTP`) over SMS, with a per-identity 60s send cooldown, a 3-attempt verify
limit, and a 5-minute expiry. We decided the new-store onboarding path requires the
owner's phone — normalized to E.164 Ethiopian format and verified once against catch —
before the wizard may complete. Verification happens before the PIN/device-ID step; nothing
is persisted until the final step, so a phone number never enters the database unverified.
After onboarding, login is PIN-only and fully offline: the phone is never contacted again
in V1.

This decision **amends ADR-0001** to permit a second network call alongside ADR-0012 —
setup-time OTP verification only. The offline-first doctrine for business data is
unchanged: no sync, no backend, no telemetry.

The **import door (ADR-0015) is exempt**: it already proves ownership through the backup
file's PIN challenge, so imported or restored stores may have no phone at all. The phone is
the owner's (`User.phone`, nullable) — not the store's — and operators have none in V1.

## Consequences

- The app's catch credential is build-time configuration: `CATCH_API_KEY` is passed
  as a Dart define sourced from CI secrets and is never committed. A released binary
  still contains the compiled value. Accepted for V1: `sendOTP` is reachable only
  from the onboarding step, and catch's per-identity cooldown bounds abuse.
- Presence of `User.phone` implies verification — no separate flag while there is no edit
  path. Settings shows the phone read-only; editing (with re-verification) is deferred.
- Schema adds nullable `User.phone`; implementation tracked in
  `.scratch/phone-otp-store-type/spec.md`.