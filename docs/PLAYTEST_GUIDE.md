# FRONTLINE — Field Guide

## Preview and objective

This is an early real-time strategy build. From the deployment screen, start the operation, build your economy, expand your base, train specialist teams, scout the plateau, contest Relay stations and adapt to a rival company. Combat now includes stylized impact flashes, smoke, dust and synthetic positional sound effects.

Win by holding two of the three Relays for 32 continuous seconds, or by disabling the rival Command Hub. Contested zones do not progress while both sides are present.

## Android controls

- Hold the phone in landscape orientation.
- Tap a friendly unit to select it; double-tap selects friendly units of the same type currently visible on screen.
- Tap open ground to issue Move; tap a visible rival unit or building to issue the matching in-game order.
- A quick one-finger drag pans the camera. Press and hold for about 0.3 seconds, then drag to select a group with the blue marquee.
- Pinch with two fingers to zoom and pan. Tap the minimap to move the camera; the white frame shows the current view.
- The fixed command strip provides ALL, ATTACK-MOVE, STOP, HOLD, BASE and CLEAR.
- Tap a visible rival building to issue Structure Attack.
- Select Engineers, then tap a friendly damaged building to issue Repair.
- A short one-finger drag pans the battlefield. Press and hold for about 0.3 seconds, then drag to select a group; two fingers pan and zoom. Tap the minimap to jump the camera.
- Use the command panel tabs: BASE, INFANTRY, VEHICLES, AIR, COMMAND, UPGRADES, OPERATIONS and GENERAL. Selecting a friendly facility or unit opens the most relevant page.
- Switch the interface between English and Arabic using the language buttons in the deployment screen or GENERAL page.
- OPERATIONS shows live progress for Relay ownership plus optional industry, research and field-roster milestones. Scroll inside the tab to see all cards.
- In GROUPS, use Save/Load buttons to store four selected squads for quick recall.
- Pause stops the simulation and exposes Save, Load and Restart.

## Desktop controls

- Left-click selects one friendly unit; double-click selects friendly units of the same type currently visible on screen. Q selects visible combat units; E selects units of the selected type; H centers the camera on your base.
- Left-drag draws the blue selection box; hold Shift to add/toggle units.
- Right-click open ground issues Move; right-click a visible rival unit or building issues Attack/Structure Attack; right-click a damaged friendly structure with Engineers selected issues Repair.
- Right-drag or WASD/arrow keys pan the camera.
- Mouse wheel zooms.
- Escape pauses/resumes.
- Ctrl+1 through Ctrl+4 stores the current selection as a control group.
- Press 1 through 4 to recall the saved control group.
- Click visible rival units/buildings to order an attack.

## Unit roles

- Surveyor: low-cost scouting, vision and Relay capture.
- Engineer: strongest capture contribution; repairs damaged friendly structures but is not a combat unit.
- Sentinel: mobile-combat role.
- Bulwark: slow heavy specialist for structure pressure.
- Aegis: reduces some incoming game damage for nearby allies.

## Command modes

- Move: squad follows a destination using LINE, COLUMN or WEDGE destination spacing.
- Attack-Move: squad advances to a chosen destination and engages visible contacts along the way.
- Hold Position: units can engage nearby contacts but do not chase beyond their local hold area.
- Stop: halts the selected squad.
- Rally: newly produced friendly units move toward the selected rally point.
- Structure Attack: selected combat units pressure a visible rival building.
- Repair: selected Engineers restore a damaged friendly structure using Energy.

Formation patterns currently shape destination offsets. They are not yet full obstacle-aware 3D pathfinding or collision-safe formations.

## Economy and construction

- Alloy and Energy are separate player resources.
- Extractors must be placed next to an active Alloy deposit; deposits have finite reserves.
- Generators increase Energy income.
- Relay ownership increases income.
- Workshops produce ground units after resource costs are paid. Build a Hangar to queue Wraith aircraft separately.
- Bastions provide local base defense.
- Build a Research Lab to unlock advanced armor, anti-air and aircraft production, plus three Field Doctrines. Build a Hangar before queuing a Wraith.
- New buildings must be placed within your network and must not overlap existing structures.

## Field Doctrines

Each doctrine can be researched once after constructing a Research Lab:
- Armor: increases current and future friendly unit durability.
- Optics: extends friendly unit vision.
- Logistics: increases Alloy and Energy income.

## Armored and air combat\n\n- Bulwark and Vanguard turret assemblies rotate toward the current target.\n- Weapon fire is represented by traveling energy bolts, heavy shells or air-intercept missiles; damage resolves when the projectile reaches its target.\n- Ground units cannot engage aircraft. Skyguard is the dedicated Wraith counter; Bastions focus on ground targets.\n- When the rival detects your Wraith force, it can shift production toward Skyguard units.\n\n## Intelligence and special command

- Rival units/buildings outside friendly vision are hidden and omitted from the minimap.
- Radar Sweep requires Relay control, costs Energy, reveals rival contacts briefly and enters a cooldown.
- Signal Surge requires Relay control and Energy; it briefly boosts friendly movement, combat output and capture pressure, then recharges.
- Cover areas reduce some incoming game damage.
- Combat and Relay captures grant field experience; veteran ranks add a modest game bonus.

## General and Command Points

The GENERAL page shows rank, Command Points and the current production bonus. Promote the General when resources allow; each promotion increases production speed and Command Point capacity. Securing each distinct Relay can award a Command Point once per match. A Supply Convoy spends one Command Point and adds 150 Alloy and 100 Energy.

## Local save

Save and Load are available in the pause menu. Save version 6 records the economy, deposit reserves, unit/building positions and HP, veterancy, production queues, Relay ownership, camera, researched doctrines, four control groups and General progression. Saves remain local to this installation and are not synchronized across devices.

## Operations dashboard

The OPERATIONS tab reads the match state and displays the primary Relay requirement and optional milestones. It does not award resources or alter match rules. The two-Relay requirement remains the actual victory condition.

## Known limitations

- One scenario and two sides, with an expanded but still small original roster.
- The operations cards are supporting progress indicators, not a full campaign, mission-chain or achievement system.
- Procedural 3D vehicles and structures, low-poly scenery, road and rubble dressing, stylized explosions/smoke/dust and synthesized positional sound cues. High-detail authored assets, skeletal animation and a composed soundtrack remain future work.
- Movement and formations are simplified; full 3D pathfinding, obstacle avoidance and robust crowd movement remain future work.
- Rival AI now assigns capture, escort, support, assault and air-defense roles across Relay objectives, holds a guard on quiet captured sites and shifts toward visible threats. It remains a bounded skirmish director, not a full strategic planner.
- No campaign, multiplayer, replay system or complete technology tree yet.
- Physical Android testing across devices is still required.


## Rival tactical behaviour (0.9.0)

Observe the opponent before committing your full force:
- Surveyors and Engineers attempt to secure neutral or player-held Relay sites.
- Sentinels and heavy armor are assigned escort or assault lanes according to site ownership and visible pressure.
- Aegis supports lanes with capture forces; Skyguard prioritizes visible air threats.
- Once the rival secures a quiet Relay, it tends to leave one guard and redeploy surplus capture units.
- A visible player push keeps rival defenders committed to that Relay until the pressure changes.

Orders are deliberately sticky so rival squads do not abandon every destination as soon as they arrive. A visible enemy can still interrupt capture by contesting the site or drawing units into combat.


## Deployment and HUD interface update

The deployment screen now presents the selected operation, primary objective, field statistics and command briefing in a responsive two-column panel. It scrolls on short landscape viewports, exposes a focus path for keyboard/gamepad navigation and remembers the sound preference alongside the already-persistent language setting.

The BASE, UNITS, ORDERS, GROUPS and INTEL command pages now wrap their action grids in vertical ScrollContainers. Short phone screens can reach every row instead of clipping the lower buttons. Action targets have a 42-pixel minimum height and keyboard/gamepad focus.


## 1.25.0 — clearer battlefield and compact phone HUD

- The main terrain uses one continuous surface; exploration fog is a single softened overlay rather than separate square tiles.
- The minimap and camera controls stay in a compact floating corner panel instead of consuming the lower command deck.
- The lower deck is shorter on landscape phones. Selection details can scroll when a selected unit has several quick commands, while contextual action pages retain large touch targets.
- The resource rail uses a light surface with darker labels for clearer contrast.
- The desktop layout restores a larger minimap and command deck when the viewport has sufficient height.


## 1.26.0 — splash export reliability

- The opening background now loads through Godot's imported texture resource pipeline, so the artwork is packaged with Android exports.
- The splash regression test verifies that the displayed background keeps its original imported resource path.
- Version: 1.26.0 · Android versionCode: 38. The debug APK still requires direct device testing; splash visibility has not been physically verified on a handset.


## 1.27.0 — new cinematic startup

- Startup now begins with gold particles assembling the FRONT LINE wordmark on a dark cinematic field.
- The second supplied artwork appears with an original synthesized whoosh, followed by the supplied Arabic title artwork as the final full-screen start cover.
- Tap anywhere on the final title artwork, click, or press Enter/Space to open the existing start menu. The cover does not disappear automatically.
- Audio cues respect the existing global sound preference and volume mix. Version: 1.27.0 · Android versionCode: 39.
- Confirm the full intro, sound level and touch response on a physical Android device; CI validates imported assets and scene logic only.


## 1.28.0 — distinctive theatre landmarks

- Relay Plateau now has a distant industrial overwatch gantry.
- Frostline has a large sensor observatory dome.
- Redstone has a tall excavation derrick.
- Greenbelt has a glass bioresearch pavilion and storage tanks.
- Harbor District keeps its port cranes, quays and cargo vessel as its distinctive skyline.
- These are visual landmarks only: they do not block units or change map objectives, resources or movement. Version: 1.28.0 · Android versionCode: 40.
- Check scale, visibility and sustained performance on a physical Android device.


## 1.29.0 — mobile controls and economy guide

- **Move a unit:** tap a friendly vehicle or squad, then tap open ground at the desired destination. A visible rival contact gives the corresponding in-game order. Drag briefly to pan; press and hold, then drag to select a group. Pinch with two fingers to zoom and pan.
- The selected-unit panel now repeats the essential tap-to-move instruction. Units ease into motion and slow as they reach their destination; heavier vehicle classes turn more slowly.
- Tap the **? / ؟** button on the resource rail to open the scrollable Economy Guide:
  - Extractor beside a deposit → Alloy.
  - Generator → Energy; units and completed facilities consume Energy as upkeep.
  - Controlled Relay → additional Alloy and Energy income.
  - Market sale → Credits.
  - Trade Exchange → automatic sale of surplus Alloy, keeping a 160-Alloy reserve.
- Build a **Trade Exchange** from the BASE page (260 Alloy + 110 Energy). A completed facility sells up to 1.25 surplus Alloy per second at the current market price. It pauses when market stock or the Credits cap is full, and does not operate in guided training.
- **Dismantle:** select one of your non-Command-Hub facilities, tap Dismantle, then tap the confirmation button again. A completed facility returns 35% of its Alloy and Energy build cost; an unfinished one returns less. The Command Hub cannot be dismantled.
- Guided training now presents its instructions as a commander speech bubble with a portrait and a brief UI cue. This is on-screen text guidance, not recorded voice acting.
- The battlefield uses one batched, soft contact-shadow layer for structures and ground units. The Android launcher icon remains; the extra logo on the home screen and system splash is removed.
- Version: 1.29.0 · Android versionCode: 41. Physical Android touch, layout and sustained-performance verification remain outstanding.
