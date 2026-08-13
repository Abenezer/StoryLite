# 04 — New audit events + entity creator capture

**What to build:** The audit trail now covers actions that leave no document. Product create and update (including price edits with before/after values, and active/inactive toggles), category and unit changes, and user management (user created, user deleted, PIN changed) each write an in-transaction outbox event with the same enriched payload contract as the document events. `AuthService` gains the in-transaction event write it lacks today. At the same time, Product, ProductCategory, Unit, Supplier, and Customer stamp `createdBy` plus the creator-name snapshot at creation time (null for seed/system rows; the bootstrap owner is its own creator; on-the-fly products and counterparties capture the acting operator).

**Blocked by:** 02 — Schema v5 prefactor

**Status:** done

Note: there is no PIN-change flow in V1 (no UI/API exists), so `pin_changed` is deferred to when that feature lands; `user_created` and `user_deleted` are covered. `category_updated` and `unit_updated` likewise cannot fire yet — there is no category/unit edit UI in V1 — so only `category_created` and `unit_created` exist. `category_deleted` was intentionally not emitted (no UI caller; would be unreachable).

- [x] Events for product create/update (with price before/after), category and unit changes, and user create/delete/PIN change, all written in-transaction with the enriched payload contract
- [x] Entity creation writes `createdBy` + name snapshot; seed/system rows keep null
- [x] Write-side service tests assert the new events and creator capture
