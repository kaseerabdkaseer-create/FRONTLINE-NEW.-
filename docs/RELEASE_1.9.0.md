# FRONTLINE 1.9.0 — Frontier Survey & Field Logistics

## New long-form operation
- Added Frontier Survey, a 45-minute operation focused on discovering the map and rebuilding an economy before the rival becomes active.
- The opening begins with a Command Post, a Workshop and a small Surveyor/Engineer crew; the player must establish power and extraction before scaling up the base.
- The rival remains inactive during the seven-minute survey opening, and match victory cannot trigger until that opening phase has passed.

## Exploration
- Added a persistent 16×16 battlefield fog grid. Unseen terrain is obscured, discovered terrain stays dimly remembered, and visibility updates as the survey crew moves.
- Neutral Relay sites and finite deposits are hidden until discovered.
- The minimap uses the same exploration mask, so it no longer reveals the whole map at first glance.

## Economy and construction
- Added a Warehouse facility. Each completed Warehouse adds 1,600 to both Alloy and Energy storage capacity.
- Added visible building progress, a construction-site ring and percentage display.
- Engineers accelerate nearby facilities; incomplete facilities do not generate resources, produce units or charge upkeep.
- Save schema 8 preserves warehouse placement, construction progress and explored map cells.

## World and interface
- Expanded the playable ground plane, navigation bounds, minimap scale and distant environmental details.
- Increased terrain surface detail with layered weathering, sediment, gravel and damp patches.
- The Operations panel now explains Extractors, Generators, Relays, Warehouses and Engineer-assisted construction.
- The five existing theatres and current combat framework remain in place; this milestone focuses on exploration, logistics and world presentation.

## Validation
- The Godot integration suite checks exploration fog, long-form mission setup, warehouse capacity, construction progress and save/load schema 8.
- Android handoff still requires a successful Godot import, test run, main-scene smoke check and APK export.
