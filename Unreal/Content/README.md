# FRONTLINE Blender → Unreal content bridge

The cloud Blender workflow creates 20 original, combined GLB Static Meshes with embedded 256×256 Base Color/Roughness/Normal PBR textures, editable per-model `.blend` source projects and PNG previews:

- 10 facilities: CommandHub, Workshop, Generator, Extractor, RelayBeacon, Bastion, ResearchLab, Hangar, Warehouse, TradeExchange.
- 8 vehicles: Surveyor, Engineer, Sentinel, Bulwark, Aegis, Vanguard, Skyguard, Wraith.
- 2 environment assets: AlloyDeposit (finite resource outcrop) and CinderRidge (the PBR basalt ridge used by the Cinder Basin theatre).
- 20 editable Blender source files in `blend-sources/`, one for each generated model.

## Import path

1. Download the GitHub Actions artifact named `frontline-original-blender-assets`.
2. Unzip it to a folder visible to the Unreal Editor runner.
3. Run `Unreal/BuildScripts/import_frontline_glb_assets.py` from the Unreal Editor Python environment, passing `--asset-root <folder>`.
4. The importer uses the UE Interchange manager and GLB translator, then creates assets under:
   - `/Game/FRONTLINE/Buildings`
   - `/Game/FRONTLINE/Vehicles`
   - `/Game/FRONTLINE/Environment` (Alloy resource outcrop)
   - `/Game/FRONTLINE/Previews` (20 Texture2D preview cards)
   Meshes are normalized to `SM_...` names and previews to `T_...` so C++ and the Android UMG cards resolve stable paths.

The importer verifies that each GLB becomes exactly one Static Mesh before saving. It is an import recipe and has not yet been executed because a full Unreal Engine 5.9 Editor runner is not currently provisioned in this repository.

## Why GLB

Unreal Engine 5.9's Interchange Framework supports GLB/glTF imports, and Epic documents its Python Interchange Manager flow. The installed Blender 5.0.1 runner has an FBX exporter error inside the add-on, so the pipeline uses GLB directly rather than depending on that exporter.

Official references:
- [Importing Assets Using Interchange — UE 5.9](https://dev.epicgames.com/documentation/unreal-engine/importing-assets-using-interchange-in-unreal-engine)
- [glTF File Format Support — UE 5.9](https://dev.epicgames.com/documentation/unreal-engine/gltf-file-format-support-in-unreal-engine?application_version=5.9)

## Visual status

The models are original, stylized industrial mid-poly assets with embedded 256×256 Base Color/Roughness/Normal PBR maps and UV unwraps. The current brighter previews use a mid-tone palette, three-point studio lighting and a steel display floor. They are not yet final high-detail production art. Remaining work includes refined surface panels, LODs, collision, animation turntables, environment art and mobile performance budgets. All GLBs must pass import validation and in-engine camera review before they are described as final.
