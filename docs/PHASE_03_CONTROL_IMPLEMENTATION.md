# FRONTLINE — Phase 03: Field Controls

**Release target:** 1.20.0  
**Engine:** Godot 4.8  
**Platforms:** Android landscape and desktop  
**Scope:** camera navigation, minimap interaction, selection focus and battlefield touch targets.

## Implemented

- Expanded the in-field minimap touch surface from 244×138 to 292×148 logical pixels.
- Added drag navigation to the minimap. Tapping or dragging now emits a world-space camera destination; Android touch is tracked by pointer index so a second finger does not take over the active map drag.
- Added a localized minimap tooltip explaining tap-and-drag navigation in English and Arabic.
- Changed the on-screen center command to focus the selected unit, selected group or selected facility. When nothing is selected it falls back to the friendly Command Hub.
- Increased camera-control button hit areas to 48 logical pixels.
- Connected the existing camera-speed preference to drag panning, so the Controls setting affects touch and desktop drag consistently.
- Added bilingual status feedback for selection-centering.

## Existing controls retained

- One-finger battlefield drag pans the camera.
- A deliberate long-press followed by a drag draws the unit-selection marquee.
- Two-finger gestures pan and zoom.
- Desktop edge scroll, WASD/arrow keys, right-drag panning and wheel zoom remain available.
- Selection rings, health readouts, contextual command pages, quick commands and control groups remain unchanged.

## Automated verification

The Godot integration suite now checks:
- minimap minimum touch size and localized usage hint;
- mouse drag across the minimap emits successive world-space camera targets;
- the camera control row exposes three touch-sized controls;
- centering the current selection frames the selected unit rather than always jumping back to base;
- both added localization keys resolve in the language dictionary.

The Android workflow also performs project import, full RTS regression tests, main-scene startup smoke, APK export validation and release publication.

## Device testing still required

Automated headless tests cannot establish actual phone ergonomics, touch latency, thermals or frame rate. A physical-device pass is still required for:
- one-finger pan versus long-press selection;
- two-finger pinch and minimap dragging near screen edges;
- Arabic RTL placement and right-hand/left-hand reach;
- readability and usable map area on the user's display.

No real-world vehicle, weapon or tactical behavior is added by this phase; the work is limited to interface navigation and abstract game selection.
