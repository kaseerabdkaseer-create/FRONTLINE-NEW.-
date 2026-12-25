# FRONTLINE 1.7.1 — Theatre deployment and content polish

## What changed

- Each of the four supported theatres now defines its own player and rival base start positions in addition to Relay and resource-deposit coordinates.
- The initial structure formations, starting units, rally marker and navigation targets move with the selected theatre. This prevents a map from changing its scenery and objectives while leaving both armies at the same default spawn.
- The map catalog and deployment tests now check four distinct site/resource/base layouts.
- The Greenbelt integration test confirms its unique Relay coordinate, both base positions and instanced canopy.
- The asset register documents the Kenney City Kit Suburban and Quaternius Ultimate Nature Pack CC0 sources, identifies project-generated scenery, and flags the modular re-exports whose exact source archive still needs a separate provenance check.

## Verification

The CI pipeline must pass Godot 4.8 import, the RTS system suite, main-scene startup smoke, Android configuration and APK archive validation before the 1.7.1 APK is considered ready. A CI pass does not replace physical Android testing for touch accuracy, sustained frame pacing, memory and temperature.
