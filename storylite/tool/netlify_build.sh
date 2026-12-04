#!/usr/bin/env bash
# Bootstrap Flutter on Netlify and build the web target.
#
# Netlify's current build image (ubuntu-22.04) does not ship Flutter — only the
# legacy ubuntu-20.04 image did — so this downloads the pinned SDK before
# building. Mirrors AGENTS.md: `flutter build web --release --wasm`.
#
# Runs from the `storylite` base directory (see netlify.toml).
set -euo pipefail

FLUTTER_VERSION="${FLUTTER_VERSION:-3.47.1}"
FLUTTER_ROOT="$HOME/flutter"
ARCHIVE="$HOME/flutter.tar.xz"

if [[ ! -x "$FLUTTER_ROOT/bin/flutter" ]]; then
    echo "==> Downloading Flutter ${FLUTTER_VERSION}..."
    curl -fsSL --retry 3 -o "$ARCHIVE" \
        "https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_${FLUTTER_VERSION}-stable.tar.xz"
    tar xf "$ARCHIVE" -C "$HOME"
    rm -f "$ARCHIVE"
fi

export PATH="$FLUTTER_ROOT/bin:$PATH"

flutter config --no-analytics
flutter build web --release --wasm \
    --dart-define=CATCH_API_KEY="${CATCH_API_KEY:-}"