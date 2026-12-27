# FRONTLINE — Unreal implementation status

Updated: 27 December 2026

## Project direction

FRONTLINE is being rebuilt as a new, independent Unreal Engine 5.9 RTS project. The Godot project on `main` is preserved as an archive/reference only. No GDScript implementation is being carried into Unreal; gameplay systems are being rewritten in C++ under `Unreal/`, with a new original identity and temporary engine-native blockout visuals.

## Implemented source foundations

- Unreal project descriptor, C++ runtime module, game/editor targets, game mode, player controller, camera pawn and HUD.
- Mouse and touch input: single selection, drag marquee, shift-add, one-finger camera pan, two-finger pan/zoom, mouse-wheel zoom, camera focus on the Command Hub.
- Four control groups, stop/hold commands, Line/Column/Wedge movement formations, context commands for abstract attack/repair, and per-building rally points.
- Unit roles: Surveyor, Engineer, Sentinel, Bulwark, Aegis, Vanguard, Skyguard and Wraith. Three veterancy ranks with experience earned through abstract engagement/repair and saved locally.
- Authoritative Credits/Alloy/Energy economy, capacity limits, market inventory, atomic buy/sell transactions and a bounded recent transaction ledger.
- Finite Alloy deposits, a Surveyor cargo/delivery loop, Generator energy production, Extractor output, building upkeep, Warehouse capacity, Relay income and optional automatic surplus Alloy sale at a Trade Exchange.
- Grid placement validation, footprints, building costs/construction, move/rotate, dismantling and partial salvage.
- Per-facility production queues, queue cancellation/refund, progress, rally points and General-rank production bonuses. A first-pass touch/mouse production panel now shows Workshop-only or Hangar-only unit recipes, a scrollable unit catalogue and the live queue.
- General ranks, Command Points, one-time first-capture Relay rewards and a capacity-checked Supply Convoy. A touch/mouse General panel exposes promotion costs, rank/speed, convoy rewards and disables unavailable actions.
- Relay ownership/contested state, two-of-three hold objective, Command Hub disabled victory condition and a first rival objective director.
- Abstract integrity for buildings/units, Engineer repair and abstract target-engagement commands. These are game-only integrity mechanics, not real-world weapon detail.
- Grid-based Fog of War with current vision and persistent discovered cells, minimap filtering and clickable minimap camera focus.
- Versioned local SaveGame schema (v1): economy and market ledger, General progression/rewards, buildings and construction/rally state, unit orders and integrity, Surveyor cargo, finite deposits, Relay ownership, production queues and discovered fog cells.

## Verification that has actually succeeded

- GitHub Actions runner inspection: Linux hosted runner, approximately 4 CPU cores, 15 GiB RAM and 86 GiB free disk at the time checked.
- The runner exposed Android SDK/NDK/CMake packages.
- Unreal 5.9 source metadata and the narrow set of .NET BuildTool prerequisites were accessed successfully.
- UnrealBuildTool C# assembly compilation succeeded once on the hosted runner. A later CLI help invocation hit a runtime formatting error; the check was changed to report assembly compilation separately from CLI startup.
- An automated source-contract workflow checks the project descriptor, expected source files, local includes, generated-header order and contracts for input, economy, logistics, construction, production, General progression, Relays, integrity, Fog of War, HUD and local saving.

## Not yet verified or delivered

- The Unreal C++ game module has **not yet been compiled against a complete Unreal Engine installation**.
- The Unreal Editor/game has **not yet been launched** in a runtime environment.
- There is **no playable build and no Android APK yet**.
- The blockout actors still use basic engine meshes; final original 3D assets, lighting, animation, sound and polished menus are not finished.
- The current UMG market, build, production and General panels are first-pass functional interfaces; their visual polish, responsive layout and complete interaction tests remain future work. Tutorial, career/results screens, Arabic/English localization, advanced obstacle navigation, multiplayer, extended campaign content and save migration beyond v1 also remain future work.
- Save/load code has not been runtime-tested. Attack/repair target actor references intentionally restore as idle; production queue progress and other persistent fields are represented in the v1 schema but still need in-engine verification.

## Safety and scope of the cloud workflow

- All work is isolated on `unreal-cloud-migration` and draft PR #18. Do not merge it into `main` until the Unreal project compiles and a playable build is verified.
- No paid cloud service is enabled. GitHub-hosted CI is being used for limited diagnostics.
- The workflow still needs a complete, licensed Unreal build environment before it can create a real game build and Android package.


## Systems added after the initial status entry

- Three unit veterancy ranks, experience gain through abstract engagement/repair, limited movement/impact bonuses and local persistence.
- Grid-based Fog of War (56×56), live vision from friendly units/buildings/owned Relays, persistent exploration, minimap filtering and screen overlay.
- Click/tap minimap camera focus.
- Touch/mouse Market widget with single-lot Alloy/Energy buys and sells backed by the authoritative economy; visible market stock, capacity, price and failure reason.
- Touch/mouse Build catalogue, building placement preview, grid validation, rotation and confirm/cancel controls. The preview is non-operational, excluded from placement collision checks and saving, and can be moved by touch before confirmation.
- Scrollable Workshop/Hangar production panel, queue progress, cancellation/refund and visible Production HUD action (P shortcut).
- General command panel for rank promotion and one-point supply convoy (J shortcut), with unavailable actions disabled.
- HUD objective panel shows friendly/rival Relay counts and operation victory/defeat result.
- HUD information for General rank/Command Points, power shortage, selected unit veterancy/integrity and construction/integrity state. Relay counts for both teams and a clear victory/defeat banner are visible when the operation ends.
- Save validation rejects unsupported schema versions and saves from a different map; temporary placement previews are not saved.
- Touch cancel cleanup and unified Escape handling for build/market panels.

The market/build/production/General panels, touch placement flow and logistics distances are covered by the source-contract workflow. These checks validate source structure and expected features only. No Unreal C++ game-module compile, runtime launch or APK has been confirmed.
