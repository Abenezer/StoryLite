# 04 — Onboarding wizard: phone + OTP step

**What to build:** Onboarding becomes a three-step wizard: ① store info (store name, store type, owner name) → ② phone + OTP → ③ PIN + device ID. Step ② is the app's only setup-time network call (ADR-0017): enter an Ethiopian phone number, send a code via SMS, enter the 6-digit code and verify. The step surfaces the 60s resend cooldown and 5-minute expiry, and on the 3rd wrong attempt shows "too many attempts" with an immediate send-new-code action. `verifyOTP` attaches the account object (`app: "StoryLite"`, owner name, `metaData: { storeName, storeType }`) so catch registers the owner. Nothing is persisted until the final step — the verified phone is written to the owner only at commit, so abandoning mid-wizard leaves the DB empty and the phone never enters the database unverified. Step ① values are held in wizard state so step ② can attach them.

**Blocked by:** 01 — Schema, 02 — Catch OTP service, 03 — Store type dropdown

**Status:** done

- [ ] Three-step wizard with back/next navigation in the agreed order
- [ ] OTP step: normalize/validate phone, send code, resend with 60s countdown, 5-min expiry surfaced, 3rd failed attempt → "too many attempts" + send-new-code
- [ ] Successful verify passes the account object (app, owner name, metaData storeName + storeType)
- [ ] Nothing written to the DB until step ③; `User.phone` and `Store.storeType` set only at commit
- [ ] Abandoning mid-wizard restarts onboarding clean on next launch
- [ ] Widget tests with a fake OTP service: happy path, wrong code, lockout, abandonment; onboarding-service test asserts phone + store type land on the right rows