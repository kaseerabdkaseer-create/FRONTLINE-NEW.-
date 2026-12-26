# FRONTLINE 1.17.0 — Repair Audit and UX Direction

**Status:** Phases 1–4 are implemented and verified on `main`. FRONTLINE 1.18.0 was built and published on 2026-12-26. Godot 4.8 validation and the Android build workflow both passed.
**Inspected baseline:** `main`, Godot 4.8, Compatibility renderer, Android landscape + desktop.
**Purpose:** Track the audit findings, verified camera/map repair, and remaining UX work.

## Executive decision

Keep Godot 4.8 for the next repair slices. The present blockers are onboarding, camera framing, command presentation, scene scale/readability, and tightly coupled implementation—not proof that the engine cannot deliver the target. Re-evaluate the Mobile renderer only after a controlled renderer comparison on target devices. Do not migrate to Unity 6 as a first response to UX and art-direction problems.

The product goal is an original, mobile-first 3D RTS with the clarity of a classic contextual-command RTS. Reference games are design studies only; do not copy their logos, faction names, art, models, audio, maps, exact layouts, or proprietary assets.

## Repository facts observed

- `project.godot` identifies Godot 4.8 and GL Compatibility.
- The active runtime is primarily implemented in `scripts/main.gd` (about 6,046 lines on the inspected revision), with separate menu, splash, locale, audio, minimap, map, navigation, effects, and settings scripts.
- The current HUD creates eight TabContainer pages: BASE, INFANTRY, VEHICLES, AIR, COMMAND, UPGRADES, OPERATIONS, and GENERAL. The later command-deck rebuild still embeds this TabContainer. This explains why the battlefield presents too many choices at once.
- The top HUD currently includes Alloy, Energy, network ownership, unit count, and match timer. A separate objective banner also occupies the top area.
- The command deck contains a minimap, selected-object information, quick commands, and the eight-page command tab. Quick-command buttons are 40 px high in this implementation, below the project's own 48 dp target.
- The fixed command deck reserves about 228 px plus margins at the bottom. Its map and selection columns use fixed widths, which can constrain responsive layout on shorter/smaller viewports.
- The "training" action opens the written field manual. It does not currently run a step-by-step playable tutorial.
- The current player opening base is already populated with a Command Hub, Workshop, Generator, Bastion, Extractor, two Surveyors, Engineer, Sentinel, and Aegis. It is not the requested minimal first-time teaching setup.
- The rival also starts with a prebuilt base and a small force.
- The battlefield camera is orthographic. Phase 2 now starts each operation focused on the player's Command Hub at zoom size 36, with limits 22–220; the five theatre layouts place bases roughly 200–258 world units apart after layout scaling. Nearby starting resource deposits move with their respective bases, while the three Relay objectives stay central and remote caches remain in the outer theatre. The map bound remains 340 in each direction, so the playable square is about 680 world units. The camera clamp still uses an approximate projected footprint and needs a later dedicated pass.
- Unit selection, same-type double tap, long-press selection rectangle, one-finger camera pan, two-finger pinch/pan, minimap camera jumps, health bars, selection rings, group commands, local save/load, A* grid routing, fog of war, economy, production and a rival AI already exist.
- The current movement and formation implementation still needs real-device validation for pathing, crowd spacing, responsiveness and camera/input conflicts.
- The current app icon is a detailed shield/radar/abstract-industrial emblem with numerous fine lines, rings, glows and small internal shapes. It does not read immediately as a distinct vehicle/game silhouette at launcher-icon size. The adaptive icon repeats the same emblem language. Redesign the icon set as one bold, instantly recognizable original silhouette with clean negative space and fewer tiny details.
- Current models use substantial procedural geometry. The project includes licensed city/nature assets, but the modular export source is not fully verified in the license register. Do not add or redistribute assets whose source and license cannot be established.

## Phase 2 implementation — camera and theatre spacing

## Phase 2 verification

- Godot 4.8 import and resource parse: passed.
- RTS integration suite: **398 passed, 0 failed**.
- Main scene smoke run: passed with no script/resource errors.
- Android import, integration suite, export configuration and main-scene smoke run: passed.
- Android APK export and archive validation: passed.
- Published release: [FRONTLINE 1.17.1 — Android Handoff](https://github.com/kaseerabdkaseer-create/FRONTLINE-NEW.-/releases/tag/frontline-1.17.1).
- APK: `FRONTLINE-1.17.1-debug.apk` (36,901,669 bytes; SHA-256 `13f5f9f60971c662a21fd54056a1f4dbcbe2f760994a464b6d390570e23707f4`).
- Physical Android device testing remains outstanding; CI cannot establish actual touch feel, frame rate, thermals or visual composition on a phone.

- [x] New operations open with the RTS camera focused on the player's Command Hub, not the midpoint of the map.
- [x] The default camera size is 36; close/far limits are now 22 and 220 and are applied to wheel, pinch, focus and legacy saved zoom values.
- [x] All five map layouts move the two starting bases to opposite flanks and relocate their nearby resource deposits accordingly. The central Relay sites and remote caches are retained.
- [x] Regression coverage checks the Greenbelt base coordinates, their separation, and the opening camera framing.
- [ ] Camera clamping still needs a more exact projected-view calculation and visual confirmation on real Android devices.
- [ ] The contextual HUD and the separate guided first-match tutorial remain future phases; this slice does not replace the eight-tab HUD or the existing skirmish roster.

## What the Generals reference teaches

Review of the original game manual and interface imagery supports these design principles:

1. Keep the battlefield as the largest visual area.
2. Keep the minimap distinct and consistently placed; use it for location context, not as another menu.
3. Use a single contextual command area whose contents change with the selected unit or structure.
4. Building placement is a clear sequence: select the construction unit, choose one available structure, preview a placement location, then confirm or cancel.
5. Selecting a production structure reveals only the unit/upgrade options associated with that structure.
6. Keep the production queue visible as a separate status element, not mixed with unrelated controls.
7. Make current resources and power readable without filling the whole screen with secondary statistics.
8. Explain the first base-development loop through a playable tutorial rather than a manual that the player must interpret.

Reference sources consulted:
- Generals manual, screen and command bar overview: https://manualzz.com/doc/7410743/command-and-conquer-generals-user-manual
- Generals manual, construction, contextual command window, production queue, minimap: https://manualzz.com/doc/38915109/command-and-conquer-generals-video-game-uk-manual
- Generals control reference: https://strategywiki.org/wiki/Command_%26_Conquer%3A_Generals/Controls
- Interface reference image gallery: https://www.cncgeneralsworld.com/generals/screenshots?image=ss074

These are references for design principles only. FRONTLINE will use a distinct layout, visual identity, original copy, icons and game systems.

## Repair priorities

### R0 — App icon and first impression
- Design a new original icon with one bold, recognizable unit/command silhouette.
- Remove small text, fine radar grids and nested emblem detail that disappear at launcher scale.
- Prepare the full Android icon family: standard launcher icon, adaptive foreground, adaptive background and monochrome.
- Test at small rendered sizes, not just at 512 px.
- Keep splash and menu identity consistent with the new icon.

### R1 — Camera and battlefield framing
- Start the gameplay camera over the player's Command Hub rather than the center between both bases.
- Make the headquarters occupy a strong, readable portion of the screen and keep a nearby worker/unit visible.
- Establish practical close/far zoom bounds; do not permit the camera to drift into a useless map-wide view.
- Clamp the camera using the actual projected view footprint, not only an approximate unrotated extent.
- Increase starting-base separation and create meaningful travel space between the two bases.
- Preserve a large contiguous playable map, while dressing all visible regions with purposeful terrain/landmarks and clear routes. A larger ground plane alone is not a larger playable map.
- Scale signature structures and the selected unit's readable silhouette after their logical footprints, selection hit areas, navigation blockers and camera framing are accounted for.
- Ensure no pale/empty placeholder regions or out-of-bounds gray areas are visible.

### R2 — Contextual battle HUD
- Remove the eight visible command tabs from the player-facing battlefield.
- Keep a slim top strip with the primary resource, energy/power and pause.
- Keep the minimap in a fixed, readable area and show the camera viewport.
- Show a compact selected-unit/structure card: identity, icon or miniature, health, role and concise status.
- Show only the actions relevant to the selected item. With nothing selected, do not show a shopping catalog.
- Construction unit: buildable infrastructure only.
- Command Hub: only its real profile/production/management actions.
- Barracks or infantry producer: infantry options only.
- Vehicle workshop: vehicle options only.
- Hangar: aircraft options only.
- Use an icon grid with clear labels, costs, queue progress and a human-readable reason for disabled options.
- Preserve all current gameplay systems behind the new UI while migrating one command group at a time.
- Use safe-area-aware responsive containers. Minimum effective touch targets are 48 dp; test 2400×1080 as well as shorter landscape screens.
- Make all Arabic labels localizable and right-to-left. No unexplained tiny English codes in the gameplay view.

### R3 — First-match opening and base-development tutorial
- The first learning scenario is deliberately separate from the full skirmish preset.
- Begin with one Command Hub, one builder, one nearby abstract supply source, simple starting funds, and a calm safe opening area.
- Do not expose a build menu before the player selects the relevant unit or building.
- Teach one action at a time with a sentence, directional highlight, short animation and a skip control.
- Suggested learning flow: camera pan/zoom → select builder → choose and place the first economy/power structure → see the resource indicator change → build the next essential facility → produce a basic unit → select it → issue a move order → finish with a simple fictional objective.
- Delay the rival's first visible pressure until the player has completed the first guided steps.
- Explain the purpose of the current objective in one clear sentence at all times.
- After the tutorial, offer the ordinary skirmish flow. Do not force tutorial prompts on returning players who already completed it.
- Store tutorial progress locally and permit replay from Training.

### R4 — Art and scale gate
- Build a contained visual test scene before replacing every asset.
- Required subjects: one original tracked vehicle, one original infantry silhouette, one recognizable facility, and a representative terrain patch.
- Use authored/verified licensed assets where suitable; keep a provenance and license record.
- Avoid declaring models AAA or photorealistic without authored asset quality, materials, animation, rendered captures and device profiling.
- Use layered stylized-realistic art with high silhouette contrast and restrained ground detail. Increase signature building scale, but preserve strategic map readability.
- Add LODs only after the actual hero and gameplay silhouettes are approved.

## Technical implementation discipline

- Keep runtime simulation, UI presentation, input routing, camera control, tutorial state and content data separable.
- Introduce small data resources for unit/building display metadata, costs and unlock requirements. Do not rewrite the entire 6,000-line runtime at once.
- Preserve current save compatibility; add a schema migration only when new tutorial/base state needs one.
- Use focused tests for the tutorial flow, contextual command visibility, placement preview, touch input routing, camera bounds and selection.
- Keep a known-good commit/build before each repair slice.
- Run the existing Godot import and RTS smoke suite after each integrated change.
- A headless test does not prove visual clarity, touch feel, Android performance, thermals or device compatibility.
- Measure on target phones. Treat 30 fps sustained as the minimum preview goal and 60 fps as a stretch target depending on device class.

## Acceptance checks

- A new player understands where their base and builder are immediately.
- The player can select the builder, understand the first available action, place the first required structure and see the game react.
- No eight-tab shopping menu appears when nothing is selected.
- Selecting a facility changes the contextual command area to only its relevant options.
- The headquarters and first unit are readable at the default camera view.
- The enemy base is not crowded against the player's base.
- The minimap has a useful size and clearly shows terrain, friendly/hostile markers and the current viewport.
- No controls or text are clipped at 2400×1080 or supported shorter landscape ratios.
- The first tutorial can be completed or skipped and replayed.
- No claim of device frame rate or real-device input quality is made without measured evidence.

## Phase 3 — Contextual command HUD

- [x] Keep the eight internal command pages for backward-compatible action wiring, but hide the category-tab bar from the battlefield.
- [x] Show a contextual heading and action area for the selected Command Hub, Engineer, Surveyor, Workshop, Hangar, research facility or selected unit group.
- [x] Hide the quick-command strip until a mobile unit/group is selected; keep Operations and General reachable through compact shortcuts.
- [x] Add Workshop construction and expose Surveyor production in the Workshop page.
- [x] Keep action controls at touch-sized heights and preserve the existing localization/RTL path.

## Phase 4 — Guided first-match training

- [x] Launch Training as a separate sandbox operation, not as the written manual.
- [x] Begin with one Command Hub, one Engineer, no active rival units and a controlled resource reserve.
- [x] Guide the player through camera movement, Engineer selection, Generator, Extractor and Workshop construction, Surveyor production, Surveyor selection and a simple move order.
- [x] Use highlighted contextual actions, a moving world marker and a step-by-step instruction panel.
- [x] Provide a skip path back to the home screen and an option to replay Training from the deployment wizard.
- [x] Keep tutorial autosaves disabled and block normal save/load actions during the sandbox so ordinary operation saves remain untouched.
- [ ] Physical Android visual/touch validation remains outstanding.

## Verification and release

- Godot 4.8 import and resource parse: passed.
- RTS integration suite: **441 passed, 0 failed**.
- Main scene smoke run: passed with no script/resource errors.
- Android import, integration suite, export configuration and main-scene smoke run: passed.
- Android APK export and archive integrity validation: passed.
- Published release: [FRONTLINE 1.18.0 — Android Handoff](https://github.com/kaseerabdkaseer-create/FRONTLINE-NEW.-/releases/tag/frontline-1.18.0).
- APK: `FRONTLINE-1.18.0-debug.apk` (36,922,149 bytes; SHA-256 `8c2fe28ec564c83884240f3a77e3641bb882a9167f2f8df4103d3e0ce1328db5`).
- Physical-device frame rate, touch feel, thermals and final visual composition remain unverified.

**Phase 1–4 conclusion:** Camera/map repair, contextual command presentation and a separate guided onboarding loop are now implemented in Godot 4.8. The next visual priorities remain the new launcher icon and a contained art test scene; do not claim device performance without a measured device pass.
