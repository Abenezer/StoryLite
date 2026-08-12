# Inconsistent operator fallback when no session user is set

**Status:** needs-triage
**Type:** bug

When no user is logged in, the three operator-facing flows fall back differently:

- Create sale → first user (`create_sale.dart:139-140`)
- Receive items → owner (`receive_items.dart:156-157`)
- Stock adjustment → first user (`stock_adjustment.dart:95-96`)

Same situation, two behaviors. Pick one policy (e.g. always owner) and apply it everywhere.

## Comments

_Surfaced during docs-formalization grilling (StoryLite)._
