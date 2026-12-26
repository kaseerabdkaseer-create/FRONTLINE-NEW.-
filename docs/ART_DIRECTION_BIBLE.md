# FRONTLINE Art Direction Bible — Foundation

## Visual promise

A grounded near-future industrial plateau: monumental infrastructure, weathered service yards, mineral terrain, practical field equipment and a restrained original faction identity. The frame should feel layered and authored while staying readable from the RTS camera and affordable on Android.

This is an original visual language. Do not copy identifiable units, factions, logos, maps, screens, dialogue or proprietary assets from existing games.

## Art pillars

1. **Silhouette first.** A unit or structure must remain recognizable at default gameplay zoom before surface detail is added.
2. **One material language.** Painted metal, exposed steel, rubber, weathered concrete, glass, dust and mineral ground each have consistent roughness and material response.
3. **Layered scale.** Foreground road wear and debris, mid-ground infrastructure and terrain features, distant skyline and haze.
4. **Controlled color.** Neutral industrial base palette; cyan and warm orange remain restrained readability accents rather than broad surface colors.
5. **Cause-and-effect readability.** Selected, damaged, producing, contested and disabled states each have a distinct non-color cue as well as color.
6. **Performance is part of art direction.** Use modular meshes, shared materials, atlases, LODs, visibility ranges and bounded visual effects.

## Asset pipeline gates

- **G0 — Reference and purpose:** define one original use, scale, silhouette, camera-distance test and target budget.
- **G1 — Blockout:** grey model with correct dimensions and pivot; inspect in the actual RTS camera, not only in a close-up.
- **G2 — High-quality mesh:** bevel light-catching edges, clean topology, weighted normals, consistent scale and no stray geometry.
- **G3 — Surface:** UVs and consistent texel density; base-color, roughness, normal and ambient-occlusion maps where useful; do not bake lighting into albedo.
- **G4 — Engine:** export glTF/GLB; check transforms, normals, texture color space, materials, simplified collision and import settings.
- **G5 — LOD/performance:** author close, gameplay and distant representations; track triangles, materials, draw calls and texture memory per asset.
- **G6 — Evidence:** compare the same camera and lighting against the art target, check silhouette at phone scale, then profile the Android build.

## Scene composition

- Keep central objective lanes uncluttered; place heavier set dressing on map shoulders and in base yards.
- Use three depth bands: playable ground, mid-distance architecture, distant skyline.
- Use one dominant sun/key light, restrained ambient fill and selective accents.
- Fog must increase depth separation without hiding objective markers or unit silhouettes.
- Use shadow quality and distance appropriate to the orthographic camera; do not enable expensive screen-space features without profiling.

## Material targets

Authoring starting points only:
- Painted industrial metal: metallic 0.55–0.85, roughness 0.38–0.62.
- Bare steel: metallic 0.75–1.0, roughness 0.24–0.48.
- Rubber: metallic 0.0, roughness 0.75–0.95.
- Concrete/stone: metallic 0.0–0.12, roughness 0.82–1.0.
- Coated glass: metallic 0.15–0.45, roughness 0.12–0.30.
Tune under the project's real lighting, not by slider values alone.

## Camera and controls

- The default camera angle is the visual truth; check every asset at that zoom.
- Selection rings, order destinations, route previews and objective areas must remain readable over every ground material.
- Touch controls need large hit targets and clear separation between selection, camera movement, zoom and command issue.
- A missed tap must never silently issue a different command.
- Navigation, selection, command intent and movement execution remain separate systems.

## Quality gates

- No placeholder primitives in hero-facing shots or title/menu views.
- No AAA-quality claim without authored assets, consistent PBR materials, animation, inspected renders and device performance evidence.
- No release asset without a recorded source/license.
- If detail cannot be seen at the actual game camera, spend the budget elsewhere.


## 0.6.0 world landmark extension

Two substations and two storage yards extend the industrial skyline on the map shoulders. Their shared graphite, concrete, glass and amber materials reinforce the existing palette. Repeated rings, fins, conduits, framed windows and service platforms create medium-scale visual detail without competing with the Relay markers. Keep these landmarks static and non-interactive; they are scenery, not simulation structures.


## 1.7.0 — Greenbelt theatre and Android readability

- Greenbelt introduces a forest-edge silhouette, winding river, two distant service bridges and a restrained forest palette.
- Repeated trunks, canopies and understory are grouped with MultiMeshInstance3D rather than creating a separate scene node for every repeated leaf/prop.
- Gameplay Relay lanes, starting bases and map objectives remain visually open. Decorative river and bridges are scenery only and do not claim collision-aware navigation.
- The three original command profiles use distinct team signal accents: Atlas cyan, Northwatch green and Bastion amber. Accents remain limited to selected trim and signal parts rather than recolouring the entire vehicle/building.
- The economy HUD displays net Energy income and its operating upkeep. A large force should therefore require more generators and controlled energy income.
- The first five minutes of a Relay victory operation are an opening/expansion phase; Relay ownership can then trigger the extended hold timer. Destroying the rival Command Hub remains an earlier alternate victory condition.

## Licence and asset provenance gate

- The Greenbelt forest, river, terrain dressing and accent materials in this milestone are generated by original project scripts; no third-party mesh or audio library is bundled by this change.
- Existing GLB files in the repository were not added by this milestone. Their source and redistribution rights must be confirmed from their accompanying provenance before being advertised as cleared for public redistribution.
- MultiMesh is used for repeated foliage only. It does not imply LOD, wind animation, physical tree collision or obstacle-aware pathfinding.
- Maintain the actual Android render budget and verify the forest on a physical phone before increasing its density further.


## 1.10.0 — layered model-fidelity pass

- Tracked vehicles receive denser deck plating, wheel-face rings, hub caps, batched fasteners, engine vents, utility stowage and a dedicated turret surface pass.
- The Wraith aircraft receives a shaped cockpit visor, segmented wing panels, engine-rim details, landing skids and tail-fin layers.
- Surveyor, Engineer, Sentinel and Aegis support rovers receive a clearer cabin, windshield, wheel hubs, bumpers and role-specific exterior equipment.
- Every gameplay facility gets its own architecture detail kit: foundations, access frames, roof panels, cooling fins, vents, service pipes and signal elements.
- Repeating wheel hubs and fasteners use MultiMesh batches; shared mesh resources are cached. Keep the pass art-only and verify mobile frame pacing before increasing instance density.
- This milestone uses project-authored procedural geometry. It does not claim bespoke sculpted or scanned AAA assets.


## 1.11.0 — larger theatre and player legibility

- The playable theatre now spans 552×552 world units, with the ground plane extended to 1400×1400 and camera, minimap, fog and grid navigation using the same bounds.
- Twenty distant forest belts use cullable sector nodes with MultiMesh batches for trunks, layered canopy and understory. Keep objective lanes readable and profile Android memory/frame pacing before adding more density.
- The minimap uses a brighter ground field, shows discovered remote resource caches, and retains unexplored sectors under the same 24×24 fog grid as the battlefield.
- The deployment journey is split into one decision per screen stage; typography and actionable guidance are sized for landscape phones.
- The Frontier Survey opening uses a lean reserve rather than a pre-funded army, and asks the player to explore, establish extraction and power, and then expand storage and Relay income.


## Phase 05 palette and field presentation — 26 December 2026

The command deck uses a warm ivory/paper surface with a visible muted-gold outline. Selection and management panels remain light; action buttons use a saturated petrol/evergreen fill with pale text so controls remain easy to distinguish on a phone. The tactical minimap uses a lifted sage/olive field rather than a near-black well, and unexplored cells are a separate mid-tone overlay.

The default Relay Plateau lighting is a clear, warm daylight setup: pale mineral earth, a soft blue-green sky, restrained depth haze and a warm directional key light. Frostline, Redstone, Greenbelt and Harbor District keep their own distinct biome palettes instead of being forced into one global tint.

The launcher and splash use raster artwork: `frontline_icon.png` for the emblem and `frontline_splash_background.png` as the cinematic image backdrop. SVG files are not used in the active app icon or splash. The local profile/save configuration files are data storage only and are not image or logo sources.


## Raster artwork preference — 26 December 2026

The active game icon and splash must use actual image assets (PNG/JPG), not SVG vectors or configuration files. The icon is a raster 3D illustration of the FRONTLINE command complex; the cinematic splash uses a wide raster illustration behind the title. Keep this rule for future application and menu branding.
