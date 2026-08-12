# deviceId silently defaults to 1

**Status:** needs-triage
**Type:** bug

`getDeviceId` returns `1` when the `deviceId` settings row is missing
(`onboarding_service.dart:50-56`). A second device whose settings are lost would collide with
the real first device in `refNo` sequences (`DeviceSequence` is keyed by deviceId).

## Comments

_Surfaced during docs-formalization grilling (StoryLite)._
