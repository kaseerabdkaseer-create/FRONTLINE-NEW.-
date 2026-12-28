# FRONTLINE — Unreal Rebuild Contract

**Date:** 27 December 2026  
**Target engine:** Unreal Engine 5.9  
**Targets:** Android landscape first, Windows desktop second  
**Implementation rule:** rebuild the game systems in new Unreal C++; do not port the Godot runtime or copy its scene/script structure.

## Product decision

The Godot implementation is retired as the production direction. Its source, documentation and test history are retained only as a feature reference and recovery archive. The new Unreal project is an independent implementation. It keeps the broad RTS feature set but may change the map presentation, art, interface composition, balance, names and progression so the new game has its own identity.

The target is a readable, large-scale near-future industrial RTS. Public RTS titles may inform genre-level ideas such as base expansion, unit roles, resource logistics, minimaps and objective control. No protected maps, assets, interface layouts, dialogue, sounds, unit designs or exact game data are to be copied.

## Feature preservation inventory

The following systems are required because they exist in, or are explicitly specified for, the earlier FRONTLINE project. The inventory is a target specification, not a claim that the Unreal rewrite already implements them.

### 1. Player journey and profiles
- Skippable cinematic start.
- Local commander/profile identity.
- New Operation and Continue (Continue appears only when a valid local save exists).
- Theatre selection, command profile, briefing, difficulty and deployment.
- Settings for language, sound, display and controls.
- Training, field manual, pause, results and return-to-menu flow.
- Arabic RTL and English LTR.

### 2. Battlefield camera and input
- RTS aerial camera with bounded pan and zoom.
- Desktop: left-click select, double-click same-type select, drag marquee, Shift add/toggle, right-click move/attack/context action, right-drag camera pan, wheel zoom, keyboard camera movement, home-base focus and four control groups.
- Android: tap to select, tap ground to move, short drag to pan, long-press marquee, two-finger pan/zoom, minimap tap-to-focus and UI-first touch routing.
- Blue selection marquee, selected-unit rings, destination marker and clear input ownership.
- Camera and selection input must never turn a missed UI tap into an unintended battlefield order.

### 3. Units and orders
- Original unit roles: Surveyor (recon/logistics), Engineer (construction/repair), Sentinel (field combat), Bulwark and Vanguard (heavy ground roles), Aegis (support), Skyguard (air defence), Wraith (air unit).
- Select, move, attack, structure attack, attack-move, stop, hold, return-to-base, gather/supply run, repair, rally and formation orders.
- LINE, COLUMN and WEDGE destination patterns.
- Acceleration, arrival braking, class-specific turning and role-aware command availability.
- Control groups, health, veterancy, unit status and persistent queues/orders.
- Full obstacle-aware pathing, local avoidance and formation spacing are explicit quality gates; a simple straight-line movement prototype is not considered feature-complete.

### 4. Economy and resource logistics
- Alloy, Energy and fictional offline Credits.
- Generators provide Energy; Extractors draw from finite deposits; Relays add income and objective value.
- Energy consumption/upkeep, resource storage limits and capacity expansion via Warehouses.
- Surveyors discover and harvest finite Alloy fields, carry bounded cargo, automatically return to a valid friendly drop-off and wait safely when storage is full.
- Extractors remain passive income; Surveyor runs remain a deliberate logistics choice sharing the same deposit reserve.
- Trade Exchange buys/sells Alloy and Energy for Credits, observes stock/capacity, has a buy/sell spread and updates balances atomically.
- Market UI must show balance, stock, unit price, quantity, total, resulting balance, confirm/cancel and a transaction ledger.
- Completed Trade Exchange can automatically sell surplus Alloy while retaining the configured reserve; training disables passive market activity.
- No real-money purchases, cash-out or real-world financial value.

### 5. Building, production and layout
- Command Hub, Workshop, Generator, Extractor, Relay beacon, Bastion, Research Lab, Hangar, Warehouse and Trade Exchange, plus any support facilities confirmed by the current content inventory.
- Construction from a valid builder or command source, resource cost preview, placement ghost, footprint validation, construction progress and completion feedback.
- Production queues, ETA/progress, rally points and facility-specific production choices.
- Completed eligible structures can be moved on a grid, rotated in fixed steps, confirmed or rolled back; the Command Hub stays fixed.
- Optional completed facilities can be dismantled for a visible partial Alloy/Energy recovery; the Command Hub is protected.
- Save/load must preserve exact positions, rotations, HP, queues and transaction state.

### 6. Map, objectives and tactical information
- Five original theatres: Relay Plateau, Frostline, Redstone, Greenbelt and Harbor District.
- Three Relay objectives, finite resource deposits, remote caches, roads, cover zones and original map landmarks.
- Discovery/fog of war, unit vision, hidden rival contacts, minimap and camera viewport indicator.
- Main victory routes: hold two of three Relay stations for the configured continuous hold duration, or disable the rival Command Hub.
- Objective indicators, contest state, capture progress, route information and operations summary.

### 7. Rival AI and progression
- Rival tactical director assigns stable capture, escort, guard, support, assault and air-defence roles.
- Rival adapts production only to threats it can legitimately observe.
- Secured quiet Relays retain a guard while surplus units redeploy; visible pressure keeps defenders committed.
- General progression: three ranks, production speed bonus, Command Point capacity, first-time Relay rewards and Supply Convoy.
- Veterancy: three ranks, visible status and modest bonuses for surviving/contributing.
- Optional objectives, local career totals and a bounded recent match-report history.

### 8. Training, saving and release
- Separate guided first-match scenario with a deliberate small starting base.
- Teach camera, selection, first building, resource feedback, second facility, unit production, movement and one clear objective.
- Skip/replay controls; tutorial progress persists separately and does not corrupt ordinary operation saves.
- Local save/load with explicit schema versioning and migrations.
- Pause/resume, results, career summary and release checks.
- No feature is called complete until code, automated tests and the relevant visual/device acceptance gate exist.

### 9. Art, interface and audio
- Original near-future industrial world, monumental readable buildings, role-distinct vehicles, roads, deposits, Relay landmarks and layered terrain.
- Warm daylight, pale mineral terrain, controlled olive/teal/gold accents and original material language.
- Bright, clean, compact contextual HUD: top resource rail, wide battlefield, minimap, contextual command deck, collapsible information/market drawer.
- 48 dp minimum primary touch targets; responsive short-landscape and desktop layouts.
- Arabic RTL / English LTR and readable resource numbers.
- Original UI feedback, ambience and construction/command cues; no placeholder audio presented as final voice/music.
- Asset provenance and redistribution rights must be recorded before external art enters the project.

## Unreal architecture boundaries

| Unreal module/system | Responsibility |
|---|---|
| `AFrontlineRTSCameraPawn` | Bounded top-down camera movement, zoom and focus |
| `AFrontlinePlayerController` | Pointer/touch routing, selection, groups and command dispatch |
| `AFrontlineUnit` | Unit identity, health, orders, movement state and role data |
| `AFrontlineBuilding` | Building identity, footprint, construction and damage state |
| `UFrontlineEconomySubsystem` | Authoritative balances, income/upkeep, storage and atomic market transactions |
| `UFrontlineBuildSubsystem` | Placement validation, construction costs, grid snapping, move/rotate and salvage |
| `UFrontlineProductionSubsystem` | Facility queues, costs, progress and rally points |
| `UFrontlineLogisticsSubsystem` | Resource fields, Surveyor cargo, drop-offs and finite reserves |
| `UFrontlineObjectiveSubsystem` | Relay ownership, capture/hold timer and victory state |
| `UFrontlineFogSubsystem` | Discovery and visibility state |
| `UFrontlineRivalDirector` | Role assignment, objective pressure and visible-threat response |
| `UFrontlineSaveGame` + save service | Versioned local persistence and migrations |
| UMG screen layer | Menu, deployment, contextual HUD, minimap, market, pause, tutorial and results |

The simulation is authoritative in C++/subsystems. UI reads state and sends validated commands; it never edits resource totals or world state directly.

## Implementation order

### Slice 1 — playable RTS foundation
- Camera pawn with tactical pan, zoom and map bounds.
- Selectable units, single/multi-select and blue marquee.
- Context move orders and visible movement status.
- Input ownership boundaries for UI vs world.
- Development blockout map with a few friendly and rival units.
- Automated source/compile checks.

### Slice 2 — resource economy
- Economy subsystem with Credits/Alloy/Energy, capacity, income and upkeep.
- Finite resource deposit actors and Surveyor cargo/delivery state.
- Testable market transactions and ledger.

### Slice 3 — construction and production
- Building data definitions, footprint/grid, construction progress and placement validation.
- Workshop/Hangar queues, production ETA and rally order.
- Layout editing, rotation, rollback and salvage.

### Slice 4 — combat and objectives
- Attack, structure attack, repair, support effects, health and damage.
- Relays, capture/contest/hold and win/loss states.
- Pathfinding, formation movement, fog of war, minimap.

### Slice 5 — rival AI and progression
- Tactical director, role assignment and counter selection.
- General, Command Points, veterancy, career and optional objectives.
- Save/load and migration coverage.

### Slice 6 — complete player journey and production quality
- Menu/deployment/tutorial/results/settings.
- Full Arabic/English localization and UMG responsive layouts.
- Original production art/audio, map landmarks and LODs.
- Android and Windows packaging, sustained performance and device acceptance.

## Acceptance and truth policy

- Godot is the historical feature source only. The new runtime is written independently in Unreal C++.
- The original `main` branch is preserved. Unreal work stays isolated on `unreal-cloud-migration` until the new project has a verified build.
- The scaffold check proves only that expected files exist. A successful UBT compile proves only the build tool. A successful project compile proves only that the C++ project builds. A playable test requires an actual generated map/package and a launched runtime.
- Android APK export, physical touch, frame pacing, memory and thermal performance are separate acceptance gates.
- Do not claim completion, AAA quality, full AI, pathfinding or Android compatibility without the corresponding evidence.
