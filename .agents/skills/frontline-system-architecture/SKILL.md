---
name: frontline-system-architecture
description: "Godot 4.8 architecture rules for FRONTLINE systems, scene composition, state ownership, UI updates, persistence and subsystem boundaries."
---

# FRONTLINE System Architecture

## Project constraints
- Godot 4.8 stable, GDScript and GL Compatibility renderer.
- Android is a primary target; keep scripts and static geometry lightweight.
- Check every API against the pinned engine version. Do not copy examples written for a different renderer or Godot release without verification.

## Boundaries
- Keep view code, game state, player intent, simulation updates and presentation effects conceptually separate.
- Use small scene/script components for new systems instead of adding another large block to `main.gd`.
- Use dictionaries/resources only with documented keys and safe defaults; avoid implicit cross-system mutation.
- Use direct references for close parent-child ownership and signals for decoupled events.
- Keep static art separate from interactive units and structures. Decorative art must not secretly alter simulation rules.
- Keep HUD widgets as views: they read state and report player input; they do not own economy or match rules.

## Runtime lifecycle
- Establish nodes and core systems before first UI refresh.
- Make pause and end-of-match states explicit.
- Bound per-frame work. Update expensive UI summaries on the existing HUD cadence, not once per unit per frame.
- Free temporary nodes and avoid creating unbounded effects or duplicate signal connections.
- Preserve local-save compatibility. Any data-schema change must update versioning, migration, and regression coverage.

## Review checklist
- Is state authoritative in one place?
- Does the widget handle missing/empty data?
- Are node lifetimes checked before use?
- Are signals connected once?
- Does the feature still work when paused, resumed and restarted?
- Can the feature be tested without opening a GUI?
