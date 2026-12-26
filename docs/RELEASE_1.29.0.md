# FRONTLINE 1.29.0 — Mobile-first economy and usability

**Engine:** Godot 4.8  
**Targets:** Android landscape first · Desktop  
**Project version:** 1.29.0  
**Android versionCode:** 41

## Economy and building management

- Added an in-match Arabic/English Economy Guide explaining Alloy, Energy, Relay income, Credits and the Market.
- Added the original Trade Exchange facility (260 Alloy + 110 Energy). When complete, it converts up to 1.25 surplus Alloy per second into Credits at the current Market price, keeps a 160-Alloy reserve, respects available Market stock and wallet capacity, and stays disabled during guided training.
- Added a two-tap dismantle action for friendly facilities other than the Command Hub. Completed facilities return 35% of their Alloy/Energy cost; construction sites return a smaller proportional share. Construction visuals are also removed.

## Mobile play and clarity

- Repeated the tap-to-move instruction in the selected-unit panel. The existing tap-on-open-ground command remains unchanged.
- Added eased unit acceleration, braking near the destination and slower turning for heavier vehicle classes.
- Added a batched soft contact-shadow layer beneath structures and ground units. It is refreshed at a limited cadence and does not cast further shadows.
- Added shared foundation rails, access markers and status lamps to procedural facilities, plus a distinct procedural Trade Exchange model.
- Added a commander portrait and an on-screen speech bubble to the training overlay, with a short existing UI cue. No recorded speech or voice acting is included.
- Removed the duplicate FRONTLINE logo from the home screen. The Android launcher icon remains assigned; the system splash icon now references a transparent PNG.

## Validation

- Godot 4.8 import, RTS integration suite and main-scene smoke.
- Android export, APK verification and GitHub release publication.
- Physical Android appearance, touch ergonomics, audio level, frame rate, heat and memory still require device verification.
