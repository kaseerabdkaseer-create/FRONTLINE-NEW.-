# GitHub Skills Research for FRONTLINE

Research date: 25 December 2026.

This document records skills and open-source RTS projects examined for the FRONTLINE development workflow. References are used as craft guidance; their game-specific content, assets, code, factions, maps, names and presentation are not copied into FRONTLINE.

## Skills selected for direct use

The following MIT-licensed Godot skills are stored in .agents/skills/ with the upstream MIT license at .agents/skills/THIRD_PARTY_LICENSES/pbzona-godot-skills-MIT.txt.

| Skill | How it is used in this project |
|---|---|
| game-mechanics-design | Defines repeated strategic decisions, readable consequences, counterplay and testable gameplay loops. |
| game-balance | Centralizes unit/resource values and encourages measurable balance contracts, simulations and regression checks. |
| game-systems-design | Reasons about economy, combat, map control, progression and feedback as interacting systems. |
| godot-mobile | Guides landscape layout, touch input, safe areas, lifecycle, Android export and mobile profiling. |
| godot-3d-gameplay | Guides Godot 4 3D environments, camera, lighting and practical verification. |

Upstream repository: https://github.com/pbzona/godot-skills

## Additional references studied

- lampe-games/godot-open-rts: an open Godot RTS example. Its feature set includes resources, unit types, AI skirmish play, fog of war, minimap and group movement. It targets Godot 4.3, so APIs must be checked before use. It is a feature reference only; no game assets or implementation code are copied. https://github.com/lampe-games/godot-open-rts
- twglhk/gamedev-agent-skills: a multi-discipline collection covering design, Godot, 3D art, animation, VFX, sound, UI and marketing. Its README describes the scope and team handoffs. The license was not confirmed during this review, so no files are copied. https://github.com/twglhk/gamedev-agent-skills
- grndctrl/godot-skills: function-first Godot organization and naming guidance. Applied only to new files; existing paths are not moved automatically. https://github.com/grndctrl/godot-skills
- hbilal9/godot-ai-skills: development-agent routing across gameplay, graphics, UI, audio, debugging and QA. https://github.com/hbilal9/godot-ai-skills
- setcodes/gamedev-skills: Godot gameplay/combat/AI implementation and review workflow. https://github.com/setcodes/gamedev-skills
- anthropics/skills frontend-design: reference for intentional visual identity, hierarchy and responsive design. https://github.com/anthropics/skills
- web-design-guidelines: accessibility, touch targets, responsive behavior and internationalized interfaces. https://github.com/vercel-labs/web-design-guidelines

The upstream Godot navigation skill contains 2D-specific examples. Its key architecture principle is retained—separate command intent, pathfinding, movement execution, target selection and combat state—but its NavigationAgent2D snippets are not pasted into this 3D project. Full 3D navigation must use the Godot 4.8 3D API and be tested against this project's scene.

## Project-local skills

Original FRONTLINE-specific skills are stored at:
- .agents/skills/frontline-rts-director/SKILL.md
- .agents/skills/frontline-tactical-ai/SKILL.md
- .agents/skills/frontline-web-design/SKILL.md

They turn the research into project-specific implementation rules, constraints and review checks.


## Additional cross-discipline skill research (0.6.0)

The 0.6.0 review broadened beyond renderer-specific techniques into the production disciplines that make a complete game coherent:

- [vl4dt/godot-skills](https://github.com/vl4dt/godot-skills): project architecture, GDScript patterns, debugging, headless workflow, physics, UI and performance. Check all API examples against this project's Godot 4.8 version.
- [awesome-gamedev-agent-skills](https://github.com/gamedev-skills/awesome-gamedev-agent-skills): cross-discipline prompts for game AI, game feel, UI/UX, level design, input systems, visuals, asset creation and optimization.
- [TheMarco/godot-game-skills](https://github.com/TheMarco/godot-game-skills): production lessons for procedural worlds, persistent world state, 3D prop integration, verification and measured performance.
- [ThiagoFdaSLopes/game-dev-skills](https://github.com/ThiagoFdaSLopes/game-dev-skills): an engine-agnostic workflow split across planning, implementation, debugging and review.

### What changed in FRONTLINE practice

- Feature work requires a documented player problem, a small complete vertical slice and measurable acceptance checks.
- The core play loop is reviewed as observe → decide → command → feedback → understand.
- HUD elements must show live state, remain legible on landscape phones and avoid clipping longer content.
- World-art additions use original modular geometry and shared materials; static dressing remains separate from interactive game state.
- QA reporting separates headless validation, Android export, rendered review and physical-device testing. One never implies another.

### Project-owned skill additions

Original FRONTLINE-specific workflows are stored at:
- `.agents/skills/frontline-game-production/SKILL.md`
- `.agents/skills/frontline-system-architecture/SKILL.md`
- `.agents/skills/frontline-mobile-ui-ux/SKILL.md`
- `.agents/skills/frontline-world-art/SKILL.md`
- `.agents/skills/frontline-game-quality/SKILL.md`

These documents summarize applicable engineering practices in original wording. Upstream code, game assets and skill text have not been copied into this repository.


## 0.9.0 focused review (25 December 2026)

This pass applies a targeted subset of game-development guidance rather than importing a large unrelated skill pack:

- `.agents/skills/frontline-tactical-ai/SKILL.md`: stable target intent, staggered target acquisition and crowding review.
- `.agents/skills/frontline-mobile-ui-ux/SKILL.md`: readable landscape HUD, explicit match-end feedback and concise touch-first reporting.
- `.agents/skills/frontline-game-quality/SKILL.md`: non-zero test exit status, bounded scene smoke run and honest Android-device QA reporting.
- `.agents/skills/game-balance/SKILL.md`: resource caps, economy income visibility and separated strategic roles.
- `.agents/skills/gamedev-performance/SKILL.md`: reduce repeated mesh/material allocation and high-frequency scans before adding render cost.
- `.agents/skills/gamedev-godot-visual-polish/SKILL.md`: preserve the Compatibility renderer constraints; avoid Forward+-only effects on the Android target.
- `.agents/skills/godot-ui-control/SKILL.md` and `.agents/skills/godot-gdscript-headless-testing/SKILL.md`: UI controls, test-runner exit status and CI log handling.

External cross-checks:
- `pbzona/godot-skills`: https://github.com/pbzona/godot-skills
- `hbilal9/godot-ai-skills`: https://github.com/hbilal9/godot-ai-skills
- Godot 4.8 renderer selection and performance: https://docs.godotengine.org/en/4.8/tutorials/rendering/renderers.html and https://docs.godotengine.org/en/4.8/tutorials/performance/index.html

Only practices applicable to this pinned Godot 4.8 project were applied. No upstream game assets or gameplay code were copied. The Android Compatibility renderer is retained; visual quality and frame-time claims still require rendered capture and physical-device profiling.
