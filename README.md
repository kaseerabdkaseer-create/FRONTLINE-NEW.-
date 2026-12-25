# FRONTLINE

An original near-future real-time strategy game for Android and desktop, built with Godot 4.8 stable.

**Android handoff milestone: 1.0.0**  
Package: `com.aaage.frontline` · Landscape orientation · ARM64

## Game systems

- Three operations with distinct objectives, time limits and starting conditions.
- Eight original unit roles, specialist production, upgrades and a three-rank General progression.
- Alloy and Energy economy, finite resource deposits, Supply Convoys and Relay capture.
- Single and group selection, contextual orders, formations, attack-move, repair, rally points and minimap.
- Grid-based navigation around blocked structures, rival composition adaptation and fog of war.
- Victory, defeat, timeout scoring and a match report.
- Arabic RTL and English LTR interface localization.

## Android build

The Android export preset is `export_presets.cfg`. GitHub Actions imports the project, runs the RTS regression suite, exports the ARM64 APK, validates the APK archive and publishes the handoff build as a GitHub Release.

The direct-install APK is debug-signed for device testing and sharing. It is not a Play Store-signed package. A separate physical-device pass is still required for touch accuracy, sustained frame rate, heat, memory and gameplay balance.

## Controls

Desktop: left-click selects, blue left-drag selects groups, Shift modifies selection, right-click issues contextual orders, right-drag pans the camera, and the mouse wheel zooms.

Android: tap selects, tap the ground to issue the selected order, drag and pinch control the battlefield camera. The project is configured for landscape.

## Production references

- [Game design](GAME_DESIGN.md)
- [Production policy](docs/GAME_PRODUCTION_POLICY.md)
- [Art direction](docs/ART_DIRECTION_BIBLE.md)
- [Playtest guide](docs/PLAYTEST_GUIDE.md)
- [Project-local agent skills](.agents/skills/README.md)

FRONTLINE uses an original visual identity and fictional setting. The current 3D environment and vehicle forms are procedural; the 1.0.0 handoff does not claim authored AAA asset quality.
