---
name: frontline-general-progression
description: "Plan and maintain the original FRONTLINE General system, Command Points, ranked passive bonuses, active command abilities, balance and save compatibility."
---

# FRONTLINE General Progression

## Role
The General is a match-level progression layer. It should offer a small number of strategic decisions that influence the whole force without replacing the player's direct squad commands.

## Current prototype contract
- General rank starts at 1 and has a cap of 3.
- Promotions cost in-game Alloy and Energy, increase the Command Point capacity, and add a passive production bonus.
- Securing each distinct Relay can award one Command Point once per match.
- A Supply Convoy consumes one Command Point and grants its documented in-game resource bundle.
- General rank, CP, CP capacity and awarded Relay names must persist in local saves.

## Design rules
- Every promotion cost must be recoverable through normal match play.
- Each active ability must have a clear cost, cooldown or prerequisite and a readable result.
- CP rewards must not duplicate when a Relay is lost and recaptured or after a save/load.
- Keep passive bonuses bounded and easy to explain.
- Avoid a General skill tree with many untested bonuses; prove a few distinct choices first.
- Add a migration whenever the save schema changes.

## Balance and verification
Test starting and late-match economy, CP cap, repeated Relay ownership changes, unavailable resources, max rank, match-end behavior, supply rewards, save/load, pause/resume and both factions. Verify the General page updates as soon as the underlying state changes.
