# FRONTLINE 1.8.0 — Harbor & Command Systems

## New theatre
- Harbor District is now a fully playable fifth map, not only a preview concept.
- Added three distinct Relay positions, three finite resource deposits and separated base deployments.
- Added coastal water strips, quays, piers, container stacks, large cargo cranes, dock lighting and a distant cargo vessel.
- Port scenery is decorative and deliberately has no collision bodies, preserving the existing pathfinding lanes.

## Economy and rival strategy
- Rival generators now contribute to the rival's unified field reserve.
- The rival director can invest in unclaimed deposits and additional generator capacity when it has enough reserves.
- Expansion choices are budget-gated and covered by decision and live-construction regression tests.
- Low player Energy now produces a rate-limited tactical alert rather than repeatedly spamming sound.

## Audio and interface
- Added original synthesized cues for selecting units, issuing orders, objective changes, low-energy warnings and match results.
- The deployment briefing now stacks its two information panels on narrow landscape screens while keeping the desktop two-column layout.
- The map selector, preview, Arabic/English localization and save-load map allow-list now include Harbor District.

## Validation scope
- Regression coverage includes all five theatre layouts, Harbor geometry markers, rival economic decision policy and an actual rival expansion tick.
- Android and desktop builds remain on the existing Godot 4.8 pipeline.
