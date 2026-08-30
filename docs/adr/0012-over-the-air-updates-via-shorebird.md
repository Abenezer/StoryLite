# Over-the-air updates via Shorebird (amends ADR-0001)

The app is in an active preview with near-daily changes. Rebuilding and reinstalling
StoryLite on every preview device after every commit does not scale, so the installed
platforms (Android, iOS, macOS, Windows, Linux) get Dart-code updates over the air with
Shorebird code push. This decision **amends ADR-0001** — the "no network calls in V1"
doctrine — with exactly one permitted network call, and pins the release-vs-patch boundary
for the preview phase.

## Why Shorebird, and what it covers

Shorebird's platform feature-support matrix lists **Dart Code Patching (OTA) as supported
on Android, iOS, macOS, Windows, and Linux** — desktop OTA is current, first-class
functionality, not a beta. Its mechanism patches only Dart code inside an installed app:
app code, generated code (including drift generated code and app_localizations), and
pubspec dependencies whose native parts are unchanged. Native code, asset files (fonts,
images), and Flutter engine/version changes are **not** patchable and require a new release.

This decision deliberately does not use Shorebird (or any OTA) for **web**: the web build
is already live and is updated by redeploying `build/web` as static files — no service
needed, and Shorebird does not support web anyway.

## Amendment to ADR-0001: one permitted network call

ADR-0001 says the app is a pure local store with no network calls in V1. That doctrine
stands for **business data** — no sync, no cloud backend, no telemetry, ever, in V1. It is
amended to permit exactly one exception in the running app: the **Shorebird updater's patch
check on launch**. That check runs on a background thread, is non-blocking, fails silently
and retries next launch when offline, and never reads or writes business data. Alongside it,
a second, setup-time exception exists — one-time phone verification during onboarding
(ADR-0017). Everything else the offline-first doctrine forbids remains forbidden.

This exception is recognized in the platform manifests: the release AndroidManifest gains
`android.permission.INTERNET` (previously debug/profile-only) so the updater can reach
Shorebird's servers on release builds.

## One release, daily patches

Preview distribution model: install **one base release** per platform (sideloaded APK for
Android, zipped `shorebird release windows` output for Windows), then ship every daily
change as a **patch**. The pubspec version is not bumped for daily patches — a new release
is a manual, deliberate act, reserved for changes that are not patchable:

- **Drift schema migrations** are Dart code and therefore *technically* patchable, but a
  patch that runs a migration and then gets rolled back (or crashes mid-migration) strands
  a device with a database whose schema its code cannot read — and with no server to rescue
  it, that device is bricked until manual reinstall. So **schema changes are release-only**.
- Native code, asset/font changes, and Flutter version bumps are release-only by Shorebird's
  mechanics.

Update strategy is the updater default: check on launch in a background thread, apply on
next launch. No mandatory update gate at login (a shop with no internet must never be locked
out mid-shift) and no manual check button; Settings shows read-only build info via
`shorebird_code_push` (app version + current patch number), which is web-safe through a
conditional-import stub.

## Windows packaging constraint

Shorebird has **no documented MSIX/installer story** for Windows today: the docs-issue to
document MSIX packaging (#2801) is open, and packaging a Shorebird Windows build with Inno
Setup is known to break patching (#3324). The founder has stated there is no informed
recommendation and a first-party packaging product is likely a year away. Therefore the
Windows base install is a **zipped exe folder**; installer packaging is deferred until
Shorebird documents a working path.

## Rolling back

A bad patch is rolled back with a single Shorebird console/CLI action; devices pick up the
previous patch on next launch. Because patches are Dart-only and schema changes are
release-only, a rollback can never leave a device's database incompatible with its code —
the prerequisite that makes rollback safe.

## Android signing

Release builds previously signed with debug keys (repo TODO). Shorebird patches apply only
to builds signed with the same identity as the installed release, so a dedicated release
keystore is wired in and kept out of git (repo already ignores `*.keystore`).

## Why not alternatives

- **Web redeploy only** — works for web (and is used), but gives installed platforms
  nothing.
- **Store/TestFlight channels** — review latency per build; unusable for near-daily preview
  iteration, and desktop has no store channel in play.
- **Manual reinstall per build** — the status quo; does not scale past a few devices.
- **Self-hosted patch server** — Shorebird's free tier (5,000 patch installs/month) already
  covers the preview at $0; self-hosting buys nothing here.

## Status

Accepted. Implementation tracked in `.scratch/shorebird-ota/spec.md`.