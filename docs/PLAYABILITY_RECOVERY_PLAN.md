# FRONTLINE — Playability Recovery Plan

Baseline: 1.23.0. Work branch: fix/beginner-playability-guide.

## P0 — Make the first match understandable
- Make Training the primary first-run action and keep Skirmish secondary.
- Replace the current long sequence of unexplained construction prompts with short, actionable steps that name the exact control (tap/click), exact unit/building, and expected result.
- Keep the tutorial panel away from the central battlefield and bottom command area; adapt layout for landscape phone safe areas and desktop.
- Show a persistent objective card: current task, progress, and next action.
- Add a visible highlight/pulse on the exact unit, structure, or command button. Never rely on text alone.
- Explain camera gestures and selection/move controls separately for touch and mouse/keyboard.
- Add a guided first combat and relay-capture lesson, then explain the actual victory condition.
- Provide a clear "Restart training" and "Return to main menu" path.

## P1 — Remove command-panel confusion
- Replace the tab-first mental model with a compact contextual command area.
- No selection: show only the most important global controls and a one-line hint.
- Engineer selected: show construction choices only.
- Workshop selected: show unit production choices and queue.
- Surveyor selected: show gather/supply and movement guidance.
- Unit group selected: show move, attack-move, stop, hold, and formation actions with plain-language labels.
- Hide irrelevant/locked commands or explain why they are unavailable.

## P2 — Make the economy legible
- Show Alloy, Energy, Credits, storage capacity, and income/change indicators in one stable HUD.
- Clearly distinguish passive Extractor income from Surveyor collection trips.
- Show the deposit target, Surveyor cargo, return trip, and a clear delivery event.
- Explain Generator power contribution and what happens when energy is insufficient.
- De-emphasize the market until the player has completed basic resource collection and construction.

## P3 — Verify the complete beginner loop
- Fresh start → training → economy → construction → production → movement → capture/defend → win/lose → results → replay.
- Test touch input and desktop input independently.
- Test Arabic RTL, safe areas, small phone landscape, and desktop scaling.
- Run Godot headless import, parser, gameplay tests, and Android export.
- Do not call the experience fixed until a human can complete the loop without external explanation.

## Existing 1.23.0 findings
- Training is already implemented in scripts/main.gd with 17 steps.
- It currently teaches camera, Engineer, Generator, Extractor, Workshop, Surveyor production, and movement.
- The existing training does not yet teach a complete combat/capture/victory loop.
- The UI uses a tabbed command panel and several advanced systems; this increases cognitive load.
- The project manual currently introduces scouting, finite deposits, Extractors, Generators, Warehouses, Engineers, and Relays in one block. Split this into staged in-game guidance.
- Economy is Alloy/Energy based, not a literal Generals Supply Dock/Cash economy. Preserve FRONTLINE's identity while borrowing clear feedback and contextual UI patterns.

## Acceptance criteria
A new player can launch a fresh game, complete the tutorial, explain where Alloy and Energy come from, build a Generator and Extractor, produce and move a unit, capture a Relay, and state the mission's win condition without help.
