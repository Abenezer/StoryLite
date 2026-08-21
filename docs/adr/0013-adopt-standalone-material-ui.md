# Adopt standalone material_ui design package

Flutter 3.47 decoupled the Material design system from the core SDK, shipping `material_ui`
1.0 on pub.dev, and announced that the core-SDK `material.dart` library is slated for formal
deprecation in the November release. StoryLite migrated to Flutter 3.47.1 and adopted
`material_ui` (`^1.0.0`) now instead of waiting for the deprecation. App and test code now
imports `package:material_ui/material_ui.dart` instead of `package:flutter/material.dart`;
`cupertino_ui` 1.0.0 is pulled transitively because `material_ui`'s merged localizations
delegates include the Cupertino delegate.

Choosing `material_ui` (instead of staying on core `material.dart`) is the decision to record:
it is the forward path the framework is steering toward, carries package-level lock-in, and a
future reader will otherwise wonder why the app's imports differ from the ubiquitous
`package:flutter/material.dart`.

## Consequences

- `GlobalMaterialLocalizations.delegates` (from `material_ui`) now bundles Material + Cupertino
  + Widgets delegates, so the app wires `...GlobalMaterialLocalizations.delegates` instead of
  listing three separate delegates.
- `material_ui` 1.0.1 had a teardown regression (TextField re-attaching a listener to a
  disposed `TextEditingController` during a route pop, visible only under widget-test
  foregrounding). The gain in receiving tests now pumps past the 200ms supplier-suggestions
  debounce before posting so the pop does not race a pending rebuild; behavior assertions are
  unchanged.
- Reverting to core `material.dart` remains possible until the November deprecation, so this
  adoption is not yet hard-locked, but pending deprecation the cost of staying on core rises.
