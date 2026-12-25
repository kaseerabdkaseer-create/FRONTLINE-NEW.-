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
