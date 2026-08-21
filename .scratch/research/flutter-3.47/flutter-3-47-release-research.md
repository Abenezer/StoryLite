# What's new in Flutter 3.47 — release research (for StoryLite)

**Researched:** 2026-08-21, against primary sources (official blog post, docs.flutter.dev breaking-change guides, the official release manifest, the 3.47.0 release notes page).

**Bottom line for StoryLite** (drift + go_router + provider + uuid + crypto, Material, `flutter build web`, currently pinned Flutter 3.44.9 / Dart 3.12.2): upgrading to 3.47 requires **no code-level migration**: none of the three listed 3.47 breaking changes touches code this repo contains (verified by grep — the repo uses no `describeEnum`, no `Semantics(header:)`, no custom shaders / `flutter_gpu`). The parts worth planning around are the *opt-in* standalone design packages (`material_ui`/`cupertino_ui`, scheduled to become the path forward in the November release), the raised Android/Cocoa toolchain verification matrix, the iOS/macOS minimum-OS bumps, and the Wasm-by-default direction for web builds.

---

## 1. Exact versions shipped

From the official releases manifest for the Linux stable channel ([releases_linux.json](https://storage.googleapis.com/flutter_infra_release/releases/releases_linux.json)):

| Flutter | Channel | Bundled Dart |
|---|---|---|
| **3.47.0** | stable | **Dart 3.13.0** |
| **3.47.1** (current stable, per `current_release.stable`) | stable | **Dart 3.13.1** |

- The [announcement](https://flutter.dev/blog/whats-new-in-flutter-3-47) is dated **Aug 12, 2026** (author Emma Twersky, [@twerske](https://github.com/twerske)).
- 3.47.0 itself bundled Dart 3.13.0; the 3.47.1 hotfix carries Dart 3.13.1. `flutter upgrade` from 3.44.9 lands on **3.47.1 / Dart 3.13.1**. (Repo currently pins `sdk: ^3.12.2` in `storylite/pubspec.yaml`.)

**Known regressions / health notes** (caveat: no web search was available in this session, so community-reported issues could not be canvassed; everything below is from primary sources):
- The 3.47.0 release notes page ([release-notes-3.47.0](https://docs.flutter.dev/release/release-notes/release-notes-3.47.0)) has **no "known issues" section**; it is a PR changelog. The in-cycle regressions explicitly labeled "regression" there were both *fixed before stable*: "[flutter_tools] Fix ADB device listing output parsing regression" ([#189446](https://github.com/flutter/flutter/pull/189446), beta) and "[flutter_tools] Fix version cache git fallback performance regression" ([#187400](https://github.com/flutter/flutter/pull/187400)).
- **A 3.47.1 hotfix already exists** — i.e., 3.47.0 itself was already hotfixed. The fix list lives on the [3.47.1 GitHub release page](https://github.com/flutter/flutter/releases/tag/3.47.1) (body could not be machine-extracted this session). **Recommendation: upgrade to 3.47.1, not 3.47.0.**
- The blog post links a **broken URL**: the "UIScene/Delegate Adoption Guide" at `https://docs.flutter.dev/release/breaking-changes/uiscene-lifecycle-ios` returns **404**. The real guide is [UIScene adoption](https://docs.flutter.dev/release/breaking-changes/uiscenedelegate).
- docs.flutter.dev still footers "the documentation on this site reflects Flutter 3.44.7" (page last updated 2026-08-18) — docs lag the release.

---

## 2. Every breaking change listed for 3.47 (complete list)

Source: the [breaking changes index](https://docs.flutter.dev/release/breaking-changes), "Released in Flutter 3.47" section. Exactly **three** guides. (One additional guide, *[Added enabled property and made onChanged optional for DropdownButton](https://docs.flutter.dev/release/breaking-changes/dropdownbutton-enabled-property)*, is listed under "**Not yet released to stable**" — so it is *not* a 3.47 change; noted at the end.)

### 2a. OpenGL ES render-to-texture content is stored top-down
- **Guide:** [opengles-render-to-texture-top-down](https://docs.flutter.dev/release/breaking-changes/opengles-render-to-texture-top-down)
- **What changed:** Impeller's OpenGL ES backend now stores render-to-texture content top-down, matching Metal and Vulkan (previously bottom-up, with a per-sampler Y-coordinate scale absorbed at the vertex stage). Landed in 3.46.0-0.1.pre, stable in **3.47** ([issue 186554](https://github.com/flutter/flutter/issues/186554), [PR 186556](https://github.com/flutter/flutter/pull/186556), [PR 187316](https://github.com/flutter/flutter/pull/187316)).
- **Migration:** shaders that flipped Y inside an `IMPELLER_TARGET_OPENGLES` block to compensate for the old orientation must drop the flip, or guard it with the `IMPELLER_OPENGLES_UNFLIPPED_DEPRECATED` macro so the flip still runs on pre-3.47 releases.
- **Visibility:** "This change is invisible to the framework and to Flutter's 2D rendering"; only observable through the `FragmentShader` API and the experimental `flutter_gpu` package.
- **Relevance to this app: UNLIKELY.** The repo has no custom shaders, no `FragmentShader`/`FragmentProgram`/`flutter_gpu` usage (verified by grep). CRUD forms + lists on web/Android do not sample render-target textures.

### 2b. Update semantics header and headingLevel behavior on iOS and Android
- **Guide:** [semantics-header-heading-level](https://docs.flutter.dev/release/breaking-changes/semantics-header-heading-level)
- **What changed:** the boolean `header` semantics property is now a **no-op on iOS and Android**. A11y headings on those platforms are expressed with `headingLevel` (an integer); `headingLevel > 0` maps to `View.setHeading(true)` on Android and `UIAccessibilityTraitHeader` (+ `accessibilityHeadingLevel` on iOS 13+) — matching the upstream platform change ([PR 186916](https://github.com/flutter/flutter/pull/186916) sets the iOS header trait from heading level). Web still maps headingLevel 1–6 to `<h1>`–`<h6>`.
- **Migration:** replace `Semantics(header: true, ...)` / `SemanticsProperties(header: true)` with `headingLevel: 1` (any value > 0).
- **Relevance: LOW.** Grep confirms the repo uses no `Semantics(header:)`. Only relevant if future code annotates headings — use `headingLevel` from now on.

### 2c. Removal of `describeEnum`
- **Guide:** [remove-describeEnum](https://docs.flutter.dev/release/breaking-changes/remove-describeEnum)
- **What changed:** `describeEnum` is **removed from the framework** (redundant with the `Enum.name` getter introduced in Dart 2.14; deprecated since Flutter 3.16). This is a *removal* — code still calling it **fails to compile** on 3.47. Front-page timeline on the guide itself still says "Landed in version: TBD" (guide-page metadata lag), but the index groups it under "Released in Flutter 3.47".
- **Migration:** replace `describeEnum(x)` with `x.name` (one-line mechanical change), e.g. `enum Theme { light, dark }` → `Theme.light.name`. **Explicitly NOT supported by `dart fix`** ("This migration isn't supported by `dart fix`.").
- **Relevance: LOW for app code** (repo has zero `describeEnum` uses). Residual risk is **transitive**: any third-party package compiled against pre-3.47 that still calls `describeEnum` breaks; drift/go_router/provider/uuid/crypto are not known users at their current pinned versions (2.24.0 / 14.8.1 / 6.1.2 / 4.5.1 / 3.0.6).

### Not part of 3.47 (for completeness)
- *[Added `enabled` property and made `onChanged` optional for `DropdownButton`/`DropdownButtonFormField`](https://docs.flutter.dev/release/breaking-changes/dropdownbutton-enabled-property)* — listed under **"Not yet released to stable"** on the index; do not expect it in 3.47.
- **UIScene mandate** (iOS): the [3.47 announcement](https://flutter.dev/blog/whats-new-in-flutter-3-47) describes it as a requirement of the iOS 27 SDK and points to a migration guide. The guide it links (uiscene-lifecycle-ios) is **404**; the working guide is [UIScene adoption](https://docs.flutter.dev/release/breaking-changes/uiscenedelegate) (published with 3.38; "As of the Flutter 3.41 release, `UIScene` support is the default for iOS apps, and eligible apps are migrated automatically"). Not a new 3.47 code-breaking index entry — the Flutter CLI performs the migration automatically unless you have custom native code in `AppDelegate` or legacy-lifecycle plugins.

---

## 3. Deprecations

- **No new deprecations start warning in 3.47** in the framework proper — the announcement lists no newly deprecated API, and the breaking-changes index carries only the three entries above (one of which, `describeEnum`, is a removal, i.e. it **becomes a compile error** in 3.47, not just a warning).
- **Announced-for-November deprecation (not yet in effect):** the core-SDK `material.dart` / `cupertino.dart` libraries are "scheduled for formal deprecation in the upcoming Fall stable release in November" ([announcement](https://flutter.dev/blog/whats-new-in-flutter-3-47)). In 3.47 they still ship in the SDK. `flutter_localizations` delegates/strings were already unbundled into `material_ui`/`cupertino_ui` for the opt-in path.
- **Tooling deprecation-style warnings introduced:** the CLI now warns when **building on Intel Macs or targeting dual (x64+arm64) macOS architectures**; "These warnings will become errors in a future release" ([announcement](https://flutter.dev/blog/whats-new-in-flutter-3-47), tooling PRs [#188760](https://github.com/flutter/flutter/pull/188760), [#188835](https://github.com/flutter/flutter/pull/188835), `flutter config --enable-macos-arm64-only`). Impeller opt-out switches are stated to be removed in a future release ("Fallback options will be removed in a future release").
- Plugin-era: **CocoaPods is now in maintenance mode**; unmigrated plugins "will eventually stop working" and get lower `pub.dev` scores — a soft deprecation push toward Swift Package Manager (92 of the top 100 iOS plugins migrated).

---

## 4. Changes touching areas this app cares about

### Web builds (`flutter build web`)
- **Wasm is the stated direction**: "We are actively working toward enabling WebAssembly (Wasm) by default." Opt-in now via `flutter build web --release --wasm`; experimental deferred loading via `--enable-wasm-deferred-loading` (main channel). Wasm **requires `package:web`-style interop — the legacy `dart:html` library is not supported**. The engine now [warns on Wasm load failure when the page is not cross-origin isolated](https://github.com/flutter/flutter/pull/186252) — relevant given this repo already runs with COOP/COEP headers for drift's wasm sqlite. Any future `--wasm` move needs a dependency/interop audit (drift's web sqlite path in particular).
- Text/web rendering backlog fixed: WebParagraph correctness fixes, font-fallback service ([#185314](https://github.com/flutter/flutter/pull/185314)), stepped image downscaling for CanvasKit/Skwasm, image decoding throttling for HTML images, dynamic module loading removed from the flutter web engine ([#187777](https://github.com/flutter/flutter/pull/187777)), grouped autofill fix on iOS Chrome, `autocapitalize` applied to web text-editing elements, flt viewport meta updated toward WCAG 2.
- Default `flutter build web` (CanvasKit/auto renderer) behavior is unchanged in 3.47; the blog also bundles a local Roboto fallback for no-CDN web builds ([#184275](https://github.com/flutter/flutter/pull/184275)) — nice for an offline-first web deployment.

### Android / iOS embedding
- **Minimum OS bumps** (announcement's table): **iOS 13 → 15** and **macOS 10.15 → 12**, "to support Xcode 27" ([PR 188520](https://github.com/flutter/flutter/pull/188520), bump PR [#188187](https://github.com/flutter/flutter/pull/188187)); the tool now emits a guided message when an iOS/macOS build fails due to a low minimum version ([#188812](https://github.com/flutter/flutter/pull/188812)).
- **iOS 27 SDK mandates the `UIScene` lifecycle**; Flutter CLI migrates automatically during build — manual migration only for custom `AppDelegate` native code or legacy-lifecycle plugins (guide: [UIScene adoption](https://docs.flutter.dev/release/breaking-changes/uiscenedelegate)).
- Android: virtual-keyboard modifier-key fix (Gboard Shift stuck), edge-to-edge system-bar reset fix, `libapp.so` dropped-from-bundle fix ([#188119](https://github.com/flutter/flutter/pull/188119)), AGP 9 templates + built-in Kotlin, Android 17 embedding support, NDK provisioning in the main Gradle invocation.
- SwiftPM: filtered schemes for faster builds ([#186006](https://github.com/flutter/flutter/pull/186006) by @lukemmtt, credited in the blog), SwiftPM default path continues.

### Material theming / design system (opt-in, not forced)
- Headline change: **`material_ui` and `cupertino_ui` 1.0 on pub.dev** — Material/Cupertino *decoupled* from the SDK, on their own weekly release cadence; "the original design libraries inside the core SDK" remain bundled in 3.47 but are slated for deprecation in November. Migrating is **opt-in**; the same `ThemeData(colorScheme: ColorScheme.fromSeed(...))` API works in the standalone package.
- **Locales moved**: `flutter_localizations` delegates now live in `material_ui`/`cupertino_ui`; `GlobalMaterialLocalizations.delegates` now includes Cupertino + Widgets delegates (simpler setup).
- **`MaterialUiCompatibilityBridge`** lets you adopt `material_ui` while package dependencies still import `package:flutter/material.dart` (important for this repo's package-based stack if it migrates early).
- No `ColorScheme`/`ThemeData` behavior-breaking changes specific to 3.47 (Material token updates landed in 3.41; component theme normalization in 3.35).

### Text / selection widgets
- Nested `Text.rich` spans now match layout order in the semantics tree ([#186116](https://github.com/flutter/flutter/pull/186116)); selection handles stay stable during minor scrolling and no longer obscure the Android context menu ([#182663](https://github.com/flutter/flutter/pull/182663)); `SelectableRegion` crash fixes (empty scrollable start, inline `contextMenuBuilder`, degenerate layout); spell check disabled for obscured text; macOS text stroke/glyph-gamma fixes; Windows Korean IME caret fix.

### Color / accessibility
- Android high-contrast and **color inversion are now auto-detected** → new `MediaQueryData.highContrast` and `MediaQueryData.invertColors` ([#182263](https://github.com/flutter/flutter/pull/182263)); **Wide Gamut Color default-on for macOS**; `ImageIcon` gained `useOriginalColors: true` to bypass `IconTheme` colorization ([#180491](https://github.com/flutter/flutter/pull/180491)).

### Animations / lists / forms polish (the CRUD surface)
- `AnimatedCrossFade` gained a `clipBehavior` parameter ([#184545](https://github.com/flutter/flutter/pull/184545)); `AnimationStyle` methods; `EdgeDraggingAutoScroller` now respects `ScrollPhysics` (no auto-scroll on locked lists — relevant for long forms); `AnimatedList.separated` assert fixed when removing the last item mid-removal; `itemExtent` validated against geometry in slivers; `ImageStreamListener` gained `reportErrors`; `RawAutocomplete` overlay excluded from ambient focus traversal (relevant to autocomplete in receiving/sale forms).
- The `DropdownButton` `enabled`/`onChanged`-optional change is **not** in 3.47 (see section 2).

---

## 5. Tooling / supported-version changes affecting `flutter upgrade`

- **Android dependency matrix 3.47 is verified against** (announcement): **Java 17 (minimum required)**, **KGP 2.4.0**, **AGP 9.1.0** (described as the newest compatible with KGP 2.4.0), **Gradle 9.3.1** (minimum required for AGP 9.1.0), with SDK defaults `compileSdkVersion` **API 36**, `targetSdkVersion` **API 36**, `minSdkVersion` **API 24**. **This repo's current toolchain** (`storylite/android/settings.gradle.kts`): AGP **9.0.1**, Kotlin **2.3.20**, Gradle wrapper **9.1.0** — comfortably in the supported neighborhood; nothing forces a bump, but aligning toward AGP 9.1.0 / Gradle 9.3.1 / KGP 2.4.0 is the verified path. (AGP-9 warnings were also tuned: warnings suppressed when AGP < 9.)
- **iOS minimum 15 / macOS minimum 12** (was 13 / 10.15); Xcode 27 / iOS 27 / macOS 27 recommended per Apple's fall update; `UIScene` mandate for Xcode-27 builds; SwiftPM progression (CocoaPods maintenance mode).
- **Dart 3.13** bundled (3.13.0 in 3.47.0, 3.13.1 in 3.47.1). Framework-internal pubspec churn during the cycle: a "Bump Dart SDK constraint to ^3.13.0" ([#186957](https://github.com/flutter/flutter/pull/186957)) was reverted ([#187209](https://github.com/flutter/flutter/pull/187209)); final framework minimum is **3.11.0-0** ([#188357](https://github.com/flutter/flutter/pull/188357)). For app code, `pubspec.yaml` `sdk: ^3.12.2` still satisfies 3.13, but expect `flutter pub upgrade` to refresh pins.
- Web: no minimum-browser change announced; the Wasm path requires cross-origin isolation and `package:web` interop (plan, don't force now).
- Desktop (informational): Impeller is now the **default renderer on macOS/Windows/Linux** (opt-out per-platform switches still available, to be removed later); Intel-Mac warnings; Windows/Linux flavors support.

---

## 6. Automated migration tooling

- The Flutter team's migration tool for the headline change is **`dart fix --apply --code=migrate_design_widgets`**, which "automatically updates your imports from `package:flutter/material.dart` and `package:flutter/cupertino.dart` to the new standalone packages." Known early bug: the tool can fail to edit `pubspec.yaml` — workaround is manual `flutter pub add material_ui` (+ `cupertino_ui`) then re-run `dart fix --apply` ([announcement](https://flutter.dev/blog/whats-new-in-flutter-3-47) » "How to migrate").
- The breaking-changes index still gives the generic guidance: "When facing Dart errors after upgrading Flutter, consider using the [`dart fix`](https://docs.flutter.dev/tools/flutter-fix) command to automatically migrate your code. Not every breaking change is supported in this way, but many are."
- **`describeEnum` removal is explicitly NOT covered by `dart fix`** — the guide's own callout: "This migration isn't supported by `dart fix`." (trivial manual `.name` swap anyway).

---

## Verbatim quotes (from the official announcement)

> "Flutter 3.47 is here, and with it, we've got some exciting new updates."

> "Today, we welcome the 1.0 release of the standalone `material_ui` and `cupertino_ui` packages. This is a major milestone that decouples design systems from the core SDK."

> "To migrate your project to the new standalone packages, run the following command: `dart fix --apply --code=migrate_design_widgets`"

> "The original design libraries inside the core SDK are scheduled for formal deprecation in the upcoming Fall stable release in November. If you are migrating a package in the ecosystem, treat this move to the standalone packages as a major release."

> "In Flutter 3.47, Impeller becomes the default renderer for macOS, Windows, and Linux."

> "Additionally, to support Xcode 27, the minimum supported OS versions have been bumped: iOS 13 → 15, macOS 10.15 → 12."

> "So, run `flutter upgrade` in your terminal to get started, or read on to learn more about the major changes in this release."

---

## Sources (all fetched directly this session)

- Announcement: [What's new in Flutter 3.47 — flutter.dev](https://flutter.dev/blog/whats-new-in-flutter-3-47) (published 2026-08-12, Emma Twersky)
- [Breaking changes & migration guides index — docs.flutter.dev](https://docs.flutter.dev/release/breaking-changes)
- [OpenGL ES render-to-texture top-down — migration guide](https://docs.flutter.dev/release/breaking-changes/opengles-render-to-texture-top-down)
- [Semantics header/headingLevel — migration guide](https://docs.flutter.dev/release/breaking-changes/semantics-header-heading-level)
- [Remove describeEnum — migration guide](https://docs.flutter.dev/release/breaking-changes/remove-describeEnum)
- [DropdownButton enabled/onChanged — not yet released](https://docs.flutter.dev/release/breaking-changes/dropdownbutton-enabled-property)
- [UIScene adoption (UISceneDelegate) — migration guide](https://docs.flutter.dev/release/breaking-changes/uiscenedelegate)
- [Flutter 3.47.0 release notes & change log — docs.flutter.dev](https://docs.flutter.dev/release/release-notes/release-notes-3.47.0)
- Official releases manifest: [storage.googleapis.com/.../releases_linux.json](https://storage.googleapis.com/flutter_infra_release/releases/releases_linux.json) (3.47.0→Dart 3.13.0; current stable 3.47.1→Dart 3.13.1)
- [Flutter 3.47.1 GitHub release tag](https://github.com/flutter/flutter/releases/tag/3.47.1) (existence confirmed; machine-readable body unavailable)
- Repo verification: `storylite/pubspec.yaml` (sdk ^3.12.2), `storylite/android/settings.gradle.kts` (AGP 9.0.1, Kotlin 2.3.20, Gradle 9.1.0), grep over the tree for `describeEnum` / `Semantics(` / `FragmentShader` / `flutter_gpu` → no matches.