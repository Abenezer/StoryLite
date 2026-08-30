# 02 — Catch OTP service

**What to build:** A fake-able `CatchOtpService` that talks to the catch OTP REST API: `sendOTP` (SMS channel, `X-API-KEY` header, base URL + `serviceName` from config) and `verifyOTP`, which accepts an optional account object (`app`, `name`, `metaData`) attached to the verification — catch auto-creates an address-book entry and upserts the account on success. Phone input is normalized to E.164 Ethiopian format and validated (Ethiopian numbers only) before any call, and the same identity string is used for both send and verify. Pure network layer with unit tests against a fake HTTP transport — no UI.

**Blocked by:** None — can start immediately.

**Status:** done

- [ ] `sendOTP(identity)` posts to `/otp/sendOTP` with SMS channel and serviceName
- [ ] `verifyOTP(identity, otp, account)` posts to `/otp/verifyOTP`, including `account` when provided
- [ ] E.164 normalization (local `09…`, `+251…`, `00251…` → `251…`) and rejection of non-Ethiopian numbers
- [ ] Errors (cooldown, wrong code / attempts remaining, too many attempts, expiry) surface as typed results
- [ ] Unit tests with a fake HTTP client; no real network in tests