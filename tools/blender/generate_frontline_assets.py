#!/usr/bin/env python3
"""
FRONTLINE original asset generator.
Run with: blender --background --python generate_frontline_assets.py -- --output /tmp/frontline-assets
Generates original low/mid-poly industrial buildings and fictional ground vehicles
as GLB files with material colours plus orthographic preview PNGs.
"""
import bpy
import sys
import os
import json
import math
import random
from mathutils import Vector

# Blender 4+/5 distributes import/export add-ons separately on some builds.
for addon_name in ("io_scene_gltf2", "io_scene_fbx"):
    try:
        bpy.ops.preferences.addon_enable(module=addon_name)
    except Exception:
        pass

def cli_output():
    args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    output = "/tmp/frontline-assets"
    if "--output" in args:
        output = args[args.index("--output") + 1]
    return os.path.abspath(output)

OUT = cli_output()
BUILDINGS = os.path.join(OUT, "buildings")
VEHICLES = os.path.join(OUT, "vehicles")
ENVIRONMENT = os.path.join(OUT, "environment")
PREVIEWS = os.path.join(OUT, "previews")
BLEND_SOURCES = os.path.join(OUT, "blend-sources")
for folder in (BUILDINGS, VEHICLES, ENVIRONMENT, PREVIEWS, BLEND_SOURCES):
    os.makedirs(folder, exist_ok=True)

PALETTE = {
    # Mid-tone industrial palette: readable on mobile screens without losing
    # dark trims, glass contrast or the cyan FRONTLINE identity.
    "concrete": (0.36, 0.40, 0.41, 1),
    "dark": (0.105, 0.135, 0.16, 1),
    "steel": (0.31, 0.40, 0.47, 1),
    "alloy": (0.57, 0.66, 0.69, 1),
    "ore": (0.34, 0.88, 0.98, 1),
    "basalt": (0.48, 0.53, 0.56, 1),
    "ember": (1.0, 0.48, 0.18, 1),
    "sand": (0.66, 0.58, 0.42, 1),
    "olive": (0.31, 0.42, 0.31, 1),
    "hazard": (0.96, 0.64, 0.19, 1),
    "cyan": (0.13, 0.79, 0.86, 1),
    "blue": (0.13, 0.42, 0.64, 1),
    "glass": (0.17, 0.45, 0.52, 1),
    "warm": (0.86, 0.47, 0.23, 1),
    "white": (0.84, 0.88, 0.86, 1),
    "rubber": (0.045, 0.055, 0.065, 1),
    "light": (0.98, 0.91, 0.68, 1),
}

def mat(name, color, metallic=0.15, roughness=0.62, emission=0.0):
    m = bpy.data.materials.get("FL_" + name)
    if m is None:
        m = bpy.data.materials.new("FL_" + name)
    m.diffuse_color = color
    m.use_nodes = True
    p = m.node_tree.nodes.get("Principled BSDF")
    if p:
        p.inputs["Base Color"].default_value = color
        p.inputs["Metallic"].default_value = metallic
        p.inputs["Roughness"].default_value = roughness
        if emission > 0:
            p.inputs["Emission Color"].default_value = color
            p.inputs["Emission Strength"].default_value = emission
    return m

MATS = {k: mat(
    k,
    v,
    0.55 if k in ("steel", "alloy", "cyan") else 0.12,
    0.34 if k in ("glass", "cyan", "light") else 0.76 if k in ("basalt", "concrete", "sand") else 0.68,
    2.4 if k == "ore" else 1.25 if k == "ember" else 1.6 if k in ("cyan", "light") else 0.0,
) for k, v in PALETTE.items()}

def _packed_image(name, size, pixels, non_color=False):
    image = bpy.data.images.new(name, width=size, height=size, alpha=False)
    image.pixels = pixels
    if non_color:
        image.colorspace_settings.name = "Non-Color"
    image.pack()
    return image


def create_surface_texture(name, color, size=256):
    """Create packed base-colour, roughness and tangent-normal maps for GLB/PBR."""
    seed = sum((index + 1) * ord(char) for index, char in enumerate(name))
    rng = random.Random(seed)
    base_pixels = []
    roughness_pixels = []
    height_values = []
    is_hazard = name == "hazard"
    is_brushed = name in ("steel", "alloy", "dark")
    is_painted = name in ("olive", "blue", "warm")
    shader = MATS[name].node_tree.nodes.get("Principled BSDF")
    base_roughness = float(shader.inputs["Roughness"].default_value) if shader else 0.68

    for y in range(size):
        row_heights = []
        for x in range(size):
            noise = rng.uniform(-1.0, 1.0)
            if is_hazard:
                stripe = ((x + y) // 18) % 2 == 0
                factor = (1.0 if stripe else 0.18) + noise * 0.035
                height = 0.5 + (0.055 if stripe else -0.035) + noise * 0.018
            elif is_brushed:
                grain = math.sin((x * 0.20) + math.sin(y * 0.035) * 0.7) * 0.035
                factor = 1.0 + grain + noise * 0.045
                height = 0.5 + math.sin(x * 0.20) * 0.045 + noise * 0.025
            elif is_painted:
                chipped = rng.random() < 0.014
                factor = (0.50 if chipped else 1.0) + noise * 0.055
                height = 0.5 + (0.12 if chipped else 0.0) + noise * 0.025
            else:
                factor = 1.0 + noise * 0.065
                height = 0.5 + noise * (0.045 if name in ("concrete", "sand") else 0.025)

            base_pixels.extend((
                max(0.0, min(1.0, color[0] * factor)),
                max(0.0, min(1.0, color[1] * factor)),
                max(0.0, min(1.0, color[2] * factor)),
                1.0,
            ))
            roughness = max(0.08, min(1.0, base_roughness + noise * 0.085))
            if is_painted and factor < 0.62:
                roughness = min(1.0, roughness + 0.16)
            roughness_pixels.extend((roughness, roughness, roughness, 1.0))
            row_heights.append(height)
        height_values.append(row_heights)

    # Convert the deterministic height field into a tangent-space normal map.
    normal_pixels = []
    normal_strength = 9.0
    for y in range(size):
        for x in range(size):
            left = height_values[y][(x - 1) % size]
            right = height_values[y][(x + 1) % size]
            up = height_values[(y - 1) % size][x]
            down = height_values[(y + 1) % size][x]
            nx = -(right - left) * normal_strength
            ny = -(down - up) * normal_strength
            nz = 1.0
            inverse_length = 1.0 / math.sqrt(nx * nx + ny * ny + nz * nz)
            normal_pixels.extend((
                0.5 + 0.5 * nx * inverse_length,
                0.5 + 0.5 * ny * inverse_length,
                0.5 + 0.5 * nz * inverse_length,
                1.0,
            ))

    base_image = _packed_image("FL_BaseColor_" + name, size, base_pixels)
    roughness_image = _packed_image("FL_Roughness_" + name, size, roughness_pixels, True)
    normal_image = _packed_image("FL_Normal_" + name, size, normal_pixels, True)

    material = MATS[name]
    nodes = material.node_tree.nodes
    links = material.node_tree.links
    shader = nodes.get("Principled BSDF")
    if shader is None:
        raise RuntimeError("Principled BSDF node missing from material: " + name)

    base_node = nodes.new("ShaderNodeTexImage")
    base_node.name = "FRONTLINE Base Color " + name
    base_node.label = "256px packed industrial base colour"
    base_node.image = base_image
    base_node.interpolation = "Linear"
    base_node.extension = "REPEAT"
    links.new(base_node.outputs["Color"], shader.inputs["Base Color"])
    base_node.location = (-640, 260)

    roughness_node = nodes.new("ShaderNodeTexImage")
    roughness_node.name = "FRONTLINE Roughness " + name
    roughness_node.label = "PBR surface roughness"
    roughness_node.image = roughness_image
    roughness_node.interpolation = "Linear"
    roughness_node.extension = "REPEAT"
    links.new(roughness_node.outputs["Color"], shader.inputs["Roughness"])
    roughness_node.location = (-640, 40)

    normal_node = nodes.new("ShaderNodeTexImage")
    normal_node.name = "FRONTLINE Normal " + name
    normal_node.label = "Tangent-space micro surface detail"
    normal_node.image = normal_image
    normal_node.interpolation = "Linear"
    normal_node.extension = "REPEAT"
    normal_node.location = (-640, -190)

    normal_map = nodes.new("ShaderNodeNormalMap")
    normal_map.name = "FRONTLINE Normal Map " + name
    normal_map.inputs["Strength"].default_value = 0.85
    normal_map.location = (-330, -190)
    links.new(normal_node.outputs["Color"], normal_map.inputs["Color"])
    links.new(normal_map.outputs["Normal"], shader.inputs["Normal"])
    shader.location = (0, 150)


# The runtime GLB receives actual PBR texture inputs rather than flat colour
# alone. The 256px maps keep the first mobile-oriented asset tier lightweight.
for _material_name, _material_color in PALETTE.items():
    create_surface_texture(_material_name, _material_color, 256)


def unwrap_mesh_objects(mesh_objects):
    """Create UV maps for each component before they are joined into one mesh."""
    for mesh_obj in mesh_objects:
        # The terrain grid already carries continuous world-aligned UVs. Keep
        # them intact instead of smart-projecting every quad into separate islands.
        if mesh_obj.name.endswith("_Terrain") and mesh_obj.data.uv_layers:
            continue

        bpy.ops.object.select_all(action="DESELECT")
        mesh_obj.select_set(True)
        bpy.context.view_layer.objects.active = mesh_obj
        if not mesh_obj.data.uv_layers:
            mesh_obj.data.uv_layers.new(name="UVMap")
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.mesh.select_all(action="SELECT")
        bpy.ops.uv.smart_project(
            angle_limit=math.radians(66.0),
            island_margin=0.018,
            area_weight=0.0,
            correct_aspect=True,
            scale_to_bounds=True,
        )
        bpy.ops.object.mode_set(mode="OBJECT")


def clear_scene():
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete(use_global=False)
    for datablocks in (bpy.data.curves, bpy.data.meshes, bpy.data.cameras, bpy.data.lights):
        # Keep datablocks linked to materials; unused datablocks are purged at file end.
        pass

def apply_runtime_bevels(mesh_objects):
    """Bake the non-destructive bevels so every joined component keeps its edge treatment."""
    for mesh_obj in mesh_objects:
        bpy.ops.object.select_all(action="DESELECT")
        mesh_obj.select_set(True)
        bpy.context.view_layer.objects.active = mesh_obj
        for modifier in list(mesh_obj.modifiers):
            if modifier.type == "BEVEL":
                bpy.ops.object.modifier_apply(modifier=modifier.name)


def finish_obj(obj, material, bevel=0.0, smooth=False):
    if material:
        obj.data.materials.append(MATS[material] if isinstance(material, str) else material)
    if bevel > 0 and obj.type == "MESH":
        mod = obj.modifiers.new("Soft industrial edges", "BEVEL")
        mod.width = bevel
        mod.segments = 3
        mod.limit_method = "ANGLE"
        mod.harden_normals = True
    if smooth and obj.type == "MESH":
        for p in obj.data.polygons:
            p.use_smooth = True
    return obj

def box(name, loc, size, material="steel", bevel=0.08, rotation=0.0):
    bpy.ops.mesh.primitive_cube_add(size=1, location=loc)
    o = bpy.context.object
    o.name = name
    o.dimensions = size
    o.rotation_euler[2] = math.radians(rotation)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return finish_obj(o, material, min(bevel, min(size) * 0.18))

def cyl(name, loc, radius, depth, material="steel", vertices=16, rotation=None, bevel=0.04):
    bpy.ops.mesh.primitive_cylinder_add(vertices=vertices, radius=radius, depth=depth, location=loc)
    o = bpy.context.object
    o.name = name
    if rotation:
        o.rotation_euler = rotation
    return finish_obj(o, material, bevel, True)

def cone(name, loc, radius1, radius2, depth, material="steel", vertices=16, rotation=None):
    bpy.ops.mesh.primitive_cone_add(vertices=vertices, radius1=radius1, radius2=radius2, depth=depth, location=loc)
    o = bpy.context.object
    o.name = name
    if rotation:
        o.rotation_euler = rotation
    return finish_obj(o, material, 0.025, True)

def torus(name, loc, major, minor, material="alloy", rotation=None):
    bpy.ops.mesh.primitive_torus_add(major_radius=major, minor_radius=minor, major_segments=24, minor_segments=8, location=loc)
    o = bpy.context.object
    o.name = name
    if rotation:
        o.rotation_euler = rotation
    return finish_obj(o, material, 0.0, True)

def beam(name, a, b, radius, material="alloy", vertices=10):
    av, bv = Vector(a), Vector(b)
    direction = bv - av
    o = cyl(name, (av + bv) * 0.5, radius, direction.length, material, vertices, bevel=0.01)
    o.rotation_mode = "QUATERNION"
    o.rotation_quaternion = direction.to_track_quat("Z", "Y")
    return o

def sign_panel(name, loc, width, height, material="hazard"):
    box(name, loc, (width, 0.12, height), material, bevel=0.02)

def decorate_base(name, x=16, y=12):
    box(name + "_foundation", (0, 0, 0.35), (x, y, 0.7), "concrete", 0.12)
    box(name + "_perimeter_trim", (0, 0, 0.76), (x + 0.18, y + 0.18, 0.12), "alloy", 0.02)

def make_command_hub():
    decorate_base("CommandHub", 18, 14)
    box("CommandHub_core", (0, 0, 3.9), (11, 8, 6.2), "steel", 0.22)
    box("CommandHub_roof", (0, 0, 7.15), (11.8, 8.8, 0.35), "dark", 0.08)
    box("CommandHub_front_glass", (0, -4.08, 4.8), (5.8, 0.12, 2.4), "glass", 0.015)
    for x in (-4.2, 4.2):
        box("CommandHub_side_buttress", (x, 0.1, 2.7), (1.0, 7.3, 4.0), "concrete", 0.08)
        box("CommandHub_signal_strip", (x, -3.72, 4.1), (0.16, 0.08, 1.6), "cyan", 0.01)
    box("CommandHub_tower", (0, 1.4, 9.2), (3.4, 3.2, 4.2), "olive", 0.12)
    box("CommandHub_tower_roof", (0, 1.4, 11.35), (4.0, 3.8, 0.25), "hazard", 0.03)
    for x in (-1.0, 1.0):
        beam("CommandHub_antenna", (x, 1.4, 11.4), (x, 1.4, 14.8), 0.055, "alloy")
        torus("CommandHub_antenna_ring", (x, 1.4, 13.8), 0.22, 0.035, "cyan")
    cyl("CommandHub_rotary_sensor", (0, 1.4, 12.0), 0.6, 0.4, "cyan", 20)
    box("CommandHub_access_ramp", (0, -6.2, 0.55), (5.0, 2.0, 0.25), "alloy", 0.04)
    for x in (-6.2, 6.2):
        box("CommandHub_light_pylon", (x, 4.6, 1.7), (0.35, 0.35, 2.5), "dark", 0.04)
        cyl("CommandHub_beacon", (x, 4.6, 3.0), 0.16, 0.35, "light", 12)

def make_workshop():
    decorate_base("Workshop", 22, 16)
    box("Workshop_hall", (0, 0.3, 4.0), (17, 11, 6.5), "olive", 0.16)
    box("Workshop_roof", (0, 0.3, 7.4), (18.2, 12.2, 0.45), "dark", 0.07)
    for x in (-7.2, -3.6, 0, 3.6, 7.2):
        box("Workshop_roof_rib", (x, 0.3, 7.68), (0.22, 12.1, 0.18), "alloy", 0.025)
    box("Workshop_service_door", (0, -5.3, 3.1), (7.5, 0.22, 5.2), "dark", 0.04)
    for x in (-2.8, -1.4, 0, 1.4, 2.8):
        box("Workshop_door_panel", (x, -5.44, 3.1), (0.08, 0.08, 4.8), "alloy", 0.01)
    for x in (-6.2, 6.2):
        box("Workshop_side_window", (x, -5.36, 5.9), (2.1, 0.08, 0.65), "cyan", 0.02)
    for x in (-7.2, 7.2):
        box("Workshop_chimney", (x, 3.6, 9.1), (1.1, 1.1, 3.2), "steel", 0.08)
        cone("Workshop_chimney_cap", (x, 3.6, 10.85), 0.8, 0.4, 0.35, "hazard")
    for x in (-9.0, 9.0):
        sign_panel("Workshop_hazard_panel", (x, -7.0, 1.1), 0.6, 1.3, "hazard")

def make_generator():
    decorate_base("Generator", 18, 14)
    box("Generator_control_block", (0, 0, 2.0), (7, 6, 3.0), "steel", 0.12)
    box("Generator_control_roof", (0, 0, 3.65), (7.6, 6.6, 0.3), "dark", 0.04)
    for x in (-4.7, 4.7):
        cyl("Generator_turbine_body", (x, 0.7, 3.3), 2.1, 5.0, "alloy", 24, rotation=(math.pi/2, 0, 0))
        for z in (2.0, 3.0, 4.0):
            torus("Generator_turbine_rim", (x, -1.85, z), 1.62, 0.09, "cyan", rotation=(math.pi/2, 0, 0))
        cyl("Generator_turbine_hub", (x, -2.0, 3.0), 0.46, 0.7, "dark", 16, rotation=(math.pi/2, 0, 0))
        box("Generator_mount", (x, 0.7, 0.85), (3.0, 4.2, 0.5), "dark", 0.05)
    for x in (-2.0, 2.0):
        beam("Generator_power_pipe", (x, 3.0, 2.8), (x, 5.8, 5.2), 0.18, "hazard")
    for x in (-7.0, 7.0):
        cyl("Generator_insulator", (x, 4.8, 2.0), 0.38, 2.8, "white", 12)
        beam("Generator_pylon", (x, 4.8, 3.2), (x, 4.8, 6.8), 0.08, "alloy")

def make_extractor():
    decorate_base("Extractor", 18, 15)
    box("Extractor_refinery", (0, 2.5, 3.0), (8, 6.5, 4.8), "sand", 0.15)
    box("Extractor_roof", (0, 2.5, 5.55), (8.5, 7.0, 0.35), "dark", 0.04)
    for x in (-5.8, 5.8):
        cyl("Extractor_storage_tank", (x, 1.5, 3.0), 2.0, 5.2, "steel", 24, bevel=0.05)
        cone("Extractor_tank_top", (x, 1.5, 5.75), 2.0, 0.25, 1.0, "alloy")
        torus("Extractor_tank_band", (x, 1.5, 3.3), 2.02, 0.08, "hazard")
    for z in (1.4, 2.2, 3.0):
        beam("Extractor_front_pipe", (-2.4, -1.1, z), (2.4, -1.1, z), 0.14, "cyan")
    for x in (-2.3, 2.3):
        beam("Extractor_vertical_pipe", (x, -1.1, 1.0), (x, -1.1, 5.5), 0.12, "alloy")
    for x in (-1.1, 1.1):
        box("Extractor_window", (x, -0.83, 4.3), (0.8, 0.08, 0.6), "glass", 0.01)
    box("Extractor_conveyor", (0, -5.2, 1.7), (3.2, 5.5, 0.4), "dark", 0.05, rotation=0)
    for x in (-1.2, 1.2):
        for y in (-6.8, -5.0, -3.2):
            cyl("Extractor_conveyor_roller", (x, y, 1.45), 0.23, 0.18, "alloy", 12, rotation=(0, math.pi/2, 0))

def make_relay():
    decorate_base("Relay", 9, 9)
    cyl("Relay_lower_column", (0, 0, 3.4), 1.15, 5.8, "steel", 20)
    for z, r in ((1.2, 1.7), (3.0, 1.4), (5.0, 1.3), (6.2, 1.9)):
        torus("Relay_signal_ring", (0, 0, z), r, 0.14, "cyan")
    cyl("Relay_core", (0, 0, 7.4), 1.1, 2.2, "dark", 20)
    cone("Relay_cap", (0, 0, 8.8), 1.0, 0.2, 1.2, "hazard")
    for a in range(0, 360, 60):
        rad = math.radians(a)
        x, y = math.cos(rad), math.sin(rad)
        beam("Relay_radial_arm", (x*1.2, y*1.2, 5.5), (x*3.1, y*3.1, 5.5), 0.11, "alloy")
        cyl("Relay_radial_sensor", (x*3.1, y*3.1, 5.5), 0.28, 0.45, "light", 12)

def make_bastion():
    decorate_base("Bastion", 15, 15)
    for a in range(0, 360, 60):
        rad = math.radians(a)
        x, y = math.cos(rad)*4.8, math.sin(rad)*4.8
        box("Bastion_perimeter_wall", (x, y, 1.5), (2.0, 2.0, 2.3), "concrete", 0.08, rotation=a)
        box("Bastion_wall_light", (x, y, 2.7), (0.45, 0.45, 0.14), "hazard", 0.02)
    box("Bastion_core", (0, 0, 2.2), (6.5, 6.5, 3.0), "olive", 0.14)
    box("Bastion_sensor_tower", (0, 0, 5.2), (2.5, 2.5, 3.3), "steel", 0.12)
    cyl("Bastion_sensor_disc", (0, 0, 7.1), 1.7, 0.35, "cyan", 24)
    beam("Bastion_sensor_mast", (0, 0, 7.2), (0, 0, 9.2), 0.07, "alloy")
    for x in (-2.3, 2.3):
        box("Bastion_service_bay", (x, -3.3, 1.7), (1.6, 0.25, 1.7), "dark", 0.03)

def make_research():
    decorate_base("ResearchLab", 20, 15)
    box("ResearchLab_wing_left", (-5.0, 0, 2.5), (6.2, 9.0, 4.3), "steel", 0.12)
    box("ResearchLab_wing_right", (5.0, 0, 2.5), (6.2, 9.0, 4.3), "olive", 0.12)
    box("ResearchLab_bridge", (0, 0, 3.9), (5.0, 5.0, 7.0), "glass", 0.12)
    box("ResearchLab_roof", (0, 0, 7.5), (5.6, 5.6, 0.35), "alloy", 0.05)
    for x in (-5.0, 5.0):
        for y in (-4.65, 0.0, 4.65):
            box("ResearchLab_window", (x, y, 3.2), (4.0, 0.08, 1.2), "cyan", 0.025)
    cyl("ResearchLab_dome_base", (0, 0, 8.3), 2.0, 0.45, "dark", 24)
    bpy.ops.mesh.primitive_uv_sphere_add(segments=24, ring_count=12, radius=1.65, location=(0, 0, 9.0))
    finish_obj(bpy.context.object, "cyan", 0.0, True).name = "ResearchLab_dome"
    beam("ResearchLab_antenna", (0, 0, 9.0), (0, 0, 13.2), 0.055, "alloy")
    for z in (10.4, 11.6, 12.6):
        torus("ResearchLab_signal_ring", (0, 0, z), 0.45, 0.045, "light")
    box("ResearchLab_entry", (0, -4.62, 1.5), (2.5, 0.15, 2.7), "dark", 0.04)

def make_hangar():
    decorate_base("Hangar", 25, 19)
    box("Hangar_main_shell", (0, 0.3, 4.3), (20, 14, 7.2), "olive", 0.16)
    box("Hangar_roof", (0, 0.3, 8.0), (21.5, 15.2, 0.5), "dark", 0.09)
    box("Hangar_front_bay", (0, -6.85, 3.5), (12.0, 0.2, 6.0), "steel", 0.03)
    for x in (-5.5, -4.0, -2.5, -1.0, 0.5, 2.0, 3.5, 5.0):
        box("Hangar_door_rib", (x, -7.0, 3.5), (0.12, 0.1, 5.8), "alloy", 0.01)
    for x in (-8.7, 8.7):
        for y in (-5.8, -2.0, 2.0, 5.8):
            box("Hangar_roof_support", (x, y, 7.3), (0.25, 0.25, 1.3), "alloy", 0.02)
    for x in (-6.0, 6.0):
        box("Hangar_apron_light", (x, -9.0, 1.7), (0.3, 0.3, 2.3), "dark", 0.02)
        cyl("Hangar_lamp", (x, -9.0, 2.9), 0.22, 0.3, "light", 12)

def make_warehouse():
    decorate_base("Warehouse", 20, 16)
    box("Warehouse_body", (0, 0, 3.2), (17, 11, 5.5), "sand", 0.15)
    box("Warehouse_roof", (0, 0, 6.05), (18, 12, 0.35), "dark", 0.05)
    for x in (-6.3, -2.1, 2.1, 6.3):
        box("Warehouse_loading_door", (x, -5.6, 2.6), (2.5, 0.15, 3.8), "dark", 0.03)
        box("Warehouse_door_highlight", (x, -5.72, 4.5), (2.1, 0.06, 0.18), "hazard", 0.01)
    for x in (-5.0, 0.0, 5.0):
        for y in (3.5, 5.1):
            box("Warehouse_crate", (x, y, 1.2), (2.1, 1.5, 1.6), "olive", 0.06)
            box("Warehouse_crate_band", (x, y-0.77, 1.2), (1.9, 0.06, 1.3), "alloy", 0.01)

def make_alloy_deposit():
    # A readable surface resource landmark: layered stone, exposed alloy seams,
    # crystal shards and small logistics markers; no gameplay collision geometry.
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2, radius=1.0, location=(0.0, 0.0, 0.9))
    core = bpy.context.object
    core.name = "AlloyDeposit_StoneCore"
    core.dimensions = (9.0, 7.2, 2.4)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    finish_obj(core, "concrete", 0.12, True)

    for index, (x, y, sx, sy, sz) in enumerate((
        (-2.8, -1.4, 2.4, 1.8, 1.1),
        (2.6, -0.8, 2.1, 1.7, 1.0),
        (-1.6, 2.0, 2.6, 1.8, 1.2),
        (2.4, 2.0, 1.9, 1.5, 0.9),
    )):
        bpy.ops.mesh.primitive_ico_sphere_add(
            subdivisions=1,
            radius=1.0,
            location=(x, y, 0.75 + sz * 0.34))
        rock = bpy.context.object
        rock.name = "AlloyDeposit_Rock_%02d" % index
        rock.dimensions = (sx, sy, sz)
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
        finish_obj(rock, "sand" if index % 2 == 0 else "concrete", 0.0, True)

    for index, (x, y, height, radius) in enumerate((
        (-2.7, -0.8, 3.1, 1.05),
        (0.0, -1.55, 3.8, 1.15),
        (2.7, 0.5, 2.9, 0.98),
        (-0.4, 2.1, 3.2, 1.0),
    )):
        crystal = cone(
            "AlloyDeposit_Crystal_%02d" % index,
            (x, y, 0.85 + height * 0.5),
            radius,
            0.10,
            height,
            "ore",
            vertices=7)
        crystal.rotation_euler[0] = math.radians((index - 1.5) * 8.0)
        crystal.rotation_euler[1] = math.radians((index % 2) * 10.0)

    # Broad exposed alloy veins make the finite deposit readable at RTS camera height.
    for index, (x, z, width) in enumerate((
        (-2.3, 1.65, 2.4),
        (0.0, 2.1, 2.8),
        (2.3, 1.55, 2.1),
    )):
        box(
            "AlloyDeposit_ExposedVein_%02d" % index,
            (x, -3.58, z),
            (width, 0.12, 0.34),
            "ore",
            0.035,
            rotation=(0.0),
        )

    for x in (-5.2, 5.2):
        box("AlloyDeposit_Stakes", (x, 0.0, 0.85), (0.24, 0.24, 1.7), "dark", 0.025)
        box("AlloyDeposit_HazardBand", (x, -0.03, 1.5), (0.28, 0.28, 0.16), "hazard", 0.01)

    for y in (-3.7, 3.7):
        box("AlloyDeposit_PerimeterMarker", (0.0, y, 0.3), (2.8, 0.18, 0.45), "steel", 0.025)


def make_cinder_ridge():
    # Original volcanic basalt ridge with layered shoulders and warm mineral
    # seams. Its long low silhouette is designed to shape the Cinder Basin pass.
    box("CinderRidge_Foundation", (0.0, 0.0, 0.48), (18.0, 5.2, 0.95), "dark", 0.10)

    for index, (x, y, sx, sy, sz, angle) in enumerate((
        (-6.2, 0.2, 5.4, 5.0, 4.2, -8.0),
        (-2.0, 0.0, 5.6, 4.6, 5.8, 5.0),
        (2.5, 0.25, 6.2, 5.2, 4.8, -4.0),
        (6.6, 0.0, 5.0, 4.7, 3.9, 9.0),
    )):
        bpy.ops.mesh.primitive_ico_sphere_add(
            subdivisions=2,
            radius=1.0,
            location=(x, y, 0.95 + sz * 0.30))
        rock = bpy.context.object
        rock.name = "CinderRidge_Basalt_%02d" % index
        rock.dimensions = (sx, sy, sz)
        rock.rotation_euler[1] = math.radians(angle)
        rock.rotation_euler[0] = math.radians((index - 1.5) * 2.0)
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
        finish_obj(rock, "basalt", 0.0, True)

    for index, (x, y, height, radius) in enumerate((
        (-5.6, -0.3, 5.2, 2.0),
        (-1.6, 0.1, 6.6, 2.2),
        (2.8, -0.2, 5.8, 2.1),
        (6.3, 0.2, 4.7, 1.8),
    )):
        peak = cone(
            "CinderRidge_Peak_%02d" % index,
            (x, y, 1.0 + height * 0.47),
            radius,
            0.14,
            height,
            "basalt",
            vertices=7)
        peak.rotation_euler[1] = math.radians((index - 1.5) * 5.0)
        peak.rotation_euler[0] = math.radians((index % 2 - 0.5) * 6.0)

    # Narrow exposed warm mineral seams provide a visible Cinder Basin identity.
    for index, x in enumerate((-5.8, -2.3, 1.4, 5.2)):
        beam(
            "CinderRidge_EmberSeam_%02d" % index,
            (x, -2.42, 1.35),
            (x + 0.9, -2.05, 2.8 + (index % 2) * 0.45),
            0.22,
            "ember",
            vertices=7)
        beam(
            "CinderRidge_UpperMineralVein_%02d" % index,
            (x + 0.25, -2.0, 2.9),
            (x + 0.8, -1.6, 3.35),
            0.11,
            "ore",
            vertices=7)

    for x in (-8.4, 8.4):
        box("CinderRidge_SignalPost", (x, 0.0, 1.15), (0.24, 0.24, 2.3), "steel", 0.025)
        box("CinderRidge_HazardMarker", (x, -0.05, 2.0), (0.28, 0.28, 0.17), "hazard", 0.01)


def make_trade():
    decorate_base("TradeExchange", 18, 14)
    box("TradeExchange_market_hall", (0, 0, 3.0), (12.5, 8.5, 4.8), "steel", 0.12)
    box("TradeExchange_roof", (0, 0, 5.5), (13.0, 9.0, 0.4), "dark", 0.05)
    box("TradeExchange_display", (0, -4.35, 4.4), (7.0, 0.15, 1.45), "cyan", 0.025)
    for x in (-5.4, 5.4):
        box("TradeExchange_tower", (x, 2.5, 5.7), (1.2, 1.2, 6.0), "olive", 0.08)
        cyl("TradeExchange_signal", (x, 2.5, 8.8), 0.48, 0.5, "light", 16)
    box("TradeExchange_conveyor", (0, -7.0, 1.5), (8.5, 3.0, 0.45), "dark", 0.05)
    for x in (-2.8, 0, 2.8):
        box("TradeExchange_cargo", (x, -7.0, 2.2), (1.5, 1.3, 1.0), "hazard", 0.04)

BUILDING_GENERATORS = [
    ("CommandHub", make_command_hub, "Large central HQ with cyan signal rings and twin antennas."),
    ("Workshop", make_workshop, "Industrial manufacturing hall with reinforced roll-up bay."),
    ("Generator", make_generator, "Twin turbine power station with insulated pipes."),
    ("Extractor", make_extractor, "Refinery and finite-deposit processing structure."),
    ("RelayBeacon", make_relay, "Tall communications landmark with radial signal sensors."),
    ("Bastion", make_bastion, "Perimeter defensive strongpoint with sensor mast."),
    ("ResearchLab", make_research, "Split-wing research facility with glass signal dome."),
    ("Hangar", make_hangar, "Large aircraft/service hangar with open bay doors."),
    ("Warehouse", make_warehouse, "Logistics depot with multiple loading bays and cargo stacks."),
    ("TradeExchange", make_trade, "Market exchange with illuminated pricing display and cargo conveyor."),
]

def make_tracks(name, x):
    for y in (-2.25, -1.75, -1.25, -0.75, -0.25, 0.25, 0.75, 1.25, 1.75, 2.25):
        box(name + "_track_link", (x, y, 0.65), (0.32, 0.38, 0.72), "rubber", 0.06)
    for y in (-1.85, -0.9, 0.0, 0.9, 1.85):
        cyl(name + "_roadwheel", (x, y, 0.65), 0.28, 0.16, "alloy", 12, rotation=(0, math.pi/2, 0))

def make_vehicle(name, body_mat="olive", width=3.0, length=5.8, height=1.5, sensor="cyan", turret=True):
    box(name + "_lower_hull", (0, 0, 1.15), (width, length, 1.15), "dark", 0.18)
    box(name + "_armour_hull", (0, 0.1, 1.85), (width*0.88, length*0.82, height), body_mat, 0.22)
    box(name + "_upper_deck", (0, 0.2, 2.55), (width*0.72, length*0.52, 0.25), "alloy", 0.06)
    make_tracks(name, -width*0.57)
    make_tracks(name, width*0.57)
    for x in (-width*0.39, width*0.39):
        box(name + "_side_armor", (x, 0, 1.55), (0.25, length*0.68, 0.72), body_mat, 0.08)
    if turret:
        cyl(name + "_turret_ring", (0, -0.25, 2.75), 0.95, 0.26, "dark", 20)
        box(name + "_sensor_turret", (0, -0.25, 3.15), (1.7, 2.0, 0.75), body_mat, 0.16)
        cyl(name + "_sensor_head", (0, -0.25, 3.65), 0.34, 0.5, sensor, 16)
    else:
        box(name + "_mission_module", (0, 0.35, 3.0), (1.7, 2.5, 0.9), "alloy", 0.12)
        for x in (-0.5, 0.5):
            beam(name + "_sensor", (x, 0.35, 3.35), (x, 0.35, 4.1), 0.05, sensor)
    for x in (-width*0.3, width*0.3):
        box(name + "_front_light", (x, -length*0.46, 1.8), (0.35, 0.12, 0.18), sensor, 0.02)
    box(name + "_rear_panel", (0, length*0.45, 1.75), (1.1, 0.12, 0.45), "hazard", 0.03)

def make_surveyor():
    # Logistics hauler: cargo bed, visible load racks and utility cab.
    box("Surveyor_chassis", (0, 0, 1.0), (2.8, 6.5, 0.65), "dark", 0.12)
    box("Surveyor_cargo_bed", (0, 0.95, 1.75), (2.75, 3.7, 1.05), "olive", 0.12)
    box("Surveyor_cargo_load", (0, 1.0, 2.45), (2.25, 2.6, 0.55), "sand", 0.08)
    box("Surveyor_front_cab", (0, -2.35, 2.0), (2.55, 1.75, 1.9), "steel", 0.16)
    box("Surveyor_windscreen", (0, -3.25, 2.35), (1.7, 0.08, 0.8), "cyan", 0.025)
    box("Surveyor_roof", (0, -2.35, 3.0), (2.7, 1.8, 0.18), "alloy", 0.04)
    for x in (-1.35, 1.35):
        for y in (-2.15, -0.75, 1.25, 2.25):
            cyl("Surveyor_roadwheel", (x, y, 0.85), 0.55, 0.25, "rubber", 16, rotation=(0, math.pi/2, 0))
            cyl("Surveyor_hub", (x*1.02, y, 0.85), 0.22, 0.28, "alloy", 12, rotation=(0, math.pi/2, 0))
    beam("Surveyor_crane_post", (1.0, 1.85, 2.7), (1.0, 1.85, 4.1), 0.12, "hazard")
    beam("Surveyor_crane_arm", (1.0, 1.85, 4.1), (1.0, 0.2, 4.1), 0.10, "alloy")
    beam("Surveyor_crane_hook", (1.0, 0.2, 4.1), (1.0, 0.2, 3.5), 0.055, "hazard")
    for x in (-0.8, 0.8):
        box("Surveyor_cargo_marker", (x, 2.8, 2.0), (0.18, 0.18, 0.8), "hazard", 0.025)

def make_engineer():
    # Service carrier: maintenance cabin, tool racks and compact lifting boom.
    box("Engineer_chassis", (0, 0, 0.95), (3.0, 6.3, 0.65), "dark", 0.12)
    box("Engineer_service_body", (0, 0.65, 1.9), (2.9, 3.0, 1.8), "olive", 0.14)
    box("Engineer_cab", (0, -2.0, 2.0), (2.7, 1.8, 1.9), "steel", 0.16)
    box("Engineer_windscreen", (0, -2.95, 2.35), (1.8, 0.08, 0.72), "cyan", 0.02)
    box("Engineer_roof", (0, -2.0, 3.0), (2.8, 1.9, 0.2), "alloy", 0.04)
    for x in (-1.5, 1.5):
        for y in (-2.0, -0.4, 1.4, 2.25):
            cyl("Engineer_roadwheel", (x, y, 0.85), 0.52, 0.24, "rubber", 16, rotation=(0, math.pi/2, 0))
            cyl("Engineer_hub", (x*1.02, y, 0.85), 0.2, 0.27, "alloy", 12, rotation=(0, math.pi/2, 0))
    for x in (-0.95, 0.95):
        box("Engineer_tool_rack", (x, 0.6, 3.0), (0.28, 1.9, 0.45), "hazard", 0.035)
    beam("Engineer_lift_base", (-0.8, 1.45, 2.8), (-0.8, 1.45, 4.0), 0.14, "alloy")
    beam("Engineer_lift_arm", (-0.8, 1.45, 4.0), (-0.8, 0.1, 4.5), 0.11, "hazard")
    beam("Engineer_lift_cable", (-0.8, 0.1, 4.5), (-0.8, 0.1, 3.8), 0.04, "dark")
    for x in (-0.8, 0.8):
        cyl("Engineer_roof_beacon", (x, -2.0, 3.25), 0.15, 0.2, "light", 12)

def make_sentinel():
    make_vehicle("Sentinel", "olive", 3.1, 6.3, 1.45, "cyan", True)
    box("Sentinel_rear_engine_cover", (0, 1.6, 2.35), (1.8, 1.3, 0.45), "steel", 0.1)

def make_bulwark():
    make_vehicle("Bulwark", "sand", 3.8, 6.6, 1.8, "hazard", True)
    box("Bulwark_front_bumper", (0, -3.35, 1.3), (4.0, 0.35, 0.65), "alloy", 0.08)
    for x in (-1.6, 1.6):
        box("Bulwark_side_reactive_panel", (x, 0.0, 2.0), (0.3, 3.8, 1.0), "concrete", 0.08)

def make_aegis():
    make_vehicle("Aegis", "blue", 3.0, 5.8, 1.5, "cyan", True)
    for x in (-0.9, 0.9):
        box("Aegis_radar_array", (x, 0.8, 3.6), (0.35, 0.25, 1.0), "alloy", 0.04)
        torus("Aegis_radar_loop", (x, 0.8, 4.15), 0.38, 0.04, "cyan")

def make_vanguard():
    # A field command/support carrier with a raised sensor mast and relay array.
    make_vehicle("Vanguard", "blue", 3.5, 6.4, 1.7, "cyan", False)
    box("Vanguard_command_module", (0, 0.25, 3.0), (2.35, 2.1, 0.9), "steel", 0.14)
    box("Vanguard_roof_panel", (0, 0.25, 3.5), (1.9, 1.8, 0.16), "alloy", 0.04)
    beam("Vanguard_signal_mast", (0, 0.7, 3.5), (0, 0.7, 5.2), 0.055, "cyan")
    for x in (-0.75, 0.75):
        torus("Vanguard_relay_loop", (x, 0.25, 3.85), 0.42, 0.04, "light")
    box("Vanguard_rear_service_panel", (0, 2.8, 2.35), (1.8, 0.18, 0.9), "hazard", 0.03)

def make_skyguard():
    make_vehicle("Skyguard", "steel", 3.2, 6.0, 1.55, "light", True)
    for x in (-1.15, 1.15):
        cyl("Skyguard_sensor_pod", (x, 0.1, 3.65), 0.32, 1.0, "hazard", 12)
    box("Skyguard_radar_panel", (0, 1.35, 3.6), (1.7, 0.2, 0.65), "cyan", 0.04)

def make_wraith():
    make_vehicle("Wraith", "dark", 2.6, 6.2, 1.0, "cyan", False)
    box("Wraith_low_profile_cover", (0, 0.3, 2.85), (2.0, 3.1, 0.45), "dark", 0.16)
    for x in (-0.7, 0.7):
        beam("Wraith_optic", (x, -0.7, 3.0), (x, -1.5, 3.0), 0.06, "cyan")

VEHICLE_GENERATORS = [
    ("Surveyor", make_surveyor, "Tracked logistics hauler with visible cargo bed and collection crane."),
    ("Engineer", make_engineer, "Field service carrier with maintenance racks and utility lift."),
    ("Sentinel", make_sentinel, "Medium tracked field vehicle with central sensor turret."),
    ("Vanguard", make_vanguard, "Field command carrier with raised communications mast and support sensors."),
    ("Bulwark", make_bulwark, "Heavy armored support carrier with layered side panels."),
    ("Aegis", make_aegis, "Electronic support vehicle with twin radar loops."),
    ("Skyguard", make_skyguard, "Mobile airspace sensor vehicle with elevated radar array."),
    ("Wraith", make_wraith, "Low-profile reconnaissance vehicle with optical sensor bars."),
]



def make_terrain_grid(name, theme):
    """Build a compact 300m ground mesh with baked material regions and UVs."""
    divisions = 33
    half_size = 150.0
    vertices = []
    faces = []
    material_ids = []

    for row in range(divisions + 1):
        y = -half_size + (2.0 * half_size * row / divisions)
        for column in range(divisions + 1):
            x = -half_size + (2.0 * half_size * column / divisions)
            broad = math.sin(x * 0.028) * math.cos(y * 0.031)
            fine = math.sin((x + y) * 0.11) * 0.035

            if theme == "cinder":
                channel_distance = abs(y - 0.22 * x)
                channel = math.exp(-((channel_distance / 11.5) ** 2))
                terrace = math.sin(x * 0.055 + y * 0.018) * 0.10
                z = 0.08 * broad + terrace * 0.35 + fine * 0.35 - channel * 0.07
            else:
                channel_distance = abs(y)
                z = 0.045 * broad + math.sin(y * 0.02) * 0.018 + fine * 0.35

            vertices.append((x, y, z))

    for row in range(divisions):
        for column in range(divisions):
            v0 = row * (divisions + 1) + column
            v1 = v0 + 1
            v2 = v1 + divisions + 1
            v3 = v0 + divisions + 1
            faces.append((v0, v1, v2, v3))

            center_x = -half_size + (2.0 * half_size * (column + 0.5) / divisions)
            center_y = -half_size + (2.0 * half_size * (row + 0.5) / divisions)

            if theme == "frontier":
                # A broad service road crosses the deployment zone.
                if abs(center_y) < 7.5:
                    material_ids.append(2)
                elif abs(center_y) < 10.0 and int((center_x + 150.0) // 15.0) % 2 == 0:
                    material_ids.append(3)
                elif (int((center_x + 150.0) // 28.0) + int((center_y + 150.0) // 28.0)) % 7 == 0:
                    material_ids.append(1)
                else:
                    material_ids.append(0)
            else:
                channel_distance = abs(center_y - 0.22 * center_x)
                if channel_distance < 8.0:
                    material_ids.append(2)
                elif channel_distance < 15.0:
                    material_ids.append(1)
                elif (int((center_x + 150.0) // 24.0) + int((center_y + 150.0) // 24.0)) % 9 == 0:
                    material_ids.append(3)
                else:
                    material_ids.append(0)

    mesh = bpy.data.meshes.new(name + "_TerrainMesh")
    mesh.from_pydata(vertices, [], faces)
    mesh.update()
    ground = bpy.data.objects.new(name + "_Terrain", mesh)
    bpy.context.collection.objects.link(ground)

    material_names = (
        ("concrete", "sand", "dark", "hazard")
        if theme == "frontier"
        else ("basalt", "sand", "dark", "ember")
    )
    for material_name in material_names:
        mesh.materials.append(MATS[material_name])

    for polygon, material_id in zip(mesh.polygons, material_ids):
        polygon.material_index = material_id
        polygon.use_smooth = True

    uv_layer = mesh.uv_layers.new(name="UVMap")
    for polygon in mesh.polygons:
        for loop_index in polygon.loop_indices:
            vertex_index = mesh.loops[loop_index].vertex_index
            vx, vy, _ = vertices[vertex_index]
            uv_layer.data[loop_index].uv = (
                (vx + half_size) / (2.0 * half_size),
                (vy + half_size) / (2.0 * half_size),
            )

    return ground


def make_frontier_terrain():
    # A dusty industrial plateau with a wide service road and worn panel bands.
    make_terrain_grid("FrontierTerrain", "frontier")
    box("FrontierTerrain_ServiceRoad", (0.0, 0.0, 0.24), (296.0, 13.5, 0.28), "dark", 0.04)
    for index, x in enumerate(range(-132, 133, 24)):
        box(
            "FrontierTerrain_RoadMarker_%02d" % index,
            (float(x), 0.0, 0.42),
            (0.22, 8.5, 0.035),
            "hazard",
            0.005,
        )
    for index, y in enumerate((-42.0, 42.0)):
        box(
            "FrontierTerrain_ConcreteApron_%02d" % index,
            (0.0, y, 0.12),
            (286.0, 6.0, 0.20),
            "steel",
            0.035,
        )


def make_cinder_terrain():
    # A dark basalt basin with a shallow ash wash and warm mineral shoulders.
    make_terrain_grid("CinderTerrain", "cinder")
    for index, x in enumerate(range(-126, 127, 28)):
        y = 0.22 * float(x)
        box(
            "CinderTerrain_ChannelMarker_%02d" % index,
            (float(x), y, -0.02),
            (0.20, 7.5, 0.08),
            "ember",
            0.01,
        )
    for index, (x, y, sx, sy) in enumerate((
        (-112.0, -68.0, 14.0, 7.0),
        (-58.0, 54.0, 12.0, 8.0),
        (48.0, -92.0, 16.0, 7.0),
        (106.0, 76.0, 13.0, 9.0),
    )):
        box(
            "CinderTerrain_BasaltApron_%02d" % index,
            (x, y, 0.12),
            (sx, sy, 0.16),
            "basalt",
            0.04,
            rotation=(index - 1.5) * 8.0,
        )


ENVIRONMENT_GENERATORS = [
    ("AlloyDeposit", make_alloy_deposit, "Finite Alloy resource outcrop with layered stone and bright mineral seams."),
    ("CinderRidge", make_cinder_ridge, "Volcanic basalt ridge segment with warm mineral seams for Cinder Basin terrain corridors."),
    ("FrontierTerrain", make_frontier_terrain, "300m dusty industrial plateau tile with service road, concrete aprons and mobile-friendly PBR surface."),
    ("CinderTerrain", make_cinder_terrain, "300m volcanic basalt terrain tile with ash wash, mineral shoulders and shallow mapped channels."),
]


def setup_preview(name, objects, output_path):
    scene = bpy.context.scene
    if not objects:
        raise RuntimeError("Cannot render preview without mesh objects: " + name)

    model = objects[0]
    dimensions = model.dimensions.copy()
    max_dimension = max(float(dimensions.x), float(dimensions.y), float(dimensions.z), 1.0)
    bTerrainPreview = name in ("FrontierTerrain", "CinderTerrain")
    target = Vector((0.0, 0.0, 0.0 if bTerrainPreview else max(0.65, float(dimensions.z) * 0.43)))
    camera_distance = max_dimension * (2.1 if bTerrainPreview else 2.8)
    camera_direction = (
        Vector((1.1, -1.65, 4.2)).normalized()
        if bTerrainPreview
        else Vector((1.65, -2.35, 1.65)).normalized()
    )

    bpy.ops.object.camera_add(location=target + camera_direction * camera_distance)
    camera = bpy.context.object
    camera.name = "PreviewCamera"
    direction = target - camera.location
    camera.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()
    camera.data.type = "ORTHO"
    camera.data.ortho_scale = (
        max(float(dimensions.x), float(dimensions.y)) * 1.42
        if bTerrainPreview
        else max(
            float(dimensions.x) * 1.52,
            float(dimensions.y) * 1.50,
            float(dimensions.z) * 1.65,
            5.5,
        )
    )
    scene.camera = camera

    # CPU Cycles with denoising avoids EGL/OpenGL dependencies on headless runners.
    scene.render.engine = "CYCLES"
    scene.cycles.device = "CPU"
    scene.cycles.samples = 32
    scene.cycles.use_denoising = True
    scene.render.resolution_x = 768
    scene.render.resolution_y = 576
    scene.render.resolution_percentage = 100
    scene.render.image_settings.file_format = "PNG"
    scene.render.filepath = output_path
    scene.render.film_transparent = False
    scene.view_settings.view_transform = "AgX"
    scene.view_settings.look = "AgX - Medium High Contrast"
    scene.view_settings.exposure = 2.35
    scene.view_settings.gamma = 1.0
    scene.display.shading.light = "STUDIO"

    scene.world.use_nodes = True
    background = scene.world.node_tree.nodes.get("Background")
    if background:
        background.inputs["Color"].default_value = (0.10, 0.13, 0.16, 1.0)
        background.inputs["Strength"].default_value = 1.8

    # A preview-only floor is added after GLB export, so it is not included in
    # the runtime model sent to Unreal.
    floor_size = max_dimension * (1.08 if bTerrainPreview else 5.0)
    preview_floor_z = -0.55 if bTerrainPreview else -0.18
    bpy.ops.mesh.primitive_plane_add(size=floor_size, location=(0.0, 0.0, preview_floor_z))
    preview_floor = bpy.context.object
    preview_floor.name = "PreviewGround"
    finish_obj(preview_floor, "steel", 0.0, False)

    bpy.ops.object.light_add(type="AREA", location=(camera.location.x * 0.72, camera.location.y * 0.72, target.z + max_dimension * 1.85))
    key = bpy.context.object
    key.data.energy = 48000
    key.data.shape = "DISK"
    key.data.size = max_dimension * 1.2
    key_direction = target - key.location
    key.rotation_euler = key_direction.to_track_quat("-Z", "Y").to_euler()

    bpy.ops.object.light_add(type="AREA", location=(-max_dimension * 1.6, max_dimension * 0.95, target.z + max_dimension * 0.9))
    fill = bpy.context.object
    fill.data.energy = 28000
    fill.data.shape = "DISK"
    fill.data.size = max_dimension * 1.0
    fill_direction = target - fill.location
    fill.rotation_euler = fill_direction.to_track_quat("-Z", "Y").to_euler()

    bpy.ops.object.light_add(type="AREA", location=(0.0, max_dimension * 1.7, target.z + max_dimension * 1.65))
    rim = bpy.context.object
    rim.data.energy = 24000
    rim.data.shape = "DISK"
    rim.data.size = max_dimension * 0.85
    rim_direction = target - rim.location
    rim.rotation_euler = rim_direction.to_track_quat("-Z", "Y").to_euler()

    # A sun light guarantees broad, even illumination even when the studio
    # area-light positions scale differently for small units and large bases.
    bpy.ops.object.light_add(type="SUN", location=(max_dimension * 1.4, -max_dimension * 2.0, max_dimension * 2.8))
    sun = bpy.context.object
    sun.data.energy = 4.5
    sun.data.angle = math.radians(18.0)
    sun_direction = target - sun.location
    sun.rotation_euler = sun_direction.to_track_quat("-Z", "Y").to_euler()

    bpy.ops.render.render(write_still=True)

def export_asset(name, builder, description, folder):
    clear_scene()
    before = set(bpy.data.objects)
    builder()
    created = [o for o in bpy.data.objects if o not in before]
    # Remove any stale camera/light from builders; only model geometry is exported.
    mesh_objects = [o for o in created if o.type == "MESH"]
    if not mesh_objects:
        raise RuntimeError("Asset generated no mesh objects: " + name)

    # UV unwrap every component while it is still independently editable.
    unwrap_mesh_objects(mesh_objects)

    # Preserve the editable Blender source before combining it for runtime import.
    blend_source_path = os.path.join(BLEND_SOURCES, name + ".blend")
    bpy.ops.wm.save_as_mainfile(filepath=blend_source_path, compress=True)

    # Bake bevel modifiers on each component before joining; otherwise joining
    # can discard the non-active components' modifier stacks.
    apply_runtime_bevels(mesh_objects)

    # Collapse the kit into one Static Mesh asset while keeping material slots.
    # All parts use a ground-centred world origin, making the result easy to place.
    bpy.ops.object.select_all(action="DESELECT")
    bpy.context.scene.cursor.location = (0.0, 0.0, 0.0)
    for obj in mesh_objects:
        obj.select_set(True)
        bpy.context.view_layer.objects.active = obj
        bpy.ops.object.origin_set(type="ORIGIN_CURSOR")
    bpy.context.view_layer.objects.active = mesh_objects[0]
    bpy.ops.object.join()
    combined_mesh = bpy.context.object
    combined_mesh.name = "SM_" + name
    vertex_count = len(combined_mesh.data.vertices)
    triangle_count = sum(max(0, len(poly.vertices) - 2) for poly in combined_mesh.data.polygons)
    mesh_objects = [combined_mesh]
    combined_mesh.select_set(True)

    glb_path = os.path.join(folder, name + ".glb")
    bpy.ops.export_scene.gltf(
        filepath=glb_path,
        export_format="GLB",
        use_selection=True,
        export_apply=True,
        export_materials="EXPORT",
        export_yup=True,
        export_animations=False,
    )
    preview_path = os.path.join(PREVIEWS, "T_" + name + ".png")
    setup_preview(name, mesh_objects, preview_path)

    # Delete preview camera/light before next asset, then reset all objects.
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete(use_global=False)
    return {
        "name": name,
        "type": "building" if folder == BUILDINGS else ("vehicle" if folder == VEHICLES else "environment"),
        "file": os.path.relpath(glb_path, OUT).replace(os.sep, "/"),
        "blend_source": os.path.relpath(blend_source_path, OUT).replace(os.sep, "/"),
        "preview": os.path.relpath(preview_path, OUT).replace(os.sep, "/"),
        "description": description,
        "mesh_object_count": len(mesh_objects),
        "vertex_count": vertex_count,
        "triangle_count": triangle_count,
        "texture_resolution_px": 256,
        "surface_maps": ["baseColor", "roughness", "normal"],
        "bevel_segments": 3,
        "format": "glTF Binary",
        "units": "meters",
        "origin": "ground-centred",
    }

manifest = {
    "project": "FRONTLINE",
    "generator": "Blender Python procedural pipeline",
    "asset_style": "original industrial strategy-game kit",
    "target": "Unreal Engine Android",
    "assets": [],
}
for name, builder, description in BUILDING_GENERATORS:
    manifest["assets"].append(export_asset(name, builder, description, BUILDINGS))
for name, builder, description in VEHICLE_GENERATORS:
    manifest["assets"].append(export_asset(name, builder, description, VEHICLES))
for name, builder, description in ENVIRONMENT_GENERATORS:
    manifest["assets"].append(export_asset(name, builder, description, ENVIRONMENT))

with open(os.path.join(OUT, "asset-manifest.json"), "w", encoding="utf-8") as handle:
    json.dump(manifest, handle, indent=2, ensure_ascii=False)

print("FRONTLINE_ASSET_PIPELINE=PASS")
print("Generated assets:", len(manifest["assets"]))
print("Output:", OUT)
