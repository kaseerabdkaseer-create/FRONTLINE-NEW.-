# FRONTLINE 1.16.0 — Visual Foundation and Expanded Theatre

## Visual work
- Enlarged the nine facility silhouettes with individually modelled roof structures, service towers, ventilation, radar details, gantries, tanks and other identifying geometry.
- Separated structure and unit art roots from the logical nodes that drive selection, health, pathfinding and simulation; artwork can grow without moving selection anchors.
- Increased field-unit model scale and preserved wheel/rotor animation references.
- Expanded the theatre bounds to 680 × 680 world units and kept the minimap, fog grid and navigation grid aligned.
- Added outer forest sectors and increased environmental depth, shadow distance and atmospheric fog range.
- Enlarged and smoothed camera zoom steps.
- Kept the building inspection card backed by a dedicated 3D preview viewport rendering the selected structure model.

## Interface and audio
- Retained larger start/menu typography and touch targets from the previous visual pass.
- Added distinct original cues for facility completion and production readiness, with a slightly richer synthesized ambient bed.
- Kept the first-run cinematic splash, radar sweep, original title sting and skippable flow.
- Restored the valid original vector app icon and matching adaptive Android icon layers; removed the malformed temporary raster icon.

## Verification
- Godot import, RTS integration tests, main-scene smoke run and Android export must all pass in CI before APK publication.
- The APK is debug-signed for direct device testing and is not Play Store production-signed.
- Physical phone touch, GPU performance, thermals and audio remain to be checked on the actual device.
