# Phone OTP verification + Store type at onboarding

**Status:** ready-for-agent
**Type:** feature
**Depends on:** ADR-0017 (phone verification), ADR-0001 amendment, `CONTEXT.md` (Store type, Owner phone, Phone verification), catch OTP API (`/media/DATA/DAMA/TRUWRK/catch/api.md`)

## Problem Statement

Two onboarding gaps. (1) A fresh install can be set up by anyone holding the device: there
is no proof the owner controls a phone number, and no way to reach them after setup. We
verify the owner's phone once, via the catch OTP service over SMS, before the app lets
them in. (2) Stores are generic — the `Store` table records only a name, so the app has no
idea what kind of business it is. A fixed, localized store-type list closes that gap.

## Scope (agreed)

- **One-time verification:** OTP is verified once during first-run onboarding. All later
  logins are PIN-only and fully offline. The phone is never contacted again in V1.
- **Hard gate, new-store path only:** the wizard cannot complete without a verified phone.
  The **import door (ADR-0015) is exempt** — no phone/OTP; a PIN challenge already gates it.
- **Channel:** SMS only (catch normalizes Ethiopian numbers to E.164 automatically).
- **Store type:** informational in V1 — a fixed, closed enum of stable codes, localized
  for display. It drives no behavior yet.
- **Read-only phone:** Settings shows the owner's phone; no edit path in V1.

## Onboarding wizard (new shape)

```
① Store info  →  ② Phone + OTP  →  ③ PIN + Device ID  →  done
```

1. **Store info:** store name, store type (dropdown), owner name.
2. **Phone + OTP:** enter Ethiopian phone number → validate/normalize → "Send code" →
   enter 6-digit code → verify. Surface the 60s resend countdown and the 5-minute expiry.
   On the 3rd wrong attempt show "too many attempts" and offer "send new code" with the
   countdown. This step is the app's only network call (ADR-0017).
3. **PIN + Device ID:** existing fields, moved to the last step.

**Commit timing:** nothing is persisted until the final step. The phone is never stored
unverified; abandoning mid-wizard leaves the DB empty and next launch restarts onboarding.

## Schema & migration

- `User.phone` — `TEXT`, nullable. Only the owner's is populated. Presence implies verified.
- `Store.storeType` — `TEXT`, nullable. Null for imported/restored stores; set during
  wizard setup.
- Bump the Drift schema version (current is v6 per ADR tests) with a **new release**
  (ADR-0012: schema changes are release-only, not patchable), run
  `dart run build_runner build`, and extend `test/migration_test.dart` (v6→v7 additive:
  both columns nullable, no data rewrite — the v5→v6 wipe test must not regress).

## Implementation notes

- **HTTP:** add an `http` client dependency and a `CatchOtpService`
  (`storylite/lib/core/services/catch_otp_service.dart`) wrapping `POST /otp/sendOTP` and
  `POST /otp/verifyOTP` with `X-API-KEY`, base URL, `serviceName`, and channel from config
  constants. Keep it behind an interface so the wizard is testable with a fake (no real
  network in tests).
- **Account on verify:** `verifyOTP` passes an `account` object (catch api.md): `app`
  (`"StoryLite"`), `name` (owner name from step ①), `metaData` `{ storeName, storeType }`.
  On success catch auto-creates an address-book entry (PERSON, catchId = phone) and upserts
  an account keyed by `(catchId + app)`. The wizard holds step ① values so the OTP step can
  attach them at verify time.
- **Normalization:** normalize input to E.164 (`251…`) client-side before the first call;
  the **same** identity string goes to both `sendOTP` and `verifyOTP` (case-sensitive per
  catch docs). Only Ethiopian numbers accepted (SMS channel).
- **Phone:** store the normalized string on the owner's `User.phone`; l10n keys for OTP
  copy (en + am), and localized store-type labels keyed by code.
- **Onboarding service:** `completeOnboarding` gains `storeType` and `phone`; writes store
  (name + type), owner (name, PIN, phone), device ID, `onboardingComplete` in one
  transaction at the final step.
- **Settings:** read-only Owner phone row on the owner's entry.
- **API key:** embedded constant, guarded so `sendOTP` is only reachable from the wizard;
  documented risk in ADR-0017.

## Tests

- Onboarding wizard flow with a **fake** `CatchOtpService`: happy path, wrong code, 3rd
  attempt → new-code offer, expiry/cooldown messages, abandonment → nothing persisted.
- Normalization/validation unit tests (local, raw `09…`, `+251…`, non-Ethiopian rejected).
- Migration v6→v7 additive test.
- Extend `test/create_sale_test.dart`-style harness if needed for the wizard's GoRouter steps.

## Open questions / follow-ups

- Deployed catch base URL + production `X-API-KEY` (config constants; dev is `localhost:8010` / `dev_key`).
- Phone editing in Settings (with re-verification) — deferred past V1.
- Store type driving behavior (expiry defaults, dashboards) — deferred; the stable codes are
  chosen so this needs no migration.

## Comments

**2026-08-30 — implemented (agent).** All five tickets done:

- Schema v11: `User.phone` + `Store.storeType` (nullable), additive migration
  (v9/v10 survive, older wiped), `build_runner` regenerated, migration tests extended
  (v5/v3 wipe, v9→v11, v10→v11).
- `CatchOtpClient`/`CatchOtpHttpClient` in `lib/core/services/catch_otp_service.dart` with
  `normalizeEthiopianPhone` + `formatEthiopianPhone`; `http` added to pubspec; typed
  results (cooldown / invalid code / too many / expired); unit tests.
- `AppConfig` (`--dart-define` base URL + API key) in `lib/core/config/app_config.dart`.
- `StoreType` enum + `StoreTypeDropdown` widget (localized, closed list + `other`).
- Onboarding is now a 3-step wizard (store info → phone+OTP → PIN+device); OTP step
  surfaces cooldown/attempts/expiry; `verifyOTP` attaches the account object
  (`app: StoryLite`, owner name, `metaData {storeName, storeType}`); nothing persisted
  until the final step.
- Owner phone shown read-only on the owner's settings entry.
- Full suite 273/273 green; `dart analyze lib/` zero errors.

**Remaining (human):** deploy catch, pass its real base URL + API key via `--dart-define`
(`CATCH_BASE_URL`, `CATCH_API_KEY`), and configure the `default_OTP` SMS template in catch.

**2026-08-30 — UX polish.** Step ②'s separate Send/Verify/Continue buttons collapsed into one
full-width button that morphs **Send OTP → Verify And Continue**, auto-advancing to step ③ on
success (no separate Continue tap). The Back button was removed from the last (PIN) step.
Wizard width capped at 520px and step actions stacked full-width to eliminate the
material_ui button infinite-width crash class; store-type dropdown got `isExpanded` to stop
narrow-width overflow.