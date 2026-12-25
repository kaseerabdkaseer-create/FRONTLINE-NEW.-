---
name: frontline-tactical-ai
description: Implements and reviews FRONTLINE unit commands, group formations, 3D movement intent, tactical target selection, skirmish AI, fog of war and combat-state correctness.
---

# FRONTLINE Tactical AI and Commands

## Architecture separation

Keep these concerns distinct:
- Selection: which friendly entities receive an order.
- Command intent: move, attack, attack-structure, repair, capture, rally.
- Movement execution: the one system that changes a unit transform.
- Target acquisition: which hostile is currently valid and useful.
- Combat: range, cooldown, game-only damage, mitigation, XP and death.
- Information: vision, hidden contacts, radar reveals.
- Presentation: rings, health bars, minimap, labels, hit flashes and sound.

A UI controller should use a unit's public command methods or shared order contract. It should not inspect arbitrary child nodes to decide what units can do.

## Unit state model

Use explicit states such as:
IDLE → MOVE → CHASE → ATTACK
IDLE/MOVE → REPAIR
ANY → DEAD

The order controller chooses intent; the unit simulation executes it. A move order should clear incompatible attack and repair targets. A target must be valid, hostile and visible under the project's fog rules before a direct attack is committed.

## Group command semantics

- Plain tap/click selects one friendly unit.
- Double tap selects friendly units of the same type.
- Drag box selects friendly units only.
- Empty-ground order moves the current selection.
- A visible hostile contact orders an attack.
- A visible enemy building orders structure pressure.
- A friendly damaged building can receive an Engineer repair order.
- A Relay tap sends the selection toward the objective.
- Rally point affects newly produced friendly units.

Group shape modes:
- LINE: offsets perpendicular to the destination direction.
- COLUMN: offsets along the destination approach.
- WEDGE: triangular stagger.
These are destination patterns. Do not label them full collision-safe formation navigation until that exists.

## 3D movement and navigation

The current blockout uses direct 3D ground movement over a mostly open test field. If adding proper 3D navigation:
1. Inspect Godot 4.8 3D navigation API and current scene before changes.
2. Bake or author a NavigationRegion3D suited to the terrain.
3. Use NavigationAgent3D to calculate paths and receive next path positions.
4. Keep a single movement authority per unit.
5. Apply avoidance only where it solves actual crowd behavior.
6. Repath on meaningful target changes or a controlled interval, not every frame.
7. Verify narrow passages, cover, structure collisions and crowded destinations.
8. Keep touch ground commands projected to the navigation surface; communicate when a destination is clamped.

The upstream Godot navigation skill used for command/targeting principles is 2D-oriented. Do not paste NavigationAgent2D snippets into this 3D game.

## Target acquisition and combat

- Stagger scans and avoid one full scene scan per unit every frame.
- Keep the current valid target unless another target is meaningfully better.
- Check target validity immediately before applying game damage.
- Stop or slow a unit when it enters abstract game attack range.
- Use game-time cooldowns and clearly communicated HP changes.
- Clear references when units/buildings are destroyed.
- Keep structure pressure on roles designed for it.
- Preserve recovery choices through retreat, repair or rally commands.

## Fog of war

- Player visibility is built from friendly unit/building vision radii and owned observation points.
- Hidden rival units/buildings do not appear on the minimap.
- Radar Sweep temporarily reveals contacts and must have clear cost/duration/cooldown feedback.
- AI should not gain omniscient information from hidden contacts unless the scenario explicitly grants it.
- Check visibility state on new spawn, movement, ownership change and after a radar pulse expires.

## AI decision loop

Run AI decisions at a deliberate interval:
1. Validate existing orders.
2. Identify strategically useful objectives.
3. Reassign idle units based on ownership and distance.
4. Check visible threats and protected infrastructure.
5. Choose production based on the player's current composition.
6. Check resources before spending.
7. Keep orders stable long enough for the player to read the opponent's intent.

## Tests

Test:
- dead target while moving/chasing/attacking;
- invalid target after load;
- competing units contesting a Relay;
- a combat unit leaving a Relay to fight;
- engineer repair stopped by destruction or full HP;
- Radar Sweep expiry;
- hidden unit on minimap;
- two groups crossing or crowding a waypoint;
- each formation with 1, 2, 3, 6 and 10 units;
- pause/resume during movement and combat;
- save/load with queue, damage, deposits and veterancy.
