---
name: frontline-rts-director
description: Plans, implements and reviews original real-time strategy systems in FRONTLINE. Use for base building, economy, unit roles, counters, upgrades, objectives, skirmish AI, veterancy and match pacing.
---

# FRONTLINE RTS Director

## Project identity and constraints

FRONTLINE is an original near-future industrial RTS. Treat Command & Conquer: Generals as a reference for genre structure and player decisions, never as a source to copy units, factions, maps, missions, names, UI, dialogue, models, sound or proprietary values.

The game must remain an RTS: the simulation continues in real time while players build, gather resources, select teams, issue orders, contest territory and react to opponents.

## Core loop

Observe the battlefield → choose an economic or tactical priority → issue a command → units/buildings execute → the world state and information change → the player adapts.

Every system must support at least one meaningful player decision. Avoid feature lists that do not change the player's choices.

## Strategic pillars

1. Economy: resource sources, sinks, stores and limits must be visible and consequential.
2. Infrastructure: buildings expand production, defense, access, repair or information.
3. Unit roles: each unit has a clear job, a strength, a weakness and at least one counter.
4. Command: selection and order semantics must be predictable; UI must report whether the order was accepted.
5. Information: scouting, visibility and reconnaissance should influence route and timing decisions.
6. AI: the opponent must expand, defend, produce and respond to what the player does.
7. Victory: objectives should reward strategic control, not only unit destruction.
8. Feedback: HP, damage, captures, queues, upgrades and orders must be legible without colour alone.

## Unit role cards

For every new unit, write:
- Battlefield job.
- Resource cost and production time.
- HP, speed, vision and capture contribution.
- Combat contribution and valid targets.
- What it counters.
- What counters it.
- How a player recognizes it at gameplay camera distance.
- Which test proves the role is useful.

Current roster:
- Surveyor: inexpensive scout and objective team.
- Engineer: high capture contribution and repair specialist, weak combat.
- Sentinel: field-combat role.
- Bulwark: slow, durable pressure against structures.
- Aegis: support aura that reduces nearby damage.

Do not add a new role unless it creates a different decision. Avoid two units that differ only by HP.

## Economy contract

Every economic building must have an explicit source/sink and team ownership:
- Extractors drain a finite deposit and stop when it is depleted.
- Generators increase Energy income.
- Relays add an economic benefit while controlled.
- Unit/building production consumes resources up front.
- Repairs consume Energy or the rival's supply budget.
- Deposits are finite; expansion must be useful over time.

Keep rates/costs centralized, display rounded values to players, and test for negative balances, depletion, duplication and runaway income.

## Order contract

Orders are intent, not direct transform writes:
- Move clears attack/repair intent and assigns a destination.
- Attack targets a visible valid hostile.
- Structure attack targets a visible hostile building.
- Repair is assigned to Engineers and friendly damaged buildings.
- Rally affects newly produced friendly units only.
- Changing order cancels the previous incompatible order.
- Invalid/dead targets are cleared safely.

LINE/COLUMN/WEDGE describe destination offsets, not a full pathfinding solution. Do not claim obstacle-aware formations until that is built and tested.

## AI contract

Use a small explicit decision loop:
1. Validate current objective and target.
2. Keep a target while it remains useful.
3. Choose a Relay based on distance, ownership and current pressure.
4. Produce a role that responds to visible player threats.
5. Spend only what the rival economy can afford.
6. Avoid switching orders every frame; update at a controlled interval.
7. Verify AI doesn't see hidden player units through fog unless a reveal ability is active.

## Quality gates

- Every unit has valid HP and cooldown bounds.
- Dead units are removed from groups, selection, and target references.
- No friendly fire unless a defined game rule asks for it.
- Capture is paused/contested when opposed units are present; units busy attacking or repairing don't capture.
- A destroyed Command Hub ends the match.
- Save/load restores all state that affects the next decision.
- AI behavior is tested in fixed repeatable openings.
- Android touch UI is tested at actual viewport sizes.
- CI import/smoke/export success is not a substitute for a physical-device playtest.

## Safety and originality

All combat values and effects are fictional game abstractions. Do not translate game mechanics into real-world tactical guidance, weapon performance, attack plans or operational procedures.
