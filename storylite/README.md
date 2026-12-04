# storylite

The Flutter application for **StoryLite** — offline-first store management for small retail
businesses.

See the [project README](../README.md) for the concept, architecture, and rationale, and
[`AGENTS.md`](../AGENTS.md) for engineering boundaries.

## Quick start

```bash
flutter pub get
flutter run
```

```bash
# Web, with the cross-origin headers SQLite-Wasm requires
flutter run -d chrome --web-port=8080 \
  --web-header=Cross-Origin-Opener-Policy=same-origin \
  --web-header=Cross-Origin-Embedder-Policy=require-corp
```

```bash
# Verification
dart analyze lib/
flutter test

# After editing lib/core/database/tables.dart
dart run build_runner build
```
