#!/usr/bin/env bash
# Ship every preview change as a Shorebird patch (ADR-0012).
#
# Distribution model: one base release is installed per platform
# (sideloaded APK / zipped Windows exe folder); every later Dart-only change
# is pushed here as a patch. Patches apply to the *installed release version*,
# so the pubspec version is NOT bumped for daily patches — a new release is a
# manual, deliberate act.
#
# Release-only (do NOT ship via this script):
#   - Drift schema migrations (a rolled-back patch must never leave a device
#     on a DB schema its code can't read — offline-first means no server
#     rescue);
#   - native code, asset/font changes, Flutter version bumps (not patchable by
#     Shorebird's mechanics).
# For those, run `shorebird release android` / `shorebird release windows`
# instead and reinstall the base build on preview devices.
#
# Smoke checklist (in lieu of a unit test — AGENTS.md):
#   1. `git status` clean and the branch contains only Dart-level changes.
#   2. `shorebird flutter versions list` shows the pinned Flutter version
#      (3.44.9 for this repo).
#   3. `shorebird patch android --release-version=X.Y.Z+n` exits 0.
#   4. `shorebird patch windows --release-version=X.Y.Z+n` exits 0.
#   5. On a preview device, verify in Settings: "Version vX.Y.Z · Patch N".
set -euo pipefail

# Resolve the repo root from the script location (tool/ is a sibling of lib/,
# android/, ...).
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

usage() {
  echo "Usage: tool/patch.sh [--release-version X.Y.Z+N]"
  echo
  echo "Pushes Dart-only changes as a Shorebird patch to Android and Windows"
  echo "preview devices. Defaults the release version to pubspec.yaml's"
  echo "version field (the installed base release must match it)."
  exit "${1:-1}"
}

RELEASE_VERSION=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --release-version)
      RELEASE_VERSION="$2"
      shift 2
      ;;
    -h|--help) usage 0 ;;
    *) usage ;;
  esac
done

if [[ -z "$RELEASE_VERSION" ]]; then
  # Extract `version: 0.0.1+1` from pubspec.yaml.
  RELEASE_VERSION="$(grep -E '^version:' pubspec.yaml | awk '{print $2}')"
  if [[ -z "$RELEASE_VERSION" ]]; then
    echo "error: could not read version from pubspec.yaml" >&2
    exit 1
  fi
fi

if ! command -v shorebird >/dev/null 2>&1; then
  echo "error: 'shorebird' CLI not found. Install it, then run" >&2
  echo "  shorebird login && shorebird init" >&2
  echo "inside $REPO_ROOT before using this script." >&2
  exit 1
fi

if ! git diff --quiet -- '*.dart' ':!lib/l10n/*.dart' 2>/dev/null; then
  echo "warning: uncommitted Dart changes detected; a patch should ideally"
  echo "target a commit. Continuing anyway (Ctrl-C to abort)."
  sleep 3
fi

echo "==> Patching installed release $RELEASE_VERSION (Android)"
shorebird patch android --release-version="$RELEASE_VERSION"

echo "==> Patching installed release $RELEASE_VERSION (Windows)"
shorebird patch windows --release-version="$RELEASE_VERSION"

echo
echo "Done. Verify on a preview device that Settings now shows"
echo "  Version v${RELEASE_VERSION%+*} · Patch N"
echo "(or in the Shorebird console: the new patch attached to release"
echo "$RELEASE_VERSION)."