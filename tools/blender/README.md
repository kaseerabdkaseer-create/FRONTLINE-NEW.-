# FRONTLINE Blender asset generator

The generator is designed for headless execution on GitHub Actions. No local Blender installation is required.

## Generated package

- 10 original building/facility meshes
- 8 original support/vehicle role meshes
- One GLB runtime exchange file per model
- One editable `.blend` source project per model
- One PNG preview per model
- One asset manifest

## Material and UV pipeline

Each named industrial material receives a packed 128×128 base-colour texture. The pattern is generated deterministically by material family (brushed metal, painted panels, hazard stripes, concrete/sand grain, glass/signal colours). All component meshes are smart-unwrapped before they are joined into the single ground-pivot Static Mesh exported to GLB.

The first-pass maps intentionally stay small for mobile asset budgets. They are base-colour variation maps, not a final multi-channel 4K PBR library. Later art passes can add baked normal/roughness/AO maps, modular LODs, simplified collision hulls, decals and higher-detail hero meshes where the camera needs them.

## Preview pipeline

Each asset preview uses its own bounding-box camera framing, CPU Cycles with denoising, 32 samples and a three-light setup. The preview-only floor and lights are added after GLB export, so they do not enter runtime mesh files.

## Running

```bash
blender --background --factory-startup --python tools/blender/generate_frontline_assets.py -- --output /tmp/frontline-assets
```

The workflow validates every GLB, editable Blender source and preview before uploading the `frontline-original-blender-assets` artifact.
