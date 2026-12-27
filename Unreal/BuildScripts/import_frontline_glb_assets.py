#!/usr/bin/env python3
"""
Import the generated FRONTLINE GLB kit into Unreal Engine 5.9 using Interchange.

Run from Unreal Editor's Python environment after downloading/unzipping the
frontline-original-blender-assets artifact:
    unreal python import_frontline_glb_assets.py -- --asset-root <unzipped-folder>

The script is editor-only. It imports one combined Static Mesh per GLB and
places assets under /Game/FRONTLINE/{Buildings,Vehicles}.
"""
import json
import os
import sys
import unreal


def parse_asset_root():
    args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    if "--asset-root" not in args:
        raise RuntimeError("Missing --asset-root <generated Blender artifact folder>.")
    return os.path.abspath(args[args.index("--asset-root") + 1])


def import_one(manager, asset_root, record):
    source_path = os.path.join(asset_root, *record["file"].split("/"))
    if not os.path.isfile(source_path):
        raise FileNotFoundError(source_path)

    category = "Buildings" if record["type"] == "building" else "Vehicles"
    content_path = f"/Game/FRONTLINE/{category}"
    asset_name = f"SM_{record['name']}"

    source_data = unreal.InterchangeManager.create_source_data(source_path)
    if source_data is None:
        raise RuntimeError(f"Interchange could not create source data for {source_path}")

    parameters = unreal.ImportAssetParameters()
    parameters.set_editor_property("is_automated", True)

    # These are available in the UE 5.5+ ImportAssetParameters struct.
    # Check before setting so the script remains resilient to minor API changes.
    parameter_names = {prop.get_name() for prop in parameters.get_class().properties()}
    if "destination_name" in parameter_names:
        parameters.set_editor_property("destination_name", asset_name)
    if "replace_existing" in parameter_names:
        parameters.set_editor_property("replace_existing", True)
    if "follow_redirectors" in parameter_names:
        parameters.set_editor_property("follow_redirectors", True)

    imported = manager.import_asset(content_path, source_data, parameters)
    if not imported:
        raise RuntimeError(
            f"Interchange returned no assets for {record['name']} ({source_path}). "
            "Check that the GLTF Interchange translator is enabled."
        )

    static_meshes = [obj for obj in imported if isinstance(obj, unreal.StaticMesh)]
    if not static_meshes:
        names = [obj.get_path_name() for obj in imported if obj]
        raise RuntimeError(
            f"{record['name']} did not create a Static Mesh. Imported objects: {names}"
        )

    # This starter kit is intentionally one combined mesh for each building/vehicle.
    if len(static_meshes) != 1:
        raise RuntimeError(
            f"{record['name']} should import as one combined Static Mesh, "
            f"but Interchange created {len(static_meshes)}."
        )

    mesh = static_meshes[0]
    saved = unreal.EditorAssetLibrary.save_loaded_asset(mesh, only_if_is_dirty=False)
    if saved is False:
        raise RuntimeError(f"Unreal could not save imported asset {mesh.get_path_name()}")

    unreal.log(f"FRONTLINE_IMPORTED={mesh.get_path_name()}")
    return mesh.get_path_name()


def main():
    asset_root = parse_asset_root()
    manifest_path = os.path.join(asset_root, "asset-manifest.json")
    with open(manifest_path, "r", encoding="utf-8") as handle:
        manifest = json.load(handle)

    records = manifest.get("assets", [])
    if len(records) != 18:
        raise RuntimeError(f"Expected 18 generated assets, found {len(records)}")

    if not hasattr(unreal, "InterchangeManager"):
        raise RuntimeError("Unreal Interchange Python API is unavailable. Enable Interchange plugins.")

    manager = unreal.InterchangeManager.get_interchange_manager_scripted()
    if manager is None:
        raise RuntimeError("Could not obtain the Interchange Manager.")

    for category in ("Buildings", "Vehicles"):
        unreal.EditorAssetLibrary.make_directory(f"/Game/FRONTLINE/{category}")

    imported_paths = []
    for record in records:
        imported_paths.append(import_one(manager, asset_root, record))

    if len(imported_paths) != 17:
        raise RuntimeError(f"Only {len(imported_paths)} of 17 assets were imported.")

    unreal.EditorAssetLibrary.save_directory(
        "/Game/FRONTLINE",
        only_if_is_dirty=False,
        recursive=True
    )

    unreal.log("FRONTLINE_GLTF_IMPORT=PASS")
    unreal.log(f"FRONTLINE_IMPORT_COUNT={len(imported_paths)}")


if __name__ == "__main__":
    main()
