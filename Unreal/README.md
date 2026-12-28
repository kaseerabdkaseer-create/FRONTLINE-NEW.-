# FRONTLINE — Unreal Engine 5.9

This is the isolated Unreal project. The Godot project at the repository root is preserved and is not modified by this migration.

## Current state

- Unreal project descriptor and C++ runtime module scaffold created.
- Game mode and player controller entry points created.
- Android and Windows are declared as target platforms.
- No Unreal Engine binaries have been built or bundled yet.
- No playable map, gameplay systems, or APK exist in this scaffold yet.

## Planned prototype order

1. RTS camera and touch-friendly selection.
2. Player and AI opponent bases.
3. Build placement and economic buildings with visible income/cost.
4. Unit production, movement, and combat.
5. Android packaging and device testing.

All gameplay code and assets are to be added under this `Unreal/` directory. Do not replace or delete the original Godot files during migration.
