---
name: frontline-world-art
description: "Create and review original stylized-realistic 3D art for FRONTLINE using Godot procedural meshes, materials, shaders and lightweight scene dressing."
---

# FRONTLINE World Art

## Visual identity
- Industrial sci-fi with weathered concrete, graphite metal, restrained amber hazard accents and faction signal colors.
- Strong silhouettes and layered scale: large landmarks, medium structures, small repeatable details.
- Keep the central Relay routes readable; put most non-interactive dressing on map shoulders.
- Give each functional building a clear silhouette and a small set of distinctive details.

## Asset workflow
1. Check the art direction bible and existing material palette.
2. Build one representative prop with correct scale, bevel-like layered forms and readable surface separation.
3. Reuse shared materials and meshes where possible; avoid creating unique resources per repeated detail.
4. Add restrained emissive accents and simple visual wear.
5. Check the prop at the actual RTS camera distance and on a low-resolution display.
6. Reuse the proven module only after verifying its visual fit.

## Engine and performance
- Keep the Compatibility renderer in mind; do not assume Forward+ effects are available.
- Prefer simple mesh/material features supported by the project.
- Keep static decoration separate from gameplay actors and avoid unnecessary physics bodies.
- Watch mesh count, material count, texture memory and overdraw.
- Use LODs or reduced detail for distant and repeated props when a future asset set requires it.

## Evidence
Record the scene/camera used for review. A successful export is not visual validation; a rendered capture and device check are still required.
