# FRONTLINE — Generals-Inspired RTS Feature Blueprint

**Status:** Feature-parity design and implementation acceptance spec  
**Target:** Android only, landscape, touch-first  
**Engine:** Unreal Engine 5.9 / C++  
**Reference studied:** Command & Conquer: Generals UK PC manual, especially printed pages 13–20 and 26–46, plus public gameplay screenshots.  
**Originality rule:** Recreate broad RTS functions and player experience, not Generals' copyrighted art, text, icons, faction names, unit names, exact UI layout, sound, maps or models. All production assets and FRONTLINE presentation must be original.

---

## 1. Product direction

The first target is a full, readable classic base-building RTS experience on Android. FRONTLINE should feel like a complete strategy game, not a menu-driven prototype, a document, or a collection of text panels.

The player should see a large, active battlefield with:
- A visible base made of distinct 3D buildings.
- Recognizable units moving around the base and map.
- Construction activity and production queues.
- A readable resource/power strip.
- A minimap/radar and objective state.
- Contextual command buttons that change with the selected unit or building.
- Compact, illustrated panels rather than large blocks of prose.

All major functions must work by touch. Desktop keyboard hints and mouse-only instructions are not allowed in the Android build.

## 2. Reference study: functional patterns from Generals

The manual describes the Battle Window, Command Bar, contextual window, Radar Map, money and power meters, a visible production queue and a General progression window. It also documents construction, per-building production and upgrades, supply collection, power consumption, map visibility and distinct faction technologies.

We use these as genre-level design patterns. FRONTLINE must express them with its own names, visual identity, economy, maps and interface.

### Core screen
1. Battlefield occupies most of the display.
2. Minimap/radar shows the known map, friendly units, discovered rival contacts, objectives and camera viewport.
3. Resource strip shows Credits, stored Alloy, Energy reserve and the power balance.
4. Context command deck changes according to the current selection.
5. Production strip shows item icons, progress rings/bars, queue order and cancellation.
6. Objective strip shows mission goal, capture progress and match timer.
7. General/technology access opens a compact illustrated panel.

### Camera and selection
- Single tap selects one unit or building.
- Tap on ground issues the selected contextual move/placement command.
- Drag-selection draws a clear blue selection rectangle.
- Two-finger pinch zooms; two-finger drag pans.
- Minimap tap jumps the camera to the selected location.
- Double tap selects nearby units of the same role.
- A visible idle-construction-unit button cycles through idle builders/Surveyors.
- Touch camera bookmark buttons can store and revisit a small number of locations.
- Screen-edge gesture zones must not overlap command buttons or OS gesture areas.

### Fog and information
- Unexplored terrain is hidden.
- Previously explored but currently unseen areas show terrain only.
- Rival units and mobile structures stay hidden outside current vision.
- Radar only reveals information its owning upgrade/building is allowed to reveal.
- Temporary scan effects must show their time remaining and must not permanently reveal hidden units.

## 3. Base-building and construction

### Construction loop
1. Player begins with one operational Command Hub and one construction-capable unit.
2. Construction unit is selected.
3. The contextual construction deck shows available building cards with image, cost, footprint and prerequisite.
4. Selecting a card enters placement mode.
5. A 3D ghost preview follows the touch position; valid and invalid placements are visually distinct.
6. Rotate, Confirm and Cancel are visible touch buttons.
7. When confirmed, resources are charged once and the site enters a visible construction state.
8. The construction unit travels to the site and participates in the build process.
9. The structure gains visible progress, scaffolding/assembly animation and an active/inactive state.
10. A completed building unlocks its production, income, radar, repair or research function.

### Building rules
- Footprints and build grid must be readable from the gameplay camera.
- Structures cannot overlap, block important routes, occupy resource deposits illegally or spawn outside the buildable region.
- The player sees exact rejection feedback on the field.
- Construction progress is visible over the building and in the selected-building panel.
- Cancel/dismantle actions disclose their refund before confirmation.
- Buildings have integrity, operational state, power demand and/or output.
- Damage and repairs are visually communicated.
- Each building has a distinct silhouette, footprint and readable function.

### FRONTLINE building families
These are original names/functions; costs and performance are balance data, not taken from Generals.

| FRONTLINE building family | Main function | Visual/readability requirement |
|---|---|---|
| Command Hub | Base anchor, builder access, operation abilities | Large unmistakable central silhouette |
| Generator | Produces power/Energy | Visible energy equipment and operating state |
| Supply Depot | Stores deliveries and converts gathered supply into usable Credits/materials | Clear loading bays and stock indicator |
| Workshop | Produces ground support and construction units | Large industrial factory; visible production state |
| Vehicle Foundry | Produces ground vehicles | Vehicle bay, doors and output point |
| Hangar | Produces air-role units | Hangar doors, parking pads and aircraft silhouettes |
| Research Lab | Unlocks advanced production and upgrades | Distinct antenna/lab modules; research indicator |
| Relay/Comms | Radar, objective ownership and strategic visibility | Tall landmark/signal element |
| Warehouse | Increases Alloy/Energy storage | Stacked storage silhouette and fill indicator |
| Trade Exchange | Market and optional surplus sales | Cargo/market display |
| Bastion | Defensive facility and local protection | Heavy fortified shape and clear allegiance |
| Repair Bay | Restores eligible friendly vehicles/units | Repair bay and service animation |

The existing Godot building set remains the minimum migration baseline. New building families above are additions only after the existing ten building types and their gameplay loops work.

## 4. Economy, supply and power

### Three clear player-facing indicators
- **Credits:** the readable cash balance used to pay for construction, production, research and market transactions.
- **Power:** a production-versus-demand meter. Show total output and total consumption separately; an Energy reserve is not a substitute for the power balance.
- **General Points:** strategic progression points earned from match progress and eligible achievements, spent on General abilities.

FRONTLINE retains Alloy and Energy as its own logistics layer. The UI must make this distinction understandable:
- Alloy = construction and manufacturing stock.
- Energy reserve = stored resource.
- Power output/demand = the current operating balance from generators and consumers.
- Credits = spendable money.
- General Points = strategic abilities, not money.

### Supply gathering loop
- Supply nodes/depots exist on the map and are finite or explicitly replenishing.
- Surveyors/collectors travel to a node, load a visible cargo amount, return to a Supply Depot/Hub/Warehouse, unload, and repeat.
- The player can see the collector's destination, cargo capacity, current load and delivery progress.
- Adding collectors increases throughput, subject to resource availability and pathing.
- Destroyed/blocked routes trigger a new path or a clear blocked-state indicator.
- Income is recorded as a rate and recent delivery totals.
- No silent resource creation: every deposit, transfer, sale and upkeep deduction has an identifiable source.

### Power loop
- Each generator contributes output.
- Operational structures and units add demand.
- HUD displays OUTPUT / USED / SURPLUS or SHORTAGE.
- A power shortage applies documented gameplay penalties to radar, selected production or other dependent services; it must not be a decorative warning only.
- The player can identify which structures are consuming power.
- Restoring generation clears the shortage without deleting stored resources or units.

### Market loop
- Player chooses a visible quantity.
- UI previews price, market inventory, player balance and storage impact before confirmation.
- Transaction is atomic: either all changes happen, or nothing changes.
- Buy/sell prices react to market stock.
- Market stock and wallet/storage limits are enforced.
- Trade Exchange surplus sale is visible, can be paused and preserves its reserve threshold.
- Every transaction appears in a short ledger/history.

## 5. Production and technology

### Per-building production
- Selecting Workshop, Vehicle Foundry or Hangar opens that building's own production panel.
- Each unit is represented by an original icon/thumbnail, cost, build duration, supply weight and prerequisite state.
- The queue displays ordered cards, progress, time remaining, pause/production status and a touch-cancellable entry.
- Multiple production buildings operate in parallel.
- A unit cannot enter the queue when resources, power, prerequisites or Army Supply are insufficient.
- Queue reservations count immediately toward Army Supply.
- Queue cancellation uses the disclosed refund policy.
- Rally points are set by tapping the map.
- Completed units visibly exit from the selected production building and are briefly highlighted.

### Research and upgrades
- Research Lab unlocks advanced production and the technology tree.
- Upgrades are themselves visible queue items with cost, duration and owning building.
- Upgrades have a clear effect preview before spending.
- The same upgrade cannot be purchased twice unless explicitly designed as a stackable level.
- Tier progression creates visible new choices in production panels.
- Existing Godot research categories Armor, Optics and Logistics are preserved as the initial baseline, then expanded only after parity.


### Current FRONTLINE implementation update

FRONTLINE keeps three separate values:
- **Credits:** trade/build economy currency.
- **Command Points:** limited action resource for features such as Supply Convoy.
- **General Skill Points:** strategic progression points used to unlock support abilities.

First-time capture of each Relay awards 100 General XP and one Skill Point (one award per Relay ID). Three initial support abilities are planned/implemented in code: Logistics Efficiency (+25% Surveyor collection), Field Service (+25% Engineer repair), and Industrial Planning (+10% production speed). These are objective/support rewards rather than a kill-based point farm. Schema v3 persists all three progression categories.

## 6. General progression

Generals' manual describes experience and skill points earned through match progress, promotions, and abilities becoming available by rank. FRONTLINE should provide the same type of strategic progression with original powers.

- General panel shows rank, experience, points earned, points available and next rank threshold.
- Eligible battle achievements award experience/points once; repeated farming is prevented.
- Promotion unlocks higher tiers.
- Abilities are illustrated cards, not text-only entries.
- Each ability shows cost, target mode, cooldown, duration and current availability.
- Strategic abilities are launched from a touch-friendly target-selection flow.
- Existing FRONTLINE Command Points and Supply Convoy remain part of the original design, but their role must be clearly separated from Credits and power.

## 7. Units, roles and army limits

The existing eight Godot roles remain the baseline: Surveyor, Engineer, Sentinel, Bulwark, Aegis, Vanguard, Skyguard and Wraith.

Required genre-level behaviours:
- Idle, move, turn, stop, attack-move, hold and return-to-base states.
- Role-aware movement and target selection.
- Clear selection circles, health/integrity bars and team colours.
- Formation movement and grouped commands.
- Engineers repair appropriate friendly facilities.
- Surveyors collect and deliver resources.
- Ground, support and air roles use different movement silhouettes and production facilities.
- Veterancy shows a small visible rank marker and relevant stat changes.
- Unit supply cost is clear before queueing.
- Army Supply is shown as used / maximum; queues reserve future supply.
- If maximum supply falls because a capacity building is lost, existing units remain, while over-cap production pauses until capacity is restored.

The current 40-point Army Supply and 24-building ceiling are original FRONTLINE balance choices. Tune them after the full unit/building roster and mission pacing have been playtested.



### Operation select and opponent difficulty

The pre-match screen uses image-first cards for the five operation profiles and two selectable development theatres: **FRONTIER TEST RANGE** (open deployment layout) and **CINDER BASIN** (rotated deployment axis, moved resource/relay points and three ridge barriers around the central pass). Both are still blockout environments sharing a temporary flat floor; only their layout and ridge barriers differ so far. The screen also provides three difficulty choices that configure mission timing and rival economy. Casual: 0.78× income, 28-second expansion cadence and one Surveyor; Standard: 1.0×, 20 seconds and two Surveyors; Veteran: 1.22×, 14 seconds and up to three Surveyors. Difficulty and theatre are stored in save schema v10.


### Rival Research Lab and economic upgrades

The rival's completed Research Lab now generates its own Research Points and spends only its own resource ledger. It prioritises Alloy Refinement (+12% Alloy income per level, two levels), Power Management (-8% Energy demand per level, two levels), Logistics Coordination (+1 Surveyor cap) and Industrial Automation (-10% expansion cooldown per level, two levels). Purchases wait until both Research Points and Credits/Alloy/Energy costs are affordable. These abstract economic upgrades are saved in schema v10 together with the selected theatre; advanced rival unit-production and technology strategy remain future work.

### Rival-side economy foundation

The current Unreal branch includes a rival-only economy subsystem with an independent Credits/Alloy/Energy ledger, passive income, facility-derived income/power demand, and grid-validated facility expansion around its Command Hub. It does not spend the player's resources. Its ledger is persisted in save schema v5. This is a first economic-growth loop only; rival unit-production queues, research choices, difficulty profiles and full strategic planning remain future Phase A work.

## 8. Map objects and capture

- Three main Relay objectives remain the core FRONTLINE identity.
- Add optional neutral strategic structures such as communications towers, resource depots and repair locations.
- Neutral buildings can show their function before capture.
- Capturable structures use an obvious ownership progress indicator and cannot flip instantly.
- Captured income/vision/support is visible in the HUD.
- Civilian scenery can add visual life, but it must not block paths or hide critical gameplay objects.
- Maps need resource lanes, open base areas, readable routes and enough spacing for large buildings and vehicles.

## 9. Original command doctrine profiles

Generals uses asymmetric factions with different unit/building availability and strengths. FRONTLINE may use three original command doctrines to deliver this strategic variety without copying faction identities or content:

1. **Industrial Doctrine:** sturdy infrastructure, reliable vehicle output and higher operating demand.
2. **Rapid Logistics Doctrine:** quicker supply collection and flexible expansion, with lighter structures.
3. **Signal/Research Doctrine:** radar, information and technology unlocks, with greater research investment.

These are draft design profiles, not approved balance. Each doctrine must use FRONTLINE's original unit, building and UI design. No faction is a cosmetic reskin; each changes economy, construction or technology choices. This step follows core single-doctrine parity and must not delay the first complete Android skirmish.

## 10. Game modes and screens

First playable Android delivery:
- Main Menu with illustrated Play, Continue, Training, Settings and Exit cards.
- Operation/Map/Difficulty selection using large map thumbnails and concise mission objective cards.
- Offline Skirmish with a selectable rival AI difficulty.
- Training mission with contextual visual prompts.
- Pause/Resume/Save/Load.
- Results screen with outcome, score breakdown, objective control, resources, buildings, units and match duration.
- Local career/history and saved match list.

Online multiplayer and replay sharing are later scope, not requirements for the first installable offline APK.

## 11. Art direction and visual presentation gate

The game must read as a game at first glance:
- Avoid long explanatory paragraphs in the HUD.
- Show a large real-time 3D battlefield and recognizable building silhouettes.
- Use icon-first production cards with compact cost/time data.
- Use short animated state indicators for construction, production, repair, power shortage, capture and deliveries.
- Every important building and unit must have an original 3D asset and at least one close/medium/far camera test.
- Models require original textures/materials, consistent scale, collision, LODs and Android performance budgets.
- Vehicles should have readable wheels/tracks, turrets or functional surface details as appropriate to the fictional role; no lifted Generals meshes or textures.
- Environments need original terrain, roads, vegetation, resource nodes, lighting, shadows and atmosphere.
- Blender may run in a cloud build/content pipeline using scripts. The user does not need Blender installed locally. Unreal remains the final integration/rendering engine.
- Image references are study-only. Do not copy screenshots or extract game art into production assets.


### Current Phase A/B parallel delivery

The first Blender kit has been generated and validated on the cloud runner: 10 facility models + 8 unit/vehicle role models, each with a GLB mesh, editable `.blend` source and PNG preview. The current assets are original stylized industrial models, not final AAA-quality art. The Android build/production panels now use image-first card layouts with the matching preview Texture2D path; until the Unreal Editor import is executed, the card displays a compact fallback tile.

The UE import script creates 19 Static Mesh assets (10 buildings, 8 vehicles/units, 1 resource outcrop) and 19 Texture2D previews in `/Game/FRONTLINE`. This import is prepared but not yet run because a full Unreal Engine 5.9 Editor environment is not provisioned. The C++ source references the future asset paths and uses temporary mesh fallbacks until import succeeds.


### Deployment screen acceptance

The Android deployment UI now presents five image-first operation cards and three difficulty choices. The selected profile is applied before the map is spawned. Casual extends mission time and reduces hold duration while weakening rival income/expansion; Veteran shortens mission time and increases the hold requirement while strengthening rival income/expansion. The current build offers two playable development theatres: Frontier Test Range (open blockout layout) and Cinder Basin (rotated/offset layout with distinct resource/Relay positions and three collision ridge segments). Theatre choice is saved in v9 and restored before saved actors are loaded. Both still use a temporary flat floor and blockout ridge geometry, so final terrain materials, landmarks, camera framing and Android performance QA remain.

## 12. Delivery sequence requested for FRONTLINE

The project will follow this order. A later phase must not be announced as complete merely because planning or source files exist.

### Phase A — Generals-style gameplay feature set
**First priority.** Build and test the core RTS experience: controls, construction, builders, supply loop, Credits, power, market, production queues, upgrades/research, map visibility, capture, General progression, unit roles, army management, AI skirmish and results. Complete the image-first Android UI for these systems.
**Gate:** a full offline skirmish can be played from new match to victory/loss using touch controls, with economy and production functioning.

### Phase B — 3D models and realism
Build original buildings, tanks/vehicles, air-role assets, units, terrain, roads, materials, animation, lighting, sound and effects. Use Blender in the cloud pipeline and Unreal for final integration.
**Gate:** asset coverage for the full initial roster, visual camera-distance review and Android performance checks.

### Phase C — Unreal compilation and Android APK
Compile the complete Unreal C++ module against a full Unreal Engine installation; cook/package ARM64 Android; sign a test package; install and play on a real Android device; check saves, touch, heat, memory, frame rate and crashes.
**Gate:** installable APK completes a full skirmish on the target device.

### Phase D — Original FRONTLINE features
After the classic RTS feature set and first APK are stable, expand Relay Belt, the five original operations, mission-specific objectives, doctrines, campaign progression, supply logistics, rival tactics and other original world features.
**Gate:** each additional feature has a design, UI, gameplay implementation and test.

### Phase E — Download website
Last phase: an original mobile-friendly site with screenshots/trailer, version number, change log, APK download, checksums, installation guidance and update history. The site must link to the actual verified APK artifact, not a placeholder.
**Gate:** user can open the site on a phone, download the real APK and install it successfully.

## 13. Current state and honest verification boundary

Already present in the Unreal branch: an initial economy, market UI, construction placement, production queue logic, General subsystem, Fog of War, minimap, unit roles, local saves, operation subsystem, player-side supply caps and first-pass HUD/panels.

Still missing or not proven: production-grade terrain/art for both development theatres and additional distinct theatres beyond the two blockouts; full rival army-supply reservation and broad unit-production strategy; player-facing doctrine/research menu; several neutral/civilian capture interactions; final art/audio/animation; a complete C++ build against Unreal Engine; runtime playtesting; and the APK.

A source-contract workflow passing does not prove that the Unreal game module compiles or that the game is playable. Phase A is not complete until the gate above passes.

## 14. Reference sources

- Command & Conquer: Generals UK PC Manual — Battle Window, Command Bar, power/money meters, minimap, production queue and General progression:  
  https://files.cncnz.com/generals/Command_and_Conquer_-_Generals_-_UK_Manual_-_PC.pdf
- Manual section on supply collection, power and upgrades:  
  https://manualzz.com/doc/7410743/command-and-conquer-generals-user-manual
- Public gameplay screenshots for visual study only:  
  GameKult gallery: https://www.gamekult.com/jeux/command-conquer-generals-3010005813/images.html  
  MobyGames screenshots: https://www.mobygames.com/game/windows/command-conquer-generals/screenshots/

