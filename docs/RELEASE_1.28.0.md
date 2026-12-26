# FRONTLINE 1.28.0 — Distinctive theatre landmarks

**Engine:** Godot 4.8  
**Targets:** Android landscape and desktop  
**Version:** 1.28.0  
**Android versionCode:** 40

## Environment update

Each theatre now has a recognizable distant skyline feature:

- **Relay Plateau:** an original industrial overwatch gantry.
- **Frostline:** a large sensor observatory dome.
- **Redstone:** a tall excavation derrick with adjacent storage silos.
- **Greenbelt:** a glass bioresearch pavilion with tanks and service pipes.
- **Harbor District:** retains its existing cranes, quays and cargo-vessel landmark.

The new structures use project-authored procedural meshes and existing project materials. They are placed outside the central combat lanes, add no collision bodies, do not change pathfinding, objectives or resource placement, and disable detail-mesh shadow casting to limit extra mobile rendering cost.

## Validation gate

Godot 4.8 resource import, the RTS integration suite and main-scene smoke must pass. Android export and APK publication must also succeed before the build is described as released.

Physical Android visual review and sustained frame-rate / thermal testing remain separate acceptance items.
