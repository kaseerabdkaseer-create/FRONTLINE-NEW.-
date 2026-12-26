# FRONTLINE 1.14.0 — Cinematic identity update

## What changed
- Replaced the letter-based launcher artwork with an original radar-and-command-emblem identity.
- Updated Android adaptive foreground, background and monochrome icon layers to match the new emblem.
- Rebuilt the first-launch intro as a full-screen cinematic reveal with a moving radar sweep, horizon silhouettes, a brief amber signal flare, animated logo/title, progress bar and skip control.
- Kept the intro skippable and preserved the existing timed progression and start-screen handoff.
- Added a short original UI confirmation cue during the logo reveal, using the game's existing synthesized sound system.

## Verification
- Godot import and the RTS integration suite run in GitHub Actions before APK publication.
- Android APK is debug-signed for direct device testing, not Play Store distribution.
- Physical-device rendering, sound and performance still require a device test.
