# FRONTLINE 1.13.0 — Field Logistics & RTS Readability

## Gameplay
- Surveyor units can be assigned to discovered finite Alloy fields through the Gather / Supply Run command.
- Surveyors collect up to 120 Alloy, automatically return to a friendly Command Hub or completed Warehouse, unload into the shared resource bank, and resume the selected field while it still has stock.
- One starting Surveyor is assigned a nearby discovered field when one is visible; the second remains available for reconnaissance.
- Surveyor cargo is shown on the unit readout and represented by visible field crates. Resource-field reserves update as cargo is collected.
- A full resource bank prevents unloading; the hauler waits at the drop-off until capacity is available.
- Supply-run orders, cargo amount, field index and collection state persist in save schema 11. Existing save schemas 1–10 remain loadable.

## Interface
- Added a dedicated Gather / Supply Run command to the Surveyor/Infantry command page.
- Tapping a discovered deposit with a selected Surveyor assigns the supply route; desktop players can also use the explicit Gather mode.
- The match HUD now reports current factory production, percent complete, remaining seconds, queue size, active supply routes and total cargo in transit.
- The Operations panel includes a logistics progress card.

## Audio
- Added a distinct synthesized supply-delivery confirmation cue. Existing mixer buses and local volume preferences are preserved.

## Reference principles
The broad RTS lessons taken from Command & Conquer: Generals are contextual command panels, clear selection/group feedback, visible construction/production progress, minimap-led map reading and resource logistics. FRONTLINE retains original names, setting, world, unit roles, UI styling and synthesized audio.

## Validation
- Godot 4.8 headless import and script parse.
- RTS systems integration tests, including supply-route collection, finite-reserve depletion, return-to-base unloading, resource credit and save-schema compatibility.
- Main-scene smoke run.
- Android ARM64 debug APK export and archive validation.

Physical-device controls, frame pacing, memory use, sustained-session heat and final rendered presentation still require testing on the target phone. The APK is debug-signed for direct testing, not Play Store publication.
