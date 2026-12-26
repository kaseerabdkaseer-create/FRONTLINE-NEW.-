# FRONTLINE  — Phase 02 Identity Implementation

**Branch:** `rebuild/phase-02-identity`  
**Baseline:** 1.18.0 · Godot 4.8  
**Status:** Source implementation complete; Godot 4.8 CI passed (448 tests, 0 failures); Android 1.19.0 APK exported, validated and published. Physical-device review remains pending.

## What changed

### Original identity
- Replaced the detailed dark shield/radar launcher emblem with a simpler warm-ivory/gold/olive mark: a prominent F monogram over a fictional tracked industrial carrier.
- Updated the Android adaptive foreground and background vector assets to match the same identity.
- Added an original field-guide character illustration on the main menu. The image is a compact project-generated asset placed on the matching warm-ivory field.

### Opening sequence
- Changed the splash from a dark radar-only reveal to a warm daylight palette with quiet terrain layers and fine grid details.
- Added a particle sequence: a constellation forms the F, rotates into position, then transitions to the non-armed industrial carrier silhouette.
- Reveals the original emblem and gold-accented FRONTLINE title after the particle transformation.
- Shortened the timed reveal to 6.4 seconds and retained the skip button and immediate-finish hook required by automated tests.
- Preserved the original splash audio cue and phased status text, now localized in Arabic and English.

### Main menu and deployment
- Rebuilt the home panel with warm ivory surfaces, graphite text and restrained gold emphasis.
- Added the field-guide illustration and a localized caption.
- Kept the local commander profile flow intact.
- Kept Continue hidden unless a valid local save is present.
- Preserved New Operation, Training, Settings, language switching and Exit actions.
- Applied the matching light palette to the three-step deployment wizard, field-manual panel and dedicated settings pages.
- Kept landscape layout behavior and Arabic RTL / English LTR switching.

## Files touched

- `scripts/frontline_splash_screen.gd`
- `scripts/frontline_start_screen.gd`
- `scripts/frontline_menu.gd`
- `scripts/frontline_settings_screen.gd`
- `scripts/frontline_locale.gd`
- `assets/branding/frontline_icon.svg`
- `assets/branding/frontline_adaptive_foreground.svg`
- `assets/branding/frontline_adaptive_background.svg`
- `assets/branding/frontline_guide_character.jpg`
- `project.godot`
- `tests/rts_system_smoke.gd`
- `docs/ASSET_LICENSES.md`
- `docs/FRONTLINE_REBUILD_ROADMAP.md`
- `README.md`

## Regression coverage added

The existing integration suite now also checks:
- The F particle-mark sequence is present in the splash screen.
- The new field-guide character asset exists and is shown by the main menu.
- The home menu, settings frame and deployment wizard use the light palette.
- Existing startup, skip, local profile, Continue visibility, settings and deployment-wizard flow checks remain active.

## Validation still required

- Godot 4.8 headless import/resource parsing.
- The full RTS system integration suite.
- Main-scene smoke run.
- Android export and APK archive validation.
- Visual inspection on a phone and desktop.
- Real-device touch, memory, heat and sustained-FPS measurements.

Godot 4.8 import, all 448 integration tests and the main-scene smoke run passed in GitHub Actions. A separate Android build workflow will export the 1.19.0 debug-signed APK after merge. Physical-device touch, visual readability, heat and sustained-FPS checks remain outstanding.


## Published Android handoff

- Release: https://github.com/kaseerabdkaseer-create/FRONTLINE-NEW.-/releases/tag/frontline-1.19.0
- APK: `FRONTLINE-1.19.0-debug.apk`
- Size: 36,688,918 bytes
- SHA-256: `e38840f02d119d2557b7ccd6492a5fffdf3749fe7240fd09cc40d5d9b5e1225a`

The package is debug-signed and intended for direct device testing. Real Android touch/visual/performance/thermal verification has not yet been performed.


## Branding format update — 26 December 2026

The original SVG launcher and adaptive-layer artwork listed above has been superseded. The active application, Android launcher and splash now use raster PNG/JPG art under `assets/branding/`, following the user's explicit preference for rendered image artwork rather than vector logos.
