# /receiving route is a placeholder; real list lives at /receipts

**Status:** needs-triage
**Type:** bug

The nav item routes to `/receiving` titled "Receiving History" but it renders a placeholder,
while the actual receiving list lives at `/receipts` (`router.dart:188-223`). Also the
naming is split: domain uses "receiving" (table, service, refNo `REC-`), the UI uses
"receipt".

## Comments

_Surfaced during docs-formalization grilling (StoryLite)._
