# 05 — Owner phone read-only in Settings

**What to build:** The owner's verified phone appears read-only on the owner's entry in Settings — display-only formatting (e.g. `+251 91 …`), no edit path in V1. A store set up via import (no phone) renders the field as absent or n/a rather than empty.

**Blocked by:** 04 — Onboarding wizard: phone + OTP step

**Status:** done

- [ ] Owner's settings entry shows the verified phone, read-only
- [ ] Imported/restored stores with no phone render gracefully
- [ ] l10n keys (en + am) and a widget test