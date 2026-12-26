# FRONTLINE 1.18.0 — Contextual Command Deck and Interactive Training

## What's new
- Player-facing command tabs are hidden. The internal eight command pages remain available and are switched contextually by the selected unit or facility.
- The empty command area no longer presents a full catalogue. Operations and General use compact shortcuts.
- Selecting an Engineer reveals construction options; selecting a Surveyor reveals its supply action; selecting a Workshop or Hangar reveals the matching production page.
- Added Workshop construction and Surveyor production access in the Workshop panel.
- Added a replayable, skippable interactive training scenario with a single Engineer and a calm opening. It teaches camera control, construction, resource extraction, production and issuing a movement order.
- Tutorial state is isolated from ordinary operation saves and does not autosave or overwrite/load a regular match.

## Validation
- Godot 4.8 headless import and RTS integration suite: see the linked GitHub Actions run.
- Main scene smoke run and Android APK archive verification: see the linked Android build run.
- Real Android device touch, performance and thermal testing remain separate and have not been claimed.

The Android handoff APK is debug-signed for direct device testing and sharing. It is not a Play Store-signed package.
