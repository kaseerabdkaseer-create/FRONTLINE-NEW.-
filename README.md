# FRONTLINE

An original near-future real-time strategy game for Android and desktop, built with Godot 4.8 stable.

**Current Android handoff release: 1.29.0**  
APK: `FRONTLINE-1.29.0-debug.apk` · Package: `com.aaage.frontline` · Landscape orientation · ARM64  
Release: https://github.com/kaseerabdkaseer-create/FRONTLINE-NEW.-/releases/tag/frontline-1.29.0

## Game systems

- Improved first-match camera framing: deployment opens over the player Command Hub at a tighter tactical zoom, with consistent close/far zoom bounds.
- Expanded the starting-base separation across all five theatres and repositioned each theatre's nearby resource fields while keeping central Relay objectives and remote caches.
- Replaced the player-facing eight-tab command strip with a contextual panel that changes its available actions for Engineers, Surveyors, Command Hubs, Workshops, Hangars and research facilities.
- Added a guided first-match training sandbox: camera controls, Engineer selection, Generator and Extractor placement, Workshop construction, Surveyor production and a movement lesson, with a skip option and no effect on ordinary saves.
- Five operations with distinct objectives and starting conditions, including the 45-minute Frontier Survey exploration/economy operation and the 18-minute Frontier Hold operation.
- Eight original unit roles, specialist production, upgrades and a three-rank General progression.
- Alloy and Energy economy, finite resource deposits, income from controlled Relays, upkeep, Surveyor supply runs with 120-Alloy cargo, Command Hub/Warehouse drop-off, Supply Convoys, engineer-assisted construction and expandable warehouse storage.
- Single and group selection, contextual orders, formations, attack-move, repair, rally points and minimap.
- Android-first mobile command layer: explicit Selection/Camera modes, targeted Attack, one-tap All Units, and four numbered squad groups with live unit counts and Save/Recall controls (1.30.0 candidate).
- Grid-based navigation, a persistent exploration shroud on the battlefield and minimap, rival economy adaptation, and expanded terrain bounds.
- Victory, defeat, timeout scoring and a match report.
- Five distinct gameplay theatres: Relay Plateau, Frostline, Redstone, Greenbelt and the fully playable Harbor District; every theatre has its own base, Relay and resource-deposit layout.
- Warehouse facilities increase both Alloy and Energy storage by 1,600 each; unfinished facilities contribute no income or upkeep.
- Added a high-detail exterior pass for tracked vehicles, specialist rovers, the VTOL aircraft and every facility: batched wheel hardware, deck plates, maintenance panels, layered cockpit and wing pieces, architectural frames, vents and service details. Visual-only; unit stats and gameplay rules stay unchanged.
- Engineers and nearby Surveyors accelerate construction, with progress and assistance state preserved in local saves.
- The selected Workshop or Hangar receives the next order directly; without a selected factory, production is sent to the least-loaded matching queue.
- General rank 2 unlocks a doctrine-specific Command Power: Atlas Logistics calls a supply airlift, Northwatch Recon performs an extended sweep, and Bastion Engineering triggers a rapid fabrication window.
- Surveyors can be assigned finite-field supply routes, gather cargo, return automatically to Command Hubs/Warehouses and visibly carry the load. One starting Surveyor is assigned a nearby discovered route when available.
- The tactical HUD reports active supply runs, cargo in transit, current factory production progress, remaining seconds and queue size.
- Rival strategy can invest in unclaimed deposits and generator infrastructure when its reserve can support expansion.
- Original synthesized tactical event cues cover unit selection, issued orders, low-energy alerts, Relay captures and match results.
- Separate Credits wallet and offline Alloy/Energy exchange with stock-aware quotes, transaction checks and local ledger.
- Grid-snapped base editor for completed friendly facilities, including rotation preview, confirmation, cancellation and save persistence.
- Arabic RTL and English LTR interface localization.
- An original cinematic boot sequence with a live battlefield camera push-in, animated radar sweep, phased system readouts and a responsive command-card layout.
- Additional batched ground weathering, gravel/scuff details, tread hardware and structure foundation fasteners for mobile-friendly scene complexity.

## First launch and local profile

The first-run sequence uses a live 3D menu camera over the existing FRONTLINE battlefield, an animated branded splash, then a local commander profile. The profile is a device-local callsign, not an online login. This preview has no account server, cloud sync, email/password sign-in or multiplayer service. Creating a profile requires explicit acceptance of the current privacy notice and preview terms; policy-version changes require renewed acceptance.

The start menu provides compact navigation for operations, the field manual, settings and legal information. Settings use dedicated Audio, Display, Controls and Language pages. Master/music/effects levels, graphics quality, camera speed, desktop edge scrolling, fullscreen/VSync on desktop, and Arabic/English localization are saved locally and applied to their corresponding systems. The menu camera has a subtle cinematic drift; deployment switches back to the top-down RTS camera.

The original menu and field ambience, interface tones, tactical event cues and distant vehicle-presence cues are synthesized in-project. This build does not claim licensed engine recordings or use realistic real-world weapon recordings.

## Phase 02 identity refresh

The ivory/gold identity, the F-to-carrier splash reveal, an illustrated field guide, and matching light deployment/settings surfaces shipped in **1.19.0**.

## Phase 03 field-control refresh

The field-control improvements in **1.20.0** enlarge the field map, let players pan by dragging inside it, make the camera sensitivity preference affect touch and mouse panning, and centre the camera on the current selection. See [Phase 03 implementation notes](docs/PHASE_03_CONTROL_IMPLEMENTATION.md).

## Phase 04 base editor and resource exchange

The **1.21.0** source update adds grid-snapped movement and 90-degree rotation for completed friendly facilities, with a green/red footprint preview and confirm/cancel behavior. It also introduces an offline Credits wallet and a stock-aware Alloy/Energy exchange with per-100 quotes, purchase/sale safeguards, and a local transaction ledger. Training disables market transactions. See [Phase 04 implementation notes](docs/PHASE_04_BASE_MARKET_IMPLEMENTATION.md).

- [Phase 02 implementation notes](docs/PHASE_02_IDENTITY_IMPLEMENTATION.md)
- [Phase 03 field controls](docs/PHASE_03_CONTROL_IMPLEMENTATION.md)
- [Phase 04 base editor and market](docs/PHASE_04_BASE_MARKET_IMPLEMENTATION.md)
- [Six-phase rebuild roadmap](docs/FRONTLINE_REBUILD_ROADMAP.md)
- [Visual scale and economy specification](docs/FRONTLINE_VISUAL_ECONOMY_SPEC.md)
- [Screen flow](docs/FRONTLINE_SCREEN_FLOW.md)

## Android build

The Android export preset is `export_presets.cfg`. GitHub Actions imports the project, runs the RTS regression suite, exports the ARM64 APK, validates the APK archive and publishes the handoff build as a GitHub Release.

The direct-install APK is debug-signed for device testing and sharing. It is not a Play Store-signed package. A separate physical-device pass is still required for touch accuracy, sustained frame rate, heat, memory and gameplay balance.

## Controls

Desktop: left-click selects, blue left-drag selects groups, Shift modifies selection, right-click issues contextual orders, right-drag pans the camera, and the mouse wheel zooms. Q selects visible combat units; E selects visible units of the selected type; H centers on the base. Ctrl+1–4 saves groups and 1–4 recalls them.

Android: tap a friendly unit or facility to select it. The command deck shows only the relevant contextual actions; Operations and General remain available through compact shortcuts. Tap the minimap to jump the camera; its frame shows the current view. A short one-finger drag pans; press for 280 ms and then drag to select a group; pinch to zoom. Production buttons show resource costs. The guided Training option teaches camera control, base construction, resource extraction, production and movement. The project is configured for landscape.

## Production references

- [Game design](GAME_DESIGN.md)
- [Production policy](docs/GAME_PRODUCTION_POLICY.md)
- [Art direction](docs/ART_DIRECTION_BIBLE.md)
- [Playtest guide](docs/PLAYTEST_GUIDE.md)
- [Project-local agent skills](.agents/skills/README.md)
- [Asset sources and licences](docs/ASSET_LICENSES.md)
- [1.13.0 release notes](docs/RELEASE_1.13.0.md)
- [1.13.0 field logistics design](docs/RTS_RESOURCE_LOGISTICS.md)
- [1.12.0 release notes](docs/RELEASE_1.12.0.md)
- [1.7.1 release notes](docs/RELEASE_1.7.1.md)

FRONTLINE uses an original visual identity and fictional setting. The battlefield combines original procedural geometry with CC0 city and nature models, shared texture atlases, and instanced foliage. Vehicle silhouettes and combat animation remain stylized original game assets rather than photorealistic scans.


## 1.11.0 — Cinematic onboarding, command briefing and expanded theatre

- Replaced the crowded first screen with an animated branded splash, a focused local commander profile, a clear New Operation action and a Continue option that appears only when a local save exists.
- Rebuilt deployment as three focused stages: theatre/region, fictional faction-command division, then operation briefing and opponent difficulty. The field guide now explains the first economic and exploration steps.
- Added local autosave every 45 seconds during active matches and Continue support for saves through schema 9, including migration of the former 16×16 exploration map.
- Expanded the playable ground and navigation field to 600×600 world units (552×552 playable area), extended camera zoom, brightened the ground palette and sky fill, and added 20 batched distant forest belts.
- Added two remote, fog-hidden resource caches per theatre. Discovered deposits appear on the minimap; an adaptive operations panel recommends the next economic or exploration step.
- Batched the 24×24 fog-of-war overlay into one MultiMesh, enlarged HUD typography and improved minimap contrast for mobile readability.
- The Frontier Survey opening now starts with 260 Alloy and 130 Energy, two Surveyors and one Engineer, and no free combat force or completed generator/extractor. The player must explore and build the economy before scaling up.

## Phase 01 — Rebuild design foundation

- [Six-phase rebuild roadmap](docs/FRONTLINE_REBUILD_ROADMAP.md)
- [Visual scale, interface and economy specification](docs/FRONTLINE_VISUAL_ECONOMY_SPEC.md)
- [Screen flow and information architecture](docs/FRONTLINE_SCREEN_FLOW.md)
