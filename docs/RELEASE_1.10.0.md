# FRONTLINE 1.10.0 — Model Fidelity Pass

## Focus
A visual-quality milestone for Android and desktop. It expands the geometry and material layering of the existing fictional vehicle and facility families without changing roles, health, movement, targeting, production or economy values.

## Vehicle work
- Tracked vehicles receive denser deck plating, service seams, external utility stowage, engine ventilation, wheel-face rings, hub caps and batched fasteners.
- Each tracked vehicle turret receives its own exterior detail layer with role-specific signal panels and sensor housings.
- The Wraith VTOL receives a shaped cockpit visor, segmented wing panels, engine-rim details, landing skids, service panels and tail-fin layers.
- Surveyor, Engineer, Sentinel and Aegis support rovers receive a more finished cabin, windshield, wheel hubs, bumpers and role-specific exterior equipment.

## Facility work
Command, Workshop, Generator, Extractor, Research Lab, Warehouse, Hangar and Bastion structures receive individual architectural passes with foundations, access frames, doors, cooling fins, vents, roof panels, service pipes and signal elements.

## Performance
Repeating wheel hardware and fasteners use MultiMesh batches. Reusable mesh resources are cached by geometry dimensions. No third-party model or texture pack was added.

## Gameplay review
The existing long-form Frontier Survey operation already supports a slow opening, exploration fog, limited starting infrastructure, finite resource deposits, warehouse storage, construction progress, relay income and adaptive rival expansion. Obstacle-aware grid navigation and group formations are already part of the current code. This milestone keeps those systems and unit balance unchanged rather than adding an unrelated mechanic.

## Validation
The Android CI pipeline imports the Godot 4.8 project, runs the RTS integration suite, starts the main scene headlessly, exports the ARM64 debug APK and publishes the release. Physical-device touch, frame pacing, memory and thermal behavior still require a device-side test.
