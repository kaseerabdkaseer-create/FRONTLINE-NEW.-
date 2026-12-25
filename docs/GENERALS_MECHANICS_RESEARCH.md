# Classic RTS Mechanics Research and FRONTLINE Adaptation

Research date: 25 December 2026.

## Design reference

Command & Conquer: Generals and Zero Hour are references for broad RTS structure and player decisions, not content to reproduce. Their genre strengths include:
- Continuous base construction and resource logistics.
- Distinct unit roles with meaningful counters.
- Direct selection and a compact command vocabulary.
- Strategic objectives beyond simply eliminating every unit.
- Technology/upgrade choices and asymmetric economic or tactical identities.
- Veteran units that gain value from surviving and contributing.
- A rival AI that expands, pressures objectives and forces adaptation.
- Skirmish scenarios, maps and campaign progression.

Sources consulted:
- Generals manual: https://cnc.community/files/file/12-command-conquer-generals-manual/
- Generals Zero Hour strategy reference: https://strategywiki.org/wiki/Command_%26_Conquer:_Generals_-_Zero_Hour
- Community archive and gameplay materials: https://www.cnc.community/
- Unit veterancy reference: https://strategywiki.org/wiki/Command_%26_Conquer:_Generals/Units
- General's abilities overview: https://strategywiki.org/wiki/Command_%26_Conquer:_Generals/General%27s_Abilities

Exact game data, wording, art, maps, factions, unit identities, names and missions are not copied. FRONTLINE uses original near-future industrial fiction, the Relay Belt scenario and new roles.

## Mechanics mapped to FRONTLINE

| Broad RTS principle | FRONTLINE's original adaptation |
|---|---|
| Economy and collection | Alloy and Energy, finite deposits, Extractors, Generators and Relay income. |
| Base building | Command Hub, Workshop, Generator, Extractor, Relay beacon, Bastion, Research Lab and Hangar. |
| Unit roles and counters | Surveyor (scout/objective), Engineer (repair/support), Sentinel (field combat), Bulwark (siege tank), Aegis (nearby mitigation), Vanguard (main tank), Skyguard (air counter), Wraith (VTOL). |
| Orders and formations | Select, move, attack, structure attack, repair, rally and LINE/COLUMN/WEDGE destination patterns. |
| Map information | Vision radii, hidden rival contacts and a limited-duration Radar Sweep. |
| Veterancy | Field experience from combat and Relay captures; three ranks with visible markers and modest combat bonuses. |
| Defensive positioning | Neutral cover zones mitigate part of incoming game damage; Bastions defend against ground units while Skyguards counter aircraft. |
| Objective pressure | Win by holding two of three Relay stations for 32 continuous seconds or disabling the rival Command Hub. |
| Rival adaptation | AI production adjusts to visible infantry, heavy armor and Wraith aircraft; Skyguard is selected as the first air counter. |
| Weapons and impact | Abstract projectiles travel through the scene and resolve game damage on impact; tank turrets track their target. |\n| Air/ground domain | Wraith aircraft cannot be targeted by ordinary ground squads; dedicated Skyguard units provide the counter. |\n| Continuity | Local save/load retains resources, deposits, structures, Workshop/Hangar queues, unit positions, HP, veterancy, Relay state and formation choice. |

## Strategic decisions

1. Economy versus immediate force: build income infrastructure or invest in a combat/support unit now.
2. Recon versus commitment: Surveyors see farther and secure objectives; they are inefficient in sustained combat.
3. Role coverage: Sentinels protect groups, Bulwarks pressure structures, Aegis units improve nearby survivability, Engineers restore infrastructure.
4. Objective versus combat: units assigned to an attack or repair task do not contribute to Relay capture until reassigned.
5. Information versus timing: Radar Sweep costs Energy and has a cooldown; use it when the reveal can change a decision.
6. Position versus speed: formation patterns and cover positions reward deliberate routes rather than sending all units directly across the map.
7. Preserve experience: veteran units gain value, making retreat and repair meaningful decisions.

## Current prototype boundaries

This is a strategy-system prototype, not a finished Generals-scale RTS:
- One scenario and map, two sides and an expanded but still limited original roster.
- Procedural 3D placeholder geometry rather than final production models.
- Simplified movement and group destination offsets; robust 3D pathfinding, obstacle avoidance and collision-safe formations remain future work.
- A limited rival planner rather than a full difficulty-scaled strategic AI.
- No campaign, multiplayer, replay system or full technology tree yet.
- Physical-device testing is still required.

## Verification plan

- Test choices in repeatable skirmish situations.
- Test at least one direct counter and one edge case for every role.
- Check the same situation at low and high frame rates.
- Verify touch input and landscape HUD on device.
- Save during a match and restore HP, units, resources, deposits and objectives.
- Compare AI openings under fixed conditions.
- Keep balance values centralized and revise them against observed behavior, not intuition alone.
