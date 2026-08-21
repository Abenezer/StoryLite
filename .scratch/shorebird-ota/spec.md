# Over-the-air updates via Shorebird (preview)

**Status:** ready-for-agent
**Type:** feature
**Depends on:** ADR-0012 (companion decision), `.scratch/research/shorebird/llms-full.txt` (official docs dump)

## Problem Statement

StoryLite is in an active preview phase with near-daily code changes. Today, every change
means rebuilding and reinstalling the app on every preview device by hand — a full stop on
iteration speed, and worse, it doesn't scale past a few machines. The app targets six
platforms (Android, iOS, Linux, macOS, Web, Windows). The web build is already live and is
updated by re-deploying static files, so it is out of scope here. For the installed
platforms, we need a way to push Dart-code changes to preview devices over the air, without
a fresh install each time, while staying true to the offline-first architecture
(ADR-0001).

## Chosen tool: Shorebird code push

Verified against the official docs (in-repo dump at `.scratch/research/shorebird/llms-full.txt`,
plus shorebird.dev/pricing and docs.shorebird.dev):

- **Android, iOS, macOS, Windows, Linux: ✅ Dart Code Patching (OTA)** — the platform
  feature-support matrix lists all five with code-push support. Desktop OTA is real and
  current, not experimental.
- **Web: ❌ not supported** — and deliberately excluded; the web build is live and gets
  updates by redeploying `build/web` (existing process, no change).
- **Patchable = Dart-only**: app code, generated code (incl. drift generated code and
  app_localizations), and pubspec dependencies **that don't change native code**. Not
  patchable: native code (Java/Kotlin/Swift/Obj-C), asset files (fonts, images), Flutter
  engine changes (Flutter version bumps).
- **Updater behavior**: checks for updates on launch in a background thread, downloads in
  background, applies on *next* launch. Fails silently offline, retries next launch. No
  user-visible UI by default.
- **Pricing**: Free ("Hobby") tier = 5,000 patch installs/month, $0 — ample for a preview
  with a handful of devices and daily patches.
- **Version pinning**: releases can pin a Flutter version via `--flutter-version`; patches
  are always built with the release's Flutter version. Repo pins Flutter 3.44.9 — user
  states 3.44.9 is published by Shorebird; confirm with `shorebird flutter versions list`
  at setup.
- **MSIX caveat**: there is **no documented MSIX path** for Shorebird Windows builds (issue
  shorebirdtech/shorebird#2801 open; Inno Setup packaging is known to break patching, #3324;
  founder: "no informed recommendation... at least a year away"). Therefore Windows base
  distribution = **zipped exe folder** from `build/windows/x64/runner/Release`.

## Solution

Install Shorebird in `storylite/` (the Flutter app directory), create one base release per
platform, then ship every daily change as a Shorebird patch.

### Scope (agreed)

- Shorebird OTA: **Android + Windows first** (preview reality). iOS/macOS/Linux are
  Shorebird-capable and can be added later with the same flow.
- Web: excluded — stays live/static, existing redeploy process.
- Distribution model: **one release installed once (sideload/zip), every later change is a
  patch**. No store channels in preview.
- Update strategy: **automatic** — default updater checks on launch, applies on next
  launch. No mandatory-gate-at-login, no manual check button (Settings shows read-only info
  instead).

### Release vs patch governance

| Change | Ship as |
|---|---|
| Dart code only (logic, UI, drift *generated* code, non-native deps) | **patch** (daily) |
| Drift **schema** change (migration) | **new release** (reinstall) — a rolled-back patch must never leave a device on a DB schema its code can't read; offline-first means no server rescue |
| Native code, assets/fonts, Flutter version bump | **new release** |

Keep one preview release version installed on testers; do NOT bump the version for daily
patches. New releases only for the non-patchable rows above.

### Rollout

- Full push to all preview devices; roll back via Shorebird console/CLI if a patch
  misbehaves. No percentage rollout in preview.

### Build-info visibility

Add `shorebird_code_push` (2.0.7) to `storylite/pubspec.yaml` — pure Dart + ffi, patch-safe,
and **web-safe** via conditional import (`if (dart.library.js_interop)` → web stub where
`isAvailable == false`, all reads return null). Settings (which already imports
`AppInfo`) shows app version + current patch number (from
`ShorebirdUpdater().readCurrentPatch()`); web hides or renders the row as n/a. Do not show a
manual "check now" button.

### Android release signing (prerequisite)

- Currently `android/app/build.gradle.kts` signs release with **debug keys** (a TODO).
  Generate a dedicated release keystore, wire it via `key.properties` (gitignored; repo
  already ignores `**/*.keystore`), sign release builds with it. Patches only apply to
  builds signed with the same key.
- Add `android.permission.INTERNET` to the **main** (release) `AndroidManifest.xml` — only
  debug/profile manifests have it today, but the Shorebird updater needs it in release. This
  is the single permitted network call (see ADR-0012).

### Windows base distribution

Zip the `shorebird release windows` output (`build/windows/x64/runner/Release`) and hand the
zip to preview testers once. MSIX/installer packaging deferred until Shorebird documents it.

### Daily patch workflow

Local script + manual trigger (no CI in preview):

- `tool/patch.sh`: after a commit containing Dart-only changes targeting the installed
  release version, run `shorebird patch android --release-version=X.Y.Z+n` and
  `shorebird patch windows --release-version=X.Y.Z+n`. Verify with `shorebird code-push
  check`/console that testers see the patch.
- Never run `shorebird release` for daily changes; only for the non-patchable rows above.

## Setup steps (human + agent)

1. **Human:** create/free-tier Shorebird account at shorebird.dev, `shorebird login`,
   `shorebird init` inside `storylite/` (creates `shorebird.yaml` with app_id).
2. **Verify:** `shorebird flutter versions list` contains 3.44.9; if not, resolve the
   release Flutter pin (user states 3.44.9 works — docs examples use 3.47.0).
3. **Agent:** wire the release keystore into `build.gradle.kts`; add INTERNET to main
   manifest; add `shorebird_code_push` dependency; add build-info row in Settings
   (respecting l10n in `lib/l10n/`); add `tool/patch.sh`; write tests per AGENTS.md.
4. **Release once:** `shorebird release android` + `shorebird release windows`; distribute
   APK + zip to testers.
5. **Daily:** patch, verify, roll out.

## Tests

- Settings build-info row with a fake/injected `ShorebirdUpdater` (null-safe on web, per
  existing test conventions in `test/`).
- Unit test for `tool/patch.sh` command construction (if made testable) or a documented
  smoke checklist in lieu.
- Manual: confirm `readCurrentPatch()` returns the expected patch number on an installed
  release build.

## Open questions / follow-ups

- iOS testers later → needs Apple developer account + TestFlight; App Store compliance
  around OTA patches is a Shorebird store-guide topic (deferred).
- macOS/notarization and Linux distribution when those platforms join the preview.
- MSIX/installer packaging once Shorebird documents it (#2801).
## Comments

**2026-08-21 — implemented on `feat/shorebird-ota` (agent).** Steps 3–4 of the setup
list are done and validated:

- `shorebird_code_push` 2.0.7 added; `UpdateInfoSource` service in
  `storylite/lib/core/services/update_info*.dart` with a conditional-import web
  stub (`dart.library.js_interop`) — web never touches the Shorebird engine.
- Settings version card shows `vX.Y.Z · Patch N` when a patch is installed
  (read-only; no check button). L10n keys added (en/am), localizations regenerated.
- `android.permission.INTERNET` added to the **main** manifest (the single
  permitted network call, ADR-0012).
- Release signing: dedicated keystore generated at
  `storylite/android/app/storylite-release.keystore`, wired via
  `storylite/android/key.properties` (both gitignored). PKCS12 note: store and
  key password must be identical (keytool ignores `-keypass` for PKCS12).
  Fallback to debug signing when key.properties is absent.
- `tool/patch.sh` daily patch workflow (Android + Windows, release version from
  pubspec) with smoke checklists in the header.
- Tests: `test/settings_build_info_test.dart` (fake `UpdateInfoSource`).
  Full suite 183/183 green; `dart analyze` zero errors; `flutter build web`
  succeeds (web stays OTA-free).

**Remaining (human):** Shorebird account + CLI, `shorebird init` inside
`storylite/` (creates `shorebird.yaml`), confirm 3.44.9 in
`shorebird flutter versions list`, then one `shorebird release android`
(signed with the new keystore) + `shorebird release windows`, zip the Windows
exe folder, hand out base builds, then patch daily via `tool/patch.sh`.
