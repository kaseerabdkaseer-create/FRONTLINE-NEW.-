# Skill Review Notes — FRONTLINE

Reviewed 26 December 2026.

## Skills and methods read

Existing project-local skills:
- game-mechanics-design
- game-balance
- game-systems-design
- godot-mobile
- godot-3d-gameplay
- frontline-rts-director
- frontline-tactical-ai
- frontline-web-design

Additional upstream skills reviewed and imported:
- Godot 3D scene fundamentals, Godot UI Control layout, spatial shaders, animation, audio and headless GDScript testing.
- Art direction, lighting, procedural modeling, texture authoring, animation, camera craft, performance budgets and Godot visual polish.

## Decisions for FRONTLINE

- The project is Godot 4.8 with the Compatibility renderer. Do not blindly copy Forward+-only render effects or examples.
- Define one art bible and shared material language before adding more unrelated decoration.
- Move beyond primitive box assemblies: author modular meshes and PBR materials, with pivots, normals, UVs and distance LODs checked in the RTS camera.
- Treat camera, input and navigation as part of gameplay quality. Use one command-intent layer for touch and desktop input.
- Replace direct straight-line movement in stages with tested navigation and crowd separation; maintain exactly one movement authority for each unit.
- Profile Android frame time, draw calls, texture memory, effect count and heat before raising visual quality settings.
- Headless tests validate logic and imports only. Require a rendered capture and device playtest for final visual/input claims.

## Sources and licenses

- https://github.com/pbzona/godot-skills — existing MIT-licensed skill set.
- https://github.com/gamedev-skills/awesome-gamedev-agent-skills — selected Godot 4.8 skills; Apache-2.0.
- https://github.com/sekaikx/ForgeSkills — selected craft and measurement skills; Apache-2.0.

License texts are retained under .agents/skills/THIRD_PARTY_LICENSES/.


## 0.9.0 review

Focused review covered match-result completeness, economy feedback, General rank incentives, AI target/crowd update cadence, shared mesh/material reuse, and CI test failure reporting. Android frame pacing, heat, touch feel and final image quality remain unverified until a physical-device run and rendered review are available.


## 1.17.0 visual, audio and runtime review

Focused pass reviewed:
- `.agents/skills/frontline-game-production/SKILL.md`
- `.agents/skills/frontline-game-quality/SKILL.md`
- `.agents/skills/frontline-mobile-ui-ux/SKILL.md`
- `.agents/skills/frontline-world-art/SKILL.md`
- `.agents/skills/gamedev-camera/SKILL.md`
- `.agents/skills/gamedev-godot-visual-polish/SKILL.md`
- `.agents/skills/gamedev-lighting/SKILL.md`
- `.agents/skills/gamedev-performance/SKILL.md`
- `.agents/skills/godot-audio/SKILL.md`
- `.agents/skills/godot-mobile/SKILL.md`
- `.agents/skills/godot-shaders/SKILL.md`
- `.agents/skills/godot-ui-control/SKILL.md`

Decisions:
- Retain Godot 4.8 Compatibility rendering for the current Android target; do not enable Forward+-only effects such as SSAO, SSIL, SDFGI or volumetric fog.
- Use two directional shadow splits for the balanced Medium profile; reserve four splits for High. Low disables real-time sun shadows.
- Remove shadow casting from tiny weathering batches and small rocks, keeping the large readable scene silhouettes.
- Prepare the splash audio stream once at startup and reuse it.
- Add restrained contrast/saturation grading and elevated interface panels, while preserving the original RTL/LTR flows and touch targets.
- Headless validation can check configuration and behavior, not actual mobile CPU/GPU frame time, heat, touch latency or final visual quality. Those still require a physical-device run.
