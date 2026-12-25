---
name: frontline-game-quality
description: "Quality gates for FRONTLINE: Godot import and parse checks, gameplay regressions, Android builds, UI review, profiling and honest release evidence."
---

# FRONTLINE Game Quality

## Verification pipeline
1. Import the project after adding resources or scenes.
2. Parse-check changed GDScript.
3. Run the existing RTS systems smoke suite.
4. Boot the main scene headlessly for a bounded smoke run.
5. Export the Android debug APK and verify the release asset upload.
6. Inspect logs and workflow steps; distinguish queued, running, failed and successful states.

## Gameplay checks
- Starting resources, units, structures and Relay count are deterministic.
- Objective ownership and progress match the displayed UI.
- Production and economy reflect the authoritative game state.
- Pausing prevents simulation changes; resuming restores updates.
- Save/load restores the documented schema.
- New systems report safe defaults for missing or empty data.

## Visual and UX checks
- Capture the real scene at gameplay zoom, menu zoom and a phone-like landscape ratio.
- Check silhouette clarity, material contrast, aliasing, text legibility and HUD overlap.
- Test touch controls on a physical Android device.
- Do not call a design "polished" solely because a script parses or an APK exports.

## Performance checks
- Record device model, renderer, resolution, unit count, scene state and test duration.
- Compare frame-time samples from equivalent conditions; report median and p95, not only an average.
- Test a sustained session for memory growth, thermal slowdown and input latency.

## Release honesty
State exactly which automated checks passed. State separately whether a human reviewed a rendered capture or tested a physical phone. Never infer one from the other.
