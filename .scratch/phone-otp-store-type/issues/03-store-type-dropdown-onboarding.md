# 03 — Store type dropdown on onboarding

**What to build:** The onboarding store-info form gains a Store type dropdown — a fixed, closed list of localized labels (shop, boutique, hardware store, stationery, grocery, pharmacy, electronics, restaurant/café, other), each backed by a stable code. Selecting one persists the code to `Store.storeType` when onboarding completes. Works on today's single-page form; ticket 04 relocates it into the wizard's first step. l10n keys (en + am) and a widget test included.

**Blocked by:** 01 — Schema: Owner phone + Store type columns

**Status:** done

- [ ] Dropdown renders all nine types (localized) plus `other`; store type is required
- [ ] `completeOnboarding` writes the selected code to `Store.storeType`
- [ ] l10n keys for the label + each type (en + am), regenerated
- [ ] Widget test: choosing a type and completing onboarding persists it