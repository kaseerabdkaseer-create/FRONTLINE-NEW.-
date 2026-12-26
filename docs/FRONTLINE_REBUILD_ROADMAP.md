# FRONTLINE — Six-Phase Rebuild Roadmap

**Baseline:** FRONTLINE 1.29.0 · Godot 4.8 · Android landscape + desktop  
**Planning branch:** `rebuild/phase-01-design-foundation`  
**Phase 01 status:** Design foundation documented  
**Phase 02 status:** Source implementation and automated CI complete; physical-device visual/touch acceptance pending  
**Phase 03 status:** Source implementation merged into `main`; 459/459 Godot integration tests passed; Android 1.20.0 APK exported and published; physical-device interaction acceptance pending  
**Phase 04 status:** Merged into `main` and published as Android 1.21.0; 515/515 Godot integration tests passed; physical-device interaction acceptance pending  
**Phase 05 status:** Implemented, merged and published as Android 1.22.0 on 26 December 2026; Godot 4.8 import, 527 integration tests, main-scene smoke and Android APK export all passed; physical-device visual/touch/performance acceptance pending  
**Important:** This roadmap describes the intended rebuild. A documented target is not a claim that its feature is already implemented.

## 1. Product direction

FRONTLINE will keep its own near-future industrial identity. The visual ambition is a large, detailed, readable 3D strategy world: broad terrain, substantial base buildings, recognizable vehicles and infrastructure, clear resource feedback, and a polished command interface.

Command & Conquer: Generals is used as a high-level reference for the feeling of scale, aerial readability, base composition, a compact command area, a minimap and visible funds. Clash of Clans' village editor is a reference for the clarity of moving, rotating and reorganizing structures. Neither game's protected art, assets, names, exact screen layouts, maps, sounds or text will be copied.

The game is designed for landscape Android first, while preserving comfortable desktop mouse and keyboard interaction. The overall interface is light and warm rather than a black full-screen theme.

## 2. Current baseline audit

The 1.20.0 project now includes:
- A live 3D opening/menu sequence, local commander profile, Continue/New Operation flow, settings and Arabic/English UI.
- Five theatres and five operations.
- A two-resource economy: Alloy and Energy; finite deposits; Extractors; Surveyor supply runs; Relay-linked income; upkeep; and expandable storage.
- Contextual command panels and an isolated guided training scenario.
- Procedural 3D buildings, terrain dressing and vehicle models, plus synthesized menu and interface audio.

Known gaps relevant to this rebuild:
- The current economy does not document a separate Credits wallet or an actual market with buy/sell transactions. Those are new proposed systems.
- The current project has no documented full base-layout editor comparable to the requested move/rotate/reorganize experience.
- Much of the current 3D art is procedural. It should not be advertised as finished AAA-quality bespoke art.
- Some existing modular model assets still need their original source and redistribution rights confirmed.
- The central gameplay runtime remains large and should be separated gradually into clearer systems; avoid a risky all-at-once rewrite.
- Physical Android touch, sustained frame rate, heat and memory still require device verification.

The published 1.19.0 release was the baseline for Phase 03. Phase 03 has since been merged into `main` as 1.20.0 source; the Android handoff package is published only after the release workflow succeeds.

## 3. Six phases

### Phase 01 — Product, visual and systems foundation
**Deliverables**
- This roadmap, the visual/economy specification and the screen-flow specification.
- A reference interpretation for Generals-style scale and readable RTS composition.
- Original palette, typography, model-scale tiers, camera and asset-quality gates.
- An explicit economy contract covering Credits, Alloy, Energy, market buying/selling, building salvage and transaction feedback.
- Screen hierarchy, architecture boundaries, risks and measurable acceptance criteria.

**Exit gate:** The design documents agree with one another; current features and future proposals are clearly distinguished; no runtime behavior is claimed as implemented.

### Phase 02 — Identity and player journey
**Implemented and automated CI validated; physical-device visual review remains pending**
- Refine the original FRONTLINE emblem and launcher icon for clear recognition at small sizes.
- Create the opening animation: a constellation of moving points forms an F, resolves into an original tracked industrial-carrier emblem, then reveals the gold FRONTLINE title.
- Build a polished first-launch screen with Continue only when a save exists, New Operation as the clear primary action, and compact Training, Settings and Exit choices.
- Add the illustrated guide/commander character and a bright, live 3D background scene.
- Finish the deployment flow, language handling, and responsive Arabic RTL / English LTR behavior.

**Exit gate:** Every opening/menu route works; Continue has correct empty-save behavior; splash can finish or be skipped safely; menu text and actions remain readable on phone and desktop. Automated checks must pass before this phase is marked complete.

### Phase 03 — Field camera and command experience
**Source implementation merged; automated Godot checks passed. Physical-device acceptance remains open.**
- Expanded the minimap touch area to 292×148 logical pixels and enabled continuous tap/drag camera navigation on mouse and touch.
- Added touch-pointer ownership so a second finger does not unexpectedly take over a minimap drag.
- Changed the on-screen center action to frame the selected unit, group or facility, while retaining a Command Hub fallback when there is no selection.
- Increased the three camera-control hit targets to 48 logical pixels and connected the camera sensitivity preference to drag panning.
- Added Arabic/English instructions for minimap navigation and status feedback for selection focus.
- Preserved the existing battlefield single-finger pan, deliberate long-press marquee selection, two-finger pan/zoom, desktop keyboard/edge-scroll/wheel controls, selection rings and contextual command deck.
- Added regression coverage for minimap drag events, control hit areas, translations and selection-centering behavior.

**Exit gate:** Automated PR and main-branch checks pass; on-device confirmation is still required for touch ergonomics, gesture separation, RTL layout, actual screen reach and sustained performance. No physical-device test is claimed yet.

### Phase 04 — Base editing, production and economy
**Merged and released in 1.21.0; automated CI passed. Physical-device review pending.**
- Added a dedicated layout-edit mode for completed friendly facilities, with grid snapping, valid/blocked footprint preview, 90-degree rotation, confirm/cancel rollback, and save-persistent position/rotation. Command Hubs remain fixed.
- Added a separate 1,000-Credit wallet for standard operations and an offline exchange for Alloy/Energy.
- Added visible quantity controls, per-100 unit quotes, stock-aware bounded pricing, purchase/sale validation, and a local recent-transaction ledger.
- Added migration from earlier save files to schema version 12, preserving prior resources and assigning the standard starting Credits balance only when the legacy save has no wallet field.
- Added Arabic/English UI copy and regression checks for the market, editor and persistence.

**Follow-on work (not included in 1.21.0)**
- Add dedicated base-layout presets and multi-building reorganization tools if physical-device testing confirms the current single-building editor is comfortable.
- Consider delivery contracts, building salvage and additional production-cost feedback.
- Review balance and price progression after observing how the Credits exchange behaves in longer operations.

**Exit gate:** The 1.21.0 automated gate passed: the PR validation and main-branch Android workflow completed, 515/515 integration tests passed, the main scene smoke test succeeded, and the Android APK was published. Physical-device touch and performance acceptance remain open.

### Phase 05 — 3D art, environment and audio
**Implemented and published in 1.22.0; automated CI and Android export passed. Physical-device review pending.**
- Replace priority placeholders with original, licensed, production-ready models.
- Build large, layered buildings and readable vehicle/support-machine silhouettes using consistent materials and surface detail.
- Add close/gameplay/distant LODs, shared material atlases, environmental dressing, lighting and restrained atmospheric effects.
- Improved original interface, ambient and construction-start feedback audio.
- Added two large procedural industrial landmarks outside the central travel lanes.
- Profiled import, gameplay regression and main-scene startup in the automated Godot 4.8 workflow; physical-device performance measurement remains open.
- Replaced active app, launcher and splash identity references with raster PNG/JPG artwork; legacy SVG files remain unused source assets.
- Replaced the near-black lower command deck and selection/action surfaces with warm ivory panels, gold borders and high-contrast petrol buttons.
- Published Android 1.22.0 as a debug-signed handoff APK after the full Android export workflow succeeded.

**Exit gate:** Automated validation and Android export passed. Physical-device visual, touch, memory, thermal and sustained-performance reviews remain pending; no claim of AAA-quality art or device-ready performance is made.

### Phase 06 — Training, progression and release
**Implemented for the 1.23.0 release candidate; automated acceptance pending.**
- Retained the existing isolated guided training path for camera, selection, construction, resource logistics, production and movement.
- Added persistent local career progression: lifetime match, win, loss and draw totals, plus the most recent ten match reports.
- Added Arabic/English career statistics to the end-of-match summary.
- Stored career data separately from operation saves, preserving existing schema-12 save compatibility.
- Added automated checks for career persistence, result-total consistency and bounded history size.
- Prepared Android 1.23.0 (version code 35); automated Godot and Android gates must pass before publication.
- Physical-device touch, accessibility, RTL, memory, thermal and sustained-performance checks remain external acceptance items.

**Exit gate:** Passed automated Godot 4.8 import, 533/533 RTS integration tests, main-scene smoke, Android export, APK artifact upload and GitHub release publication. Physical-device touch, accessibility, visual, memory, thermal and sustained-performance acceptance remains pending.

## 4. Production rules

1. **Large forms first:** map composition and building silhouettes come before small surface decoration.
2. **Readable at gameplay zoom:** details that disappear at normal camera distance do not justify extra mobile cost.
3. **Original identity:** references inform design principles only; all FRONTLINE artwork, text, names and layout decisions remain original.
4. **License before import:** record source, author, license and redistribution terms before adding any third-party asset.
5. **One feature slice at a time:** implement, test, review and then continue to the next slice.
6. **No unsupported quality claims:** screenshots, device measurements and asset provenance are required for performance or quality claims.
7. **Fictional and abstract presentation:** keep gameplay presentation stylized and non-graphic; avoid real-world operational or weapon detail.

## 5. Phase 01 acceptance checklist

- [x] Confirmed repository baseline and preserved the published 1.18.0 release.
- [x] Audited existing art, UI, economy and production documents.
- [x] Reviewed public Generals screenshots as visual references.
- [x] Defined the light industrial palette and large-model readability targets.
- [x] Specified the proposed Credits market separately from the existing Alloy/Energy economy.
- [x] Specified the screen flow and six-phase implementation order.
- [x] Recorded asset-license, performance and architecture risks.
- [x] Phase 01 design foundation documented and reviewed.
- [x] Phase 02 identity and opening flow implemented in source and automated CI validated; handset review pending.
- [x] Phase 03 camera/minimap/selection improvements implemented and merged; 459 integration tests passed on the PR, and Android 1.20.0 was published.
- [x] Phase 04 base editor and offline Credits exchange implemented, merged and published as 1.21.0; 515 integration tests passed.
- [ ] Physical Android device review for Phase 02, Phase 03, Phase 04 and Phase 05 visual/touch/performance acceptance.

**Phase 01 is a documentation/design milestone.** Phases 02–06 have source implementations and automated validation; physical phone verification remains separate. Phase 05 is published as 1.22.0. Phase 06 is complete in source and published as Android 1.23.0; physical-device verification remains the outstanding acceptance item.


## 6. Release 1.25.0 — clearer battlefield and compact phone HUD

- Replaced the visible 24-by-24 square fog overlay with one continuous ground-plane mask using filtered alpha, while preserving the existing exploration grid and enemy visibility rules.
- Reduced the main surface mesh to one plane because the terrain shader uses fragment noise and does not displace vertices.
- Moved the minimap and camera controls into a floating upper-right cluster so they no longer occupy the lower command deck.
- Shortened the mobile command deck, made the selection readout scrollable, and added a viewport-aware layout that restores more detailed panels on desktop.
- Changed the resource rail to the light ivory palette with dark, higher-contrast resource labels.
- Automated acceptance covers the fog plane, terrain surface, phone viewport layout and desktop layout. Physical-device touch and performance checks remain pending.


## 7. Release 1.26.0 — export-safe splash artwork

- Replaced runtime raw-image decoding of the splash JPG with Godot's imported `Texture2D` resource loading. This ensures the artwork is part of the exported Android package rather than relying on the source file being present at runtime.
- Strengthened the splash regression check to require the exact imported texture resource path.
- Synchronized the project version, Android version code, export filename, and Android workflow release/tag checks to 1.26.0 / versionCode 38.
- Automated Godot validation and Android export are required before publication. Physical-device splash visibility remains a separate check.


## 8. Release 1.27.0 — cinematic golden-particle title sequence

- Added the two supplied title artworks as imported WebP resources, preserving the original scenes while correcting the upload's actual image format.
- Rebuilt the splash sequence: scattered gold particles gather into the crisp FRONT LINE wordmark, reveal the cinematic logo scene, then transition to the Arabic title artwork as a full-screen tap-to-continue cover.
- Added a second original synthesized sound cue for the two artwork transitions; the existing splash sting remains at the particle reveal.
- The final artwork waits for a tap, click or Enter/Space before revealing the existing start menu. The start screen and operation flow remain unchanged.
- CI checks asset import paths, the particle wordmark, title-card readiness, audio cue availability, all RTS regressions, main-scene startup and Android export. Physical-device appearance/audio review remains required.


## 9. Release 1.28.0 — distinctive theatre landmarks

- Added one original, map-specific skyline setpiece to Relay Plateau, Frostline, Redstone and Greenbelt: an industrial overwatch gantry, a sensor observatory dome, an excavation derrick and a bioresearch pavilion.
- Harbor District retains its existing cargo-vessel, quay and crane skyline.
- New setpieces are scenery-only MeshInstance3D assemblies. They add no collision bodies, do not change navigation or resource/objective placement, and have detail shadows disabled to limit mobile rendering cost.
- Regression tests verify each new landmark's identity, perimeter placement, layered geometry, no-collision contract and disabled detail shadows.
- Project version 1.28.0 / Android versionCode 40. Device visual and sustained-performance acceptance remains pending.


## 10. Release 1.29.0 — mobile clarity, economy and facility handling

- Added an in-match Economy Guide with Arabic/English explanations for Alloy, Energy, Relay income, Credits and Trade Exchange.
- Added the original Trade Exchange facility. When complete, it sells up to 1.25 surplus Alloy per second at the live Market quote, retains at least 160 Alloy, respects market stock and the Credits wallet cap, and does not operate in guided training.
- Added a two-tap facility dismantle action with partial resource recovery. The Command Hub is protected; unfinished facilities return a smaller fraction, and construction markers are removed with the facility.
- Added a commander portrait and speech-bubble instructions to the guided training overlay. It uses existing local text and a short UI confirmation cue; it does not claim voice acting or recorded speech.
- Added a batched soft contact-shadow layer for buildings and ground units, refreshed at a limited cadence with no extra shadow-casting pass.
- Added shared foundation rails, access markers and status lamps to procedural facility signatures, plus a unique Trade Exchange model.
- Improved unit movement with eased acceleration and arrival braking, and class-specific turning rates. The existing tap-ground movement order remains the primary mobile action and now has clearer on-screen instruction.
- Removed the duplicate home-screen logo while retaining the Android launcher icon. The Android system splash uses a transparent icon image to avoid repeating the mark before the in-game cinematic.
- Project version 1.29.0 / Android versionCode 41. CI and physical-device acceptance are separate gates; touch feel, visual quality, audio level and sustained performance still require handset review.
