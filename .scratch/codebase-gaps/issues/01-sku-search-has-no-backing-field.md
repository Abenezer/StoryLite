# SKU search hint has no backing field

**Status:** needs-triage
**Type:** bug

The create-sale and receive-items search hints say "Search product name or code (SKU)"
(`create_sale.dart:274`, `receive_items.dart:244`) but `Product` has no SKU column. Users
typing a code/SKU find nothing.

## Options

- Remove the SKU copy from the hints, or
- Add a real SKU column to `Product` (schema change — requires build_runner + migration).

## Comments

_Surfaced during docs-formalization grilling (StoryLite)._
