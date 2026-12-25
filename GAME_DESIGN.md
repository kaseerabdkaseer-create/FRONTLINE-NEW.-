# FRONTLINE — RTS Vertical Slice Design

## Identity

Working title: FRONTLINE. An original real-time strategy game with its own near-future industrial setting, rules, names, factions and visual identity. Command & Conquer: Generals is a genre reference for broad gameplay structure, not a source for protected content.

Genre: 3D real-time strategy focused on economy, base expansion, specialist squads, battlefield information, objective control, technology choices and skirmish AI.

Visual direction: grounded industrial sci-fi, restrained faction accents, layered terrain, readable silhouettes and a field-command interface. The battlefield now has a denser industrial skyline, new low-poly terrain dressing, road wear, rock fields, scrap piles, container yards, tracked vehicle silhouettes and a flying VTOL. Combat now has stylized explosions, smoke, dust, impacts, positional synthetic audio and a dedicated deployment screen. Vehicles and much of the scenery remain procedural meshes; authored high-detail models, skeletal animation and a composed soundtrack remain future production work.

## Scenario: The Relay Belt

Two expedition companies arrive on a remote industrial plateau after a communications collapse. Three Relay stations connect the region. Each side must build a functioning supply network, scout enemy positions, protect its production base, and capture territory.

The player wins by controlling at least two Relays for 32 continuous seconds or by disabling the rival Command Hub. The rival uses an adaptive production loop and contests the same objectives.

## Core decision loop

1. **Observe:** read visible units, map control, resources, enemy movement and the current objective.
2. **Choose:** invest in economy, build a defense, research a doctrine, produce a specialist, scout or contest a Relay.
3. **Command:** select a squad and issue Move, Attack, Structure Attack, Repair, Rally, Attack-Move, Hold Position or Stop. Four persistent control groups can be stored and recalled.
4. **Execute:** the simulation resolves movement, combat, capture, production and resource flows.
5. **Adapt:** use health, vision, veterancy, income and rival composition to choose the next action.

## Economy and infrastructure

- Alloy and Energy are separate player resources.
- Three resource deposits have finite reserves.
- Extractors drain a selected deposit; depleted deposits stop producing.
- Generators add Energy income.
- Relay ownership adds economic income.
- Workshop queues consume resources at order time and produce ground units over time. Hangars produce aircraft independently.
- Engineers restore friendly structure health while spending the team's supply.
- Bastions provide local game-only defensive pressure.
- Research Labs unlock advanced armor, anti-air and aircraft production, plus Field Doctrines. Hangars are required to build Wraith aircraft.

## Unit roles

| Unit | Role | Trade-off |
|---|---|---|
| Surveyor | Scouting, vision and Relay work | Cheap and mobile; weak in sustained combat |
| Engineer | Repair and objective support | High capture value; no dedicated combat output |
| Sentinel | General field-combat role | Effective against mobile units; weak at infrastructure pressure |
| Bulwark | Heavy anti-structure role | Durable and costly; slower and less useful for fast capture |
| Aegis | Squad support | Reduces nearby incoming game damage; modest direct combat role |

Roles are intentionally asymmetric. Numerical values are prototype balance inputs to be tuned through repeatable tests.

## Orders and formations

- Select one friendly unit, double-tap for same-type selection, or drag-select a group on desktop.
- Move order assigns a destination with LINE, COLUMN or WEDGE spacing.
- Attack targets a visible hostile unit.
- Structure Attack targets a visible hostile building.
- Repair is assigned by selected Engineers to a friendly damaged building.
- Rally assigns a destination to newly produced friendly units.
- Attack-Move advances to a destination while engaging visible contacts along the way.
- Hold Position engages nearby contacts without chasing them away from the assigned area.
- Stop halts the selected squad.
- An incompatible new order clears the previous target/repair intent.

Formation modes currently create destination offsets. They are not full collision-safe, obstacle-aware 3D formation navigation.

## Combat, information and veterancy

- Unit health, abstract attack values, range and game-time cooldowns are simulated.
- Sentinels specialize in mobile engagements; Bulwarks specialize in structure pressure; Aegis provides local damage mitigation.
- Friendly cover zones reduce incoming game damage.
- Bastions provide local base defense.
- Engineers can repair damaged friendly structures.
- Units gain field experience from combat and Relay captures, advancing through three visible ranks.
- Vision radii reveal rival units and structures; hidden contacts are omitted from the minimap.
- Radar Sweep costs Energy, requires Relay control, reveals contacts briefly and then enters cooldown.
- Disabling a Command Hub is an alternate win condition.

## Research and special command

A Research Lab unlocks three one-time doctrines:
- **Armor:** improves current and future friendly unit durability.
- **Optics:** expands friendly unit vision.
- **Logistics:** increases Alloy and Energy income.

**Signal Surge** is a player-only Relay-powered command with an Energy cost and cooldown. For a short window it improves friendly movement, combat output and capture pressure. It creates a timing decision rather than a permanent bonus.

## Rival AI

The rival expands toward Relays, produces teams on a timer, and changes its unit mix based on the player's visible field composition and defenses. When Wraith aircraft appear, the rival increases Skyguard production; when the player builds heavy armor, it can answer with Bulwarks. It uses separate supply and obeys its own vision. This is a first strategic behavior layer, not a full general-purpose planner. Future work should add difficulty profiles, defensive priorities, scouting, technology timing and multi-squad coordination.

## Controls

### Android
- Landscape orientation.
- Tap a friendly unit to select it; double-tap selects friendly units of the same type.
- Tap open terrain after selection to issue Move.
- Tap a visible rival unit or building to issue the matching in-game attack order.
- Select Engineers, then tap a friendly damaged building to issue Repair.
- Drag one finger to pan; pinch with two fingers to zoom and pan.
- Use BASE, UNITS, ORDERS, GROUPS, INTEL, OPERATIONS and GENERAL.

### Desktop
- Left-click a friendly unit to select it; double-click selects all friendly units of that type.
- Left-drag draws the blue selection marquee and selects friendly units inside.
- Hold Shift while clicking or dragging to add/toggle units without clearing the current selection.
- Right-click open terrain to move the selected squad.
- Right-click a visible rival unit or building to issue Attack or Structure Attack. Right-click a damaged friendly structure with Engineers selected to issue Repair.
- Right-drag pans the camera; mouse wheel zooms.
- Ctrl+1 through Ctrl+4 stores a selected squad; 1 through 4 recalls it.
- Escape pauses/resumes.

## Save model

Local save version 5 stores resources, remaining deposit reserves, unit/building positions and HP, unit veterancy, Workshop and Hangar queues, Relay ownership, camera state, formation, researched doctrines, the four control groups, General rank, Command Points and one-time Relay reward history. It remains local to the installation and is not cloud-synchronized.

## Operations dashboard and industrial art update (0.6.0)

The HUD includes an OPERATIONS page that derives progress from the live match state. It tracks the primary two-Relay requirement and three optional development milestones: a second Alloy Extractor, a Research Lab and an eight-unit field roster. This dashboard is informational; the authoritative economy, structures, units and Relay ownership remain in the simulation.

The outer map shoulders now include additional procedural substations and storage yards with shared materials, layered geometry and readable industrial silhouettes. The deployment screen and field manual use responsive scroll containers for shorter landscape viewports. The top resource bar uses a tighter hierarchy to preserve readability on smaller displays.

## General progression (0.7.0)

The General starts at rank 1 and can be promoted twice. Promotions consume 280 Alloy + 160 Energy, then 420 Alloy + 260 Energy. Each rank above 1 improves player production speed by 10%. Securing each distinct Relay can award one Command Point once per match. A Supply Convoy consumes one Command Point and grants 150 Alloy + 100 Energy. The General page exposes rank, CP, costs, production bonus and the two language choices.

The system is intentionally small for this iteration: it establishes a strategic layer before a later balance pass adds more General abilities.

## Arabic and English interface (0.7.0)

English and Arabic are available from the deployment screen and General page. The selected language is stored locally. Arabic uses right-to-left UI layout; English uses left-to-right layout. Core menus, controls, unit and structure names, order feedback, General, Operations, pause help, relay ownership and minimap labels are localized. Rare system-error messages and end-state copy remain candidates for a final language pass.

## Current milestone update (0.7.0)

This milestone adds the classic RTS command loop for desktop, while preserving mobile touch commands: blue drag selection, Shift-add, right-click Move/Attack/Repair, directional squad destination patterns, blue order markers and control-group hotkeys. The General gains rank progression, production bonuses, Command Points and Supply Convoys. The interface now has persistent English/Arabic selection and localized gameplay feedback.

The current movement model still uses direct steering and formation destination offsets. It is not yet obstacle-aware pathfinding, collision avoidance or robust squad cohesion. The rival AI needs a stronger strategic layer with multi-squad assignments and situational defense. The General's active ability set is also deliberately small. These are targets for the next gameplay iteration.

## Current milestone boundaries

This is an early playable RTS foundation, not a finished commercial game. Production standards are recorded in `docs/GAME_PRODUCTION_POLICY.md`. It currently has one scenario, procedural models, stylized effects/audio, simplified direct movement and a limited adaptive rival. It does not yet include:
- Full 3D pathfinding, obstacle avoidance, formation-aware steering and collision-safe squad formations. Current formations position squad destinations but do not yet provide a complete navigation system.
- A large branching technology tree or multiple distinct commanders/factions.
- Campaign missions, map selection, replay, multiplayer or robust save migration.
- High-detail authored models, skeletal animation, full animation blending and a composed soundtrack.
- Complete localization of every transient HUD/status message, end-state overlay and campaign text; the current milestone localizes the core menu, command labels, General page, pause page, Operations and minimap.
- A dedicated operations dashboard is now present, but full campaign chapters, branching mission objectives and a complete achievement/progression layer are not implemented.

The next gameplay iteration should prioritize obstacle-aware 3D navigation, squad cohesion and selection/order edge cases. A subsequent final game pass should verify balance, mobile input, mission flow, visual consistency and the remaining localization. The website stays out of scope until the game reaches that final pass. Add no mechanic unless it creates a meaningful player choice.


## Rival tactical director (0.9.0)

The rival now uses role-aware Relay assignments rather than sending every idle unit to the same nearest point. Surveyors and Engineers prioritize uncaptured sites; Sentinels escort and contest; heavy armor is assigned an assault role; Aegis follows threatened/supportive lanes; Skyguard prioritizes air-defence lanes. Assignments remain stable while a unit travels or a site remains contested. When a quiet Relay is already secured, surplus capture units redeploy while one deterministic guard remains. Visible pressure keeps defenders committed to the threatened objective. Objective scoring accounts for ownership, distance, assigned squads, existing presence and visible threats. Production continues to adapt to visible player composition.

This is still a bounded skirmish director rather than a campaign-level planner. It does not construct new AI bases, choose research doctrines, execute a full economy plan or coordinate multi-stage attacks.


## Deployment and touch HUD pass

The main deployment menu uses a briefing-led layout with operation selection, a clear primary objective, a compact field-stat row and concise command guidance. English/Arabic labels update immediately; language and sound settings are stored locally. The five grid-based command pages use vertical scrolling so all production and order actions remain reachable on short landscape devices. Touch buttons retain a 42-pixel minimum height and menu actions expose keyboard/gamepad focus.


## 1.11.0 — Cinematic onboarding, command briefing and expanded theatre

- Replaced the crowded first screen with an animated branded splash, a focused local commander profile, a clear New Operation action and a Continue option that appears only when a local save exists.
- Rebuilt deployment as three focused stages: theatre/region, fictional faction-command division, then operation briefing and opponent difficulty. The field guide now explains the first economic and exploration steps.
- Added local autosave every 45 seconds during active matches and Continue support for saves through schema 9, including migration of the former 16×16 exploration map.
- Expanded the playable ground and navigation field to 1400×1400 world units (552×552 playable area), extended camera zoom, brightened the ground palette and sky fill, and added 20 batched distant forest belts.
- Added two remote, fog-hidden resource caches per theatre. Discovered deposits appear on the minimap; an adaptive operations panel recommends the next economic or exploration step.
- Batched the 24×24 fog-of-war overlay into one MultiMesh, enlarged HUD typography and improved minimap contrast for mobile readability.
- The Frontier Survey opening now starts with 260 Alloy and 130 Energy, two Surveyors and one Engineer, and no free combat force or completed generator/extractor. The player must explore and build the economy before scaling up.
