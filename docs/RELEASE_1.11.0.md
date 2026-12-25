# FRONTLINE 1.11.0 — Expanded Theatre and Cinematic Onboarding

## Player journey
A shorter animated brand splash leads to a simple home screen, a local-only commander profile, New Operation and Continue. The deployment wizard separates theatre selection, fictional faction/command division and the operation briefing into three stages. No online account, password or cloud identity is introduced.

## Campaign continuity
Active operations autosave every 45 seconds. Continue restores the saved theatre, mission, command profile, opponent difficulty, resources, structures, units, queues, exploration and construction progress. Save schema 9 migrates former 16×16 exploration masks to the new 24×24 grid.

## Theatre and exploration
- 1400×1400 terrain plane; 552×552 playable coordinate field.
- Navigation grid expanded to 221×221 at 2.5 world units per cell.
- 24×24 fog grid, rendered as one MultiMesh rather than 576 independent scene nodes.
- Twenty cullable forest belts assembled from batched trunks, tiered canopies and understory.
- Two additional remote resource deposits per theatre, hidden until explored and then marked on the minimap.
- Brighter terrain/backdrop palette, longer atmospheric horizon, extended camera zoom and higher HUD type sizes.

## New operation opening
Frontier Survey now begins with 260 Alloy, 130 Energy, one Command Post, one Workshop, two Surveyors and one Engineer. It begins without a pre-built Extractor, Generator or combat army; players discover deposits and build the supply chain step by step.

## Validation boundaries
This build is a debug-signed Android handoff. CI runs Godot import, the RTS integration suite, main-scene startup and APK export. Device-specific touch, frame pacing, memory and thermal performance still require physical-device testing.


## Camera-edge coverage and settings contrast

- The terrain plane now extends to 1,400×1,400 world units and the backdrop to 1,500×1,500 so camera movement at the theatre boundary and maximum zoom does not reveal a black void on wide displays.
- The settings shell and navigation surfaces use a lighter deep-teal palette that matches the deployment screens instead of near-black panels.
