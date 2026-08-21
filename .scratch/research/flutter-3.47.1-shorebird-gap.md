# Fact-finding: Flutter 3.47.1 upgrade vs. Shorebird OTA support

**Date:** 2026-08-21 · **Type:** research only (no decisions) · **Scope:** machine state,
Shorebird CLI/engine support gap, upgrade path, mismatch behavior.

---

## CURRENT STATE (this machine)

- **Flutter SDK:** `/home/dama/development/flutter` is **3.47.1 stable**, tagged `3.47.1`
  (commit `6655482ec06`, 2026-08-19). `bin/cache/flutter.version.json`:
  `frameworkVersion 3.47.1`, **dartSdkVersion 3.13.1**, engine `5d53178869`.
- **Shorebird CLI: NOT installed.** `~/.shorebird` does not exist, `shorebird` is not on
  PATH, no `/opt`/`/usr/local`/snap install found. This matches the repo's own handoff:
  `.scratch/shorebird-ota/spec.md` ("Remaining (human): Shorebird account + CLI,
  `shorebird init` inside `storylite/`").
- **Repo OTA state:** `storylite/pubspec.yaml` has `shorebird_code_push: ^2.0.7`;
  `storylite/tool/patch.sh` exists but needs the CLI; **no `shorebird.yaml`/`app_id` yet**.
  Decision recorded in `docs/adr/0012-over-the-air-updates-via-shorebird.md`; docs/spec
  pin **Flutter 3.44.9 / Dart 3.12.2** as the release Flutter (the version the app
  currently builds with).
- **`shorebird_code_push` package:** latest on pub.dev is **2.0.7** (the repo's pin).
  Constraints: `sdk >=3.5.4 <4.0.0`, `flutter >=3.24.5` — no upper cap, so the package
  resolves fine under Dart 3.13.x / Flutter 3.47.x.

## SHOREBIRD SUPPORT GAP (exact versions)

- **Latest stable Shorebird CLI = v1.6.118**, published **2026-08-18** (GitHub release).
  Release notes: "🐦 **Flutter 3.47.0 / Dart 3.13.0 support**" plus Android toolchain
  hard requirements (Gradle 8.14, AGP 8.11.1, Kotlin 2.2.20 — previously warnings now
  fail; Java 17 minimum unchanged).
- The CLI pins exactly one engine revision in `bin/internal/flutter.version`:
  `cac7b89dba52c1b8086d211de9a86ad2219ea8ac` = branch **`flutter_release/3.47.0`** in the
  Shorebird Flutter fork (`api.github.com/.../flutter/git/ref/heads/flutter_release/3.47.0`
  → HTTP 200, same SHA).
- **Flutter 3.47.1 is NOT supported yet.** Branch **`flutter_release/3.47.1` → HTTP 404**
  in the fork (probed today), and v1.6.118 (Aug 18) is the newest CLI release — it shipped
  **one day before** Flutter 3.47.1 (Aug 19). Shorebird's cadence is a CLI release per
  Flutter patch line (…3.44.1→3.44.9→3.47.0), so 3.47.1 support is expected shortly, but
  does not exist as of 2026-08-21.
- Live docs agree: [Flutter Version Management](https://docs.shorebird.dev/getting-started/flutter-version)
  examples still use `--flutter-version=3.47.0`; the version-notes list ends at Nov 2025
  (3.38.0 skip). The in-repo docs dump
  (`.scratch/research/shorebird/llms-full.txt`, fetched Aug 21) says "Flutter 3.47.0
  (August 2026) is the current stable release, bundled with Dart 3.13.0" (line 8522).

## UPGRADE PATH

- CLI update: **`shorebird upgrade`** (pulls new `stable` commits; "already up to date"
  if not). Version checks: `shorebird --version`; published engines:
  `shorebird flutter versions list` (default engine marked ✓).
- **Flutter version bumps are release-only** per Shorebird FAQ: "You cannot upgrade the
  Flutter version of an existing release via a patch" — you must create a **new store
  release**; thereafter patches are built with the new release's Flutter. This matches
  ADR-0012's release-vs-patch table ("Flutter version bump → new release").
- To move the base release to 3.47.1 today: **not possible** —
  `shorebird release <platform> --flutter-version=3.47.1` fails (see below). Two options:
  1. Release with `--flutter-version=3.47.0` (the latest Shorebird publishes) — engine on
     devices is then 3.47.0, not 3.47.1, regardless of the local SDK; or
  2. Wait for the next CLI release pinning 3.47.1 (expected per cadence, days not weeks).

## MISMATCH DETECTION — LOUD, AT BUILD TIME (not silent)

- `shorebird release --flutter-version=X` resolves X against the fork's
  `flutter_release/*` branches (CLI does `git fetch` then `git rev-parse
  refs/remotes/origin/flutter_release/X`). Unresolvable → **loud CLI error, exit code 70**
  (source: `release_command.dart`, v1.6.118):
  > "Version $flutterVersionArg not found. Please [open an issue] to request a new
  > version. Use `shorebird flutter versions list` to list available versions."
- **Patches never take `--flutter-version`**: the CLI looks up the exact Flutter version
  of the release being patched and builds with that engine (docs; `android_patcher.dart`).
  The machine's local Flutter (3.47.1) is irrelevant to patch builds — Shorebird uses its
  own vended Flutter from its private cache (~/.shorebird), not PATH `flutter`.
- **Device side:** patches apply only when signing identity and `shorebird_code_push`-to-
  engine compatibility hold. `shorebird_code_push` 2.0.7 requires flutter ≥3.24.5
  (satisfied by 3.47.0/3.47.1 engines). The updater verifies patch hash/signature; a bad
  patch is discarded / marked bad and the app rolls back to the previous patch or base
  release. The known *silent* failure is **version-metadata mismatch** (store/CI bumping
  build number), not a Flutter version mismatch.
- Watch-out: publishing a release requires the Android toolchain floors of v1.6.118
  (AGP 8.11.1 / Gradle 8.14 / Kotlin 2.2.20) or the build now fails.

## RISK LEVEL (upgrade app to 3.47.1 while keeping OTA)

**LOW–MEDIUM, with one hard blocker on the immediate path:**
- Upgrading the local SDK to 3.47.1 is safe for dev/build/web/test (web is OTA-free).
- You **cannot yet create a Shorebird release on the 3.47.1 engine** (hard blocker, loud
  error). Until Shorebird publishes 3.47.1, releases must pin 3.47.0 (devices run the
  3.47.0 engine) or wait.
- Dart drift: machine compiles with Dart 3.13.1, Shorebird patch/release builds use 3.13.0
  (3.47.0 pin). Code or dependencies requiring >3.13.0 would fail Shorebird builds
  (loudly). Low probability between .0/.1 patches.
- `shorebird_code_push` 2.0.7: no constraint issue (≥3.24.5).
- Existing-release patching (3.44.9): unaffected — the CLI still supports 3.44.9 and
  patches any published release with its exact engine.

## Sources

- Latest release + notes: <https://github.com/shorebirdtech/shorebird/releases/tag/v1.6.118>
  (API: `api.github.com/repos/shorebirdtech/shorebird/releases/latest`)
- Release list (cadence): <https://github.com/shorebirdtech/shorebird/releases>
- Live docs — Flutter Version Management: <https://docs.shorebird.dev/getting-started/flutter-version>
- Docs snapshot (in-repo): `.scratch/research/shorebird/llms-full.txt` (upgrade @
  "Keeping Shorebird up to date"; Flutter FAQ @ lines 2308–2320; updater/rollback @ 4021,
  6239, 6397)
- `shorebird_code_push`: <https://pub.dev/packages/shorebird_code_push>
- CLI source (v1.6.118): `release_command.dart` `resolveTargetFlutterRevision` +
  error text; `shorebird_flutter.dart` (`resolveFlutterRevision`,
  `getRevisionForVersion`); `bin/internal/flutter.version` =
  <https://raw.githubusercontent.com/shorebirdtech/shorebird/v1.6.118/bin/internal/flutter.version>
- Fork branch probes: `api.github.com/repos/shorebirdtech/flutter/git/ref/heads/flutter_release/3.47.0`
  (200, `cac7b89dba`) and `.../flutter_release/3.47.1` (**404**)
- Repo context: `docs/adr/0012-over-the-air-updates-via-shorebird.md`,
  `.scratch/shorebird-ota/spec.md`, `storylite/pubspec.yaml`