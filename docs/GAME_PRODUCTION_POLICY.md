# FRONTLINE — Game Production Policy

This document defines the standards used to design, implement and review FRONTLINE. It is an internal production rulebook, not a promise that every listed target has already been achieved.

## 1. Player experience
The moment-to-moment loop should be understandable:
1. Observe the map, resources, objectives and available information.
2. Choose a useful economic, progression or movement decision.
3. Issue a clear command.
4. Receive immediate visual, audio and interface feedback.
5. Understand what changed and what can be done next.

Every feature must improve this loop or provide a deliberate new choice. Avoid feature count as a substitute for depth.

## 2. Original identity and content
- FRONTLINE has its own setting, factions, unit and structure names, maps, visual language, writing and interface.
- Other games may be studied for broad genre conventions and design patterns only.
- Do not copy distinctive characters, art, textures, models, audio, maps, dialogue, logos or proprietary source code.
- Record asset origin, author, license and modification notes before adding third-party content.
- Prefer original procedural assets or properly licensed resources with clear provenance.

## 3. Gameplay and balance
- Keep rules readable and internally consistent.
- Each unit, structure, resource and objective must have a clear role and trade-off.
- Prefer a few meaningful interlocking systems to many disconnected mechanics.
- Separate UI display from authoritative simulation values.
- Test economy and objective changes against starting conditions, edge cases and repeated play.
- Difficulty should challenge the player without relying on hidden rule changes.
- Keep fictional combat abstract and game-specific; do not model real-world procedures or operational instructions.

## 4. Art direction
- Target stylized-realistic 3D: coherent proportions, designed silhouettes, disciplined materials, readable lighting and environmental storytelling.
- Use the industrial palette defined in `docs/ART_DIRECTION_BIBLE.md`.
- Make the primary objectives easy to locate at standard camera distance.
- Add detail in layers: composition first, large forms second, medium forms third, small accents last.
- Effects must communicate state, not obscure the map or interface.
- Validate the Compatibility renderer before relying on any shader or lighting feature.

## 5. Interface and accessibility
- Design Android landscape first, then preserve desktop mouse/keyboard behavior.
- Use responsive anchors and containers; scroll long content rather than clipping it.
- Use concise wording, clear focus/selection states and readable contrast.
- Never encode critical information using color alone.
- Keep pause, sound, save/load and match-complete states obvious.
- Commands and buttons must have a working action and visible feedback.

## 6. Performance targets
- Establish a reliable baseline on the actual device before optimizing.
- Use 30 FPS / 33.3 ms frame time as the minimum sustained Android preview target; treat 60 FPS as a stretch target for capable devices, not a claim.
- Measure frame-time distribution, memory, load time and sustained-session behavior.
- Reuse meshes/materials, bound temporary effects and keep decorative scene complexity under control.
- Do not claim a performance target has been met without device measurements.

## 7. Engineering and testing
- Keep new systems modular and document their state contract.
- Avoid unrelated refactors in a feature slice.
- Preserve save compatibility or add a tested migration.
- Required CI sequence: import, GDScript parse, main-scene boot, focused system tests, Android export and release-asset verification.
- Add a regression test for every important new rule.
- A headless test cannot prove visual readability, touch comfort, performance or gameplay feel.

## 8. Definition of done
A feature is complete only when:
- Its purpose and player-facing behavior are documented.
- Its implementation is integrated with the current game state.
- Its failure/empty/pause cases are considered.
- Relevant automated checks pass.
- The Android build is successfully exported when the change affects the game.
- Remaining visual and device validation is reported honestly.

## 9. Scope discipline
Develop the game in complete, reviewable slices. Prefer a playable vertical slice over a large collection of half-finished systems. Keep a visible list of known limitations and revisit them before expanding content.
