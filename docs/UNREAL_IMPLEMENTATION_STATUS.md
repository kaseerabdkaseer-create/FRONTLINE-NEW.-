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


## Android-only, economy and mission parity work

- Unreal project target platforms are explicitly Android-only; the source-contract workflow rejects any additional platform target.
- Touch-first HUD labels no longer show keyboard shortcuts. Building placement includes on-screen Rotate and Cancel touch targets. Build, Market, Production and General panels adapt to landscape viewport height; their long catalogues/actions scroll.
- A central capacity subsystem enforces a new **40-point Army Supply ceiling** and a **24-facility global ceiling**, plus facility-specific limits. Command Hub provides 12 supply, completed Workshop +8, Hangar +6 and Warehouse +4, subject to the 40-point cap. Unit supply weights are role-based (1–4). Queue orders reserve supply before resource spending; if supply capacity later falls, over-cap queues pause instead of deleting existing units.
- The cap values are new FRONTLINE design choices. The audited Godot source did not contain one global unit/building cap. The current capacity enforcement is implemented for the friendly player production/build flow; full AI-side economy/build/queue parity is still future work.
- Facility costs and construction times now use the current Godot rules: Workshop 210/120/12s, Generator 115/85/9s, Extractor 135/45/9s, Relay 100/125/8s, Bastion 230/150/11s, Research Lab 210/135/15s, Hangar 265/170/15s, Warehouse 190/95/13s and Trade Exchange 260/110/14s (Alloy/Energy/time).
- Unit recipes now match the audited source: Surveyor 95/30/5s, Engineer 140/65/7s, Sentinel 190/100/9s, Bulwark 300/165/13s, Aegis 225/145/11s, Vanguard 325/155/16s, Skyguard 285/175/15s, Wraith 420/260/22s. Advanced roles are blocked until a completed Research Lab exists; Wraith is Hangar-only.
- Starting Relay Belt economy is 1,000 Credits, 620 Alloy and 360 Energy. Base storage is 5,000 Alloy/Energy, each Warehouse adds 1,600. Market starts with 1,200 stock for Alloy and Energy, and stock-sensitive quotes use 50–500 quantity increments in steps of 50. Price curves are based on the audited Godot code.
- Passive income, Generator/Extractor income, per-role unit upkeep, per-building upkeep, Relay Alloy/Energy income and Trade Exchange surplus sale have been aligned to the current source constants. These systems have static/source checks but have not yet been runtime-tested in a full engine build.
- The operation subsystem now defines all five mission profiles, including Relay Belt, Blackout Protocol central Relay, Supply Line, Frontier Hold and Frontier Survey opening delay. It supports Command Hub victory/defeat, objective hold victory, match time limit, timeout scoring and draw. The GameMode exposes an operation profile setting and applies the correct starting resources and mission-specific starting bonus units.
- The Android HUD shows a mission countdown and displays timeout scores with victory/defeat/draw. Save schema v10 persists the selected operation, difficulty and theatre alongside mission time, building model heights, rival economy ledger, fractional resource carry and four rival research upgrade tracks; older save records receive safe defaults.

- The rival now has a live independent Credits/Alloy/Energy economy, facility-derived income/power demand, grid-checked facility expansion and team-aware Surveyor logistics. The timeout scoreboard still uses configured mission reserve values rather than a full live valuation of every rival asset. Full rival army-supply reservations, broad unit-production queues, research decisions and strategic adaptation remain pending.
- Added a touch-first Android deployment screen with five image-first operation cards and three difficulty choices (Casual, Standard, Veteran). The world and mission systems start only after the player confirms the selection; difficulty affects objective timing/resources and rival economy growth.

- **Still pending:** full production-grade theatre terrain for both development layouts, plus the wider multi-map set; advanced rival unit queues, supply-cap strategy and full technology/doctrine tree; all Godot career/report screens; final production-grade vehicle/building art, animations, sound and localization.

## Latest verification boundary

- Latest GitHub Actions source-contract workflow: PASS.
- Latest Android toolchain presence preflight: PASS.
- Latest hosted-runner preflight: PASS.
- These results check source contracts and environment presence only. They are **not** a compile of the FRONTLINE C++ module against a full Unreal Engine installation, an Unreal Editor/runtime session, a real Android device test or a built APK.

## Generals-inspired feature phase defined

- Added `docs/GENERALS_INSPIRED_FEATURE_BLUEPRINT.md`, a feature-by-feature implementation and acceptance blueprint based on the Generals manual's documented RTS patterns: battlefield + contextual command deck, power/money meters, minimap, production queues, builders, supply collection, upgrades, General progression and faction/doctrine asymmetry.
- The blueprint maps those patterns to original FRONTLINE terminology and Android touch interactions. It explicitly prohibits copying the source game's art, screenshots, names, UI artwork, audio or exact expressive layout.
- Requested delivery order is now: **A)** complete classic RTS gameplay feature set and image-first Android UI; **B)** original 3D assets, Blender cloud pipeline, animation, lighting, sound and realism; **C)** full Unreal C++ compilation and Android APK/device QA; **D)** additional FRONTLINE world-specific features; **E)** public download website.
- The blueprint is a design/acceptance specification, not proof that Phase A is complete. The current gameplay branch remains a partial foundation; missing systems and compile/runtime blockers are listed in the document.

- Added a separate General Skill Point system alongside Command Points. First-time Relay objective captures grant 100 General XP and one skill point, once per Relay ID; they do not farm from repeated ticks.
- Added three support ability unlocks: Logistics Efficiency (+25% Surveyor gather rate), Field Service (+25% Engineer repair rate) and Industrial Planning (+10% production speed). The General touch panel shows XP, available skill points, Command Points, active bonuses and unlock states.
- Save schema v10 persists General XP, skill points, unlocked abilities, building model heights, the independent rival Credits/Alloy/Energy ledger and fractional carry, rival economic research points and upgrade levels, and selected theatre/operation/difficulty. Prior save versions retain safe defaults.
- The three support skill unlocks are implemented in source and covered by the latest source-contract workflow; runtime/visual confirmation still needs the full Unreal build.

## Concurrent Phase A + Phase B progress — 27 Dec 2026


### Android deployment and difficulty selection

- Added `UFrontlineOperationWidget` with five image-first operation cards. It loads the matching Blender Texture2D previews and uses a visual fallback tile until the Unreal Editor asset import is performed.
- Added three difficulty buttons: Casual, Standard and Veteran. The deployment screen is scrollable and keeps the Deploy button available at the bottom.
- `AFrontlineGameMode` no longer spawns the development map immediately when selection is enabled. It waits until the player confirms the operation and difficulty, then configures objective rules, sets the rival economic profile and spawns the match.
- Difficulty and theatre are stored in save schema v10 and restored with the mission. Loading a different theatre into an already-started session is rejected to avoid mixing map layouts.
- The deployment UI now offers two selectable development theatres: **Frontier Test Range** (open layout) and **Cinder Basin** (rotated/offset deployment axis, relocated resource fields and relay positions, plus three ridge barriers that shape the central pass). The theatre ID is saved in schema v9; loading a save from the deployment screen prepares the correct theatre before restoring actors. Both are playable blockout layouts over a temporary flat development floor; Cinder Basin's ridges are engine-native blockout meshes. Final terrain art, navigation/collision review and camera/performance QA remain.

### Phase A — gameplay and visual UI
- Power is now a live output-versus-demand balance, not only a warning. A shortage reduces the production rate; the Industrial Planning support unlock is applied to the same production-rate calculation. Queue time remaining uses the current combined multiplier.
- Building and production catalogues now construct image-first rows: preview thumbnail, short name and cost. If the Texture2D has not yet been imported into Unreal, the card shows a compact 3D placeholder rather than a blank area.
- Unreal's import script now imports PNG previews as Texture2D assets under `/Game/FRONTLINE/Previews`, normalizes building/vehicle mesh names to `SM_...`, and checks that all 20 meshes and 20 preview textures are present.
- Vehicle and building models use ground-centred pivots. Initial units, factory output and restored units are placed at the same ground plane; cube fallback units are lifted by half their height. Facility model heights are preserved in save schema v10.
- The new image-first UI and source contracts are checked by GitHub Actions. This is still a source-contract check, not an Unreal C++ compilation or device run.



### Pre-match operation and difficulty selection

- The existing image-first `FrontlineOperationWidget` now presents all five available operation profiles before the development world is spawned.
- The screen clearly identifies the only currently playable theatre as `FRONTIER TEST RANGE`; it does not display fictional map choices while only one map blockout exists.
- Added three selectable rival-economy difficulties: Casual, Standard and Veteran.
- Difficulty is applied before the scenario spawns. It changes objective hold duration and mission time limit, and configures the independent rival economy (income, expansion cadence, starting ledger and logistics Surveyor ceiling).
- Selected operation, difficulty and theatre are persisted and restored in local Save schema v10.
- The operation selection flow uses one widget and one GameMode start path; no parallel duplicate selection screen remains.
- GitHub Actions source-contract checks now validate the five operation cards, three difficulty options, theatre label, GameMode start route and v7 save fields. This is still a source-contract check, not an Unreal Editor/runtime test.

### Rival economy and independent base growth

- Added `UFrontlineRivalEconomySubsystem` as a separate world simulation, not a wrapper around the player's economy.
- The rival maintains its own Credits, Alloy and Energy balances, storage caps, passive income, Generator output, Extractor yield, Trade Exchange Credits income and power demand.
- It selects the next economic facility from a priority plan (Generator, Extractor, Warehouse, Workshop, Research Lab, Hangar, Trade Exchange, then support/defensive facilities), checks its own per-type and 24-building limits, finds a clear grid location around the rival Command Hub, and starts a visible construction site using the same original building meshes and construction durations.
- Rival surveyor logistics use finite resource deposits and deliver cargo to the rival ledger and rival Command Hub/Warehouse, never the player's storage. The development map now spawns a second nearby Alloy deposit beside the rival base so rival logistics does not depend on the player's distant resource field. Idle rival Surveyors are reassigned to valid deposits.
- The rival produces up to two independent Surveyor logistics units from its completed Workshop, paying its own Credits/Alloy/Energy. Player General skill bonuses are explicitly not applied to rival surveyor gathering.
- Resource balances and fractional credit/Alloy/energy carry are stored in local save schema v10. Loading older saves uses safe zero carry defaults.
- This is an initial economy-and-logistics loop. Casual/Standard/Veteran difficulty profiles now tune rival starting resources, income multiplier, construction cadence and Surveyor cap. Advanced rival unit-production queues, technology/upgrade decisions and full strategic adaptation remain in Phase A.


### Rival economic research

- A completed rival Research Lab now accrues its own Research Points. Research progress pauses if the Lab is not operational or the rival has no stored Energy.
- The rival purchases four economic/logistics upgrade tracks from its own Credits, Alloy, Energy and Research Points:
  - Alloy Refinement: up to two levels, each increasing Extractor/alloy income by 12%.
  - Power Management: up to two levels, each reducing facility/unit Energy demand by 8%.
  - Logistics Coordination: one level, adding one Surveyor to the selected difficulty's logistics cap.
  - Industrial Automation: up to two levels, reducing the rival's facility expansion cooldown by 10% per level.
- Upgrades are bought sequentially and wait when the rival cannot afford their full cost. No player wallet or General skills are used.
- Research points and all four upgrade levels are saved/restored in local Save schema v10. The same save stores the selected operation, difficulty and theatre ID.


### Two selectable theatre blockouts — Save v10

- **Frontier Test Range** keeps the original east/west development deployment.
- **Cinder Basin** rotates and offsets the deployment axis, relocates both local Alloy deposits, starting buildings, units and Relays, and adds three raised ridge barriers to shape the central pass and supply approaches.
- The pre-match screen lets the player choose either theatre; the choice is passed through GameMode before the world is spawned.
- Save v10 persists the theatre ID alongside operation and difficulty. A saved operation can start its own matching theatre before restoring actors; loading into an already-started different theatre is rejected rather than applying the wrong map layout.
- Both theatres now have separate original PBR terrain meshes: `SM_FrontierTerrain` and `SM_CinderTerrain`, each a 300m × 300m low-relief 33×33 mesh with continuous UVs, service/ash channels and per-tile material zones. GameMode selects the matching tile by theatre ID.
- The visual terrain mesh has no collision; a simple 300m box collision slab is placed below the visual surface so unit navigation remains stable while these first-pass terrain meshes are integrated. The engine Plane remains a fallback until Interchange import is run.
- Honest art boundary: these are two selectable tactical blockout layouts, not finished terrain maps. Final independent landscape sculpting, environmental props, path/camera review and mobile performance tuning remain.


### Player Research Lab and technology tree — Save v10

- Completed friendly Research Labs generate **0.8 Research Points per second per lab**, capped at 500 stored points.
- The General screen now contains a touch-scrollable Research Lab section alongside Command Skills and General actions. Each technology button shows its current level and the bonus, and failures explain missing lab, Research Points or wallet resources.
- Four player-selected technology tracks spend Research Points plus Credits/Alloy/Energy:
  - **Alloy Refinement** (2 levels): +12% Extractor yield per level.
  - **Power Management** (2 levels): -8% player Energy upkeep per level.
  - **Logistics Coordination** (2 levels): +10% friendly Surveyor efficiency and +2 Army Supply capacity per level.
  - **Industrial Automation** (2 levels): -10% construction time and +5% unit-production speed per level.
- These upgrades modify the live player economy, construction planner, production multiplier, Surveyor gathering and Army Supply calculation. They are separate from General Skill Points and from rival research.
- Save v10 persists current Research Points and all four player research levels, while retaining the existing operation/difficulty/theatre and rival research/economy state.

### Phase B — original Blender asset kit
- The cloud Blender workflow has successfully generated and validated **22 original models**: 10 buildings/facilities, 8 unit/vehicle roles (Surveyor, Engineer, Sentinel, Bulwark, Aegis, Vanguard, Skyguard and Wraith), and 4 environment assets (AlloyDeposit, CinderRidge, FrontierTerrain and CinderTerrain). Both terrain tiles are 300m × 300m and use continuous UVs.
- Each model is shipped as a GLB runtime interchange mesh, an editable `.blend` source project, and a PNG preview. The latest verified PBR artifact contains **22 GLB + 22 editable BLEND + 22 PNG + manifest (67 files, 67,369,789 bytes; about 67.4 MB)**.
- Each material has packed 256×256 Base Color, Roughness and tangent-space Normal maps, and each mesh component is UV-unwrapped before export. The PBR validator checks embedded textures, one combined Static Mesh, a UV channel on every primitive and a mobile triangle budget (2,572–10,092 triangles per asset). The 22 preview images were rebuilt with terrain-specific high-angle framing and visually inspected.
- These are first-pass stylized industrial assets; they are **not final high-detail production art**. The existing PBR maps are present; remaining art tasks are LODs, collision review, animation, final environment art and mobile performance budgeting.
- The C++ actors now reference stable `SM_...` asset paths and keep a visible blockout fallback when models are not imported. Cinder Basin loads three `SM_CinderRidge` segments with separate box collision, and GameMode selects `SM_FrontierTerrain` or `SM_CinderTerrain` according to the saved theatre ID. Environment meshes still require execution of the UE Interchange importer before runtime visuals replace fallbacks.
- The UE Interchange importer is ready to bring meshes and preview textures into `/Game/FRONTLINE`. It has **not yet been run in a complete Unreal Engine 5.9 Editor environment**, so no `.uasset` import is claimed yet.

### Current verification
- Latest source-contract workflow: PASS, including player and rival research systems, Save v10, five operations, three difficulty tiers and two theatre layouts.
- Latest Android toolchain presence preflight: PASS.
- Latest hosted-runner preflight: PASS.
- Latest Godot regression check: PASS; the original Godot branch remains unchanged.
- Latest 22-model Blender generation, embedded PBR/UV validation, mobile triangle-budget validation and two terrain tiles: PASS (67-file archive, 67.4 MB).
- Not yet done: full Unreal Engine 5.9 module compilation, Editor Interchange import, runtime playtest, real Android device test, or APK packaging.
