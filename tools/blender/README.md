# FRONTLINE Blender asset generator

The generator is designed for headless execution on GitHub Actions. No local Blender installation is required.

## Generated package

- 10 original building/facility meshes
- 8 original support/vehicle role meshes
- 2 theatre-specific terrain tiles (300m × 300m PBR meshes)
- 4 environment assets: AlloyDeposit, CinderRidge, FrontierTerrain and CinderTerrain
- One GLB runtime exchange file per model
- One editable `.blend` source project per model
- One PNG preview per model
- One manifest with mesh complexity and surface-map metadata

## Material, geometry and UV pipeline

The current asset pass gives each used industrial material three packed 256×256 maps: base colour, roughness and tangent-space normal. Their deterministic surface patterns distinguish brushed metal, painted panels, hazard stripes, concrete/sand grain, glass and signal materials. The normal map is built from a repeatable height field, and the roughness map varies by material family.

Component meshes are smart-unwrapped before they are joined. Bevel modifiers use three segments and are baked onto each component before joining, so the final combined GLB does not lose edge geometry from non-active Blender objects. The manifest records vertex and triangle counts to help enforce Android mesh budgets.

This is an improved stylized mid-poly pass, not final AAA art. Ambient-occlusion maps, true distance-based LOD chains, collision simplification, decals, animation and high-detail hero assets remain later production gates. The 256px maps are deliberately a mobile-friendly first PBR tier; they are not a 4K texture library.

## Preview pipeline

Each asset preview uses its own bounding-box camera framing, CPU Cycles with denoising, 32 samples and a three-light setup. The preview-only floor and lights are added after GLB export, so they do not enter runtime mesh files.

## Running

```bash
blender --background --factory-startup --python tools/blender/generate_frontline_assets.py -- --output /tmp/frontline-assets
```

The terrain tiles use 33×33 grids with low-relief visual height variation. Unreal uses a separate simple box collision slab so path traces stay stable; the flat engine Plane is the fallback until terrain assets are imported.

The workflow validates every GLB, editable Blender source and preview before uploading the `frontline-original-blender-assets` artifact.
