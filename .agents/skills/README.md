# FRONTLINE Agent Skill Library

This folder contains project-local skills for Codex and compatible agents. Read the matching skill before changing a subsystem; load only what the current task needs.

| Work area | Skills to read first | FRONTLINE application |
|---|---|---|
| Art direction and asset consistency | `gamedev-art-direction` | One visual bible, shared materials, coherent scale and silhouettes |
| Lighting and scene presentation | `gamedev-lighting`, `gamedev-godot-visual-polish`, `godot-3d-essentials` | Key/fill/rim lighting, sky/fog/tonemapping, mobile-cost checks |
| Environment meshes and surfaces | `gamedev-procedural-modeling`, `gamedev-texture-authoring`, `godot-shaders` | Modular industrial props, PBR surfaces, shader validation |
| Animation and camera | `gamedev-animation`, `godot-animation`, `gamedev-camera` | Readable motion, smooth camera response and transitions |
| Sound and music systems | `godot-audio` | Audio buses, spatial cues, mix controls and bounded polyphony |
| Menus and HUD | `godot-ui-control`, `godot-mobile`, `frontline-web-design` | Responsive layouts, touch targets, safe areas and clear states |
| RTS commands/navigation | `frontline-tactical-ai`, `godot-3d-gameplay`, `frontline-rts-controls` | Selection, blue marquee, Shift-add, right-click orders and touch parity |
| General progression | `frontline-general-progression`, `game-balance` | Command Points, ranked bonuses, Supply Convoys, persistence and economy balance |
| Localization | `frontline-localization`, `godot-ui-control` | Arabic RTL, English LTR, saved language preference and string-key completeness |
| Test and performance | `gamedev-performance`, `godot-mobile`, `godot-gdscript-headless-testing` | Frame-time, draw-call, memory, import and regression checks |
| Systems and strategic clarity | `game-mechanics-design`, `game-systems-design`, `game-balance`, `frontline-rts-director`, `frontline-game-production` | Clear objectives, resource choices, vertical slices and measured balance |
| Project architecture | `frontline-system-architecture` | State ownership, component boundaries, data contracts and save compatibility |
| Mobile interface and input | `frontline-mobile-ui-ux` | Responsive landscape UI, scroll behavior, touch feedback and desktop parity |
| Procedural 3D world art | `frontline-world-art` | Shared materials, readable modular props and Compatibility-renderer constraints |
| Verification and release | `frontline-game-quality` | Import, parse, smoke tests, Android CI and evidence-based release claims |

## General game-production practice

Use `frontline-game-production` for scoping and coordinating a feature that crosses disciplines. Use the project-owned architecture, mobile UX, world-art and quality skills for implementation review. Cross-engine concepts are adapted to Godot 4.8 instead of copied as engine-specific code.

## Quality loop

**Inspect → specify → build one subsystem → run automated checks → inspect a rendered capture → measure → keep or revert.** A successful import/export is not proof of visual quality or good controls. Android performance must be measured on a physical device.

## Imported skill sets and licenses

- Six Godot 4.8 skills from [awesome-gamedev-agent-skills](https://github.com/gamedev-skills/awesome-gamedev-agent-skills), Apache-2.0.
- Eight art, lighting, modeling, texturing, animation, camera, performance and Godot visual-polish skills from [ForgeSkills](https://github.com/sekaikx/ForgeSkills), Apache-2.0.
- Existing Godot skills from [pbzona/godot-skills](https://github.com/pbzona/godot-skills), MIT.
- Original FRONTLINE-specific director, tactical-AI and web-design skills remain project-owned.

Upstream skill text is retained as craft guidance. No upstream game source code or game art assets were copied.


## Original FRONTLINE production skills
- `frontline-game-production`
- `frontline-system-architecture`
- `frontline-mobile-ui-ux`
- `frontline-world-art`
- `frontline-game-quality`
- `frontline-rts-controls`
- `frontline-general-progression`
- `frontline-localization`

## Additional upstream collections reviewed
- [vl4dt/godot-skills](https://github.com/vl4dt/godot-skills) — architecture, code quality, debugging, headless workflow, UI and performance.
- [awesome-gamedev-agent-skills](https://github.com/gamedev-skills/awesome-gamedev-agent-skills) — game feel, level design, input, visuals, assets and UI/UX.
- [TheMarco/godot-game-skills](https://github.com/TheMarco/godot-game-skills) — procedural worlds, production verification and performance measurement.
- [ThiagoFdaSLopes/game-dev-skills](https://github.com/ThiagoFdaSLopes/game-dev-skills) — engine-agnostic plan/implement/debug/review workflow.

Only original project-specific guidance is stored for these additions; no upstream source code, game assets or skill text is copied.
