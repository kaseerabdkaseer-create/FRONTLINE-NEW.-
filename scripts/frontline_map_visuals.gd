extends Node3D

const MAP_LIMIT := 340.0

func generate(map_id: String) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 481920 if map_id == "relay_plateau" else (725381 if map_id == "frostline" else 904117)
	var rock_a := _material(Color(0.17, 0.22, 0.21), 0.02, 0.98)
	var rock_b := _material(Color(0.30, 0.29, 0.25), 0.03, 0.96)
	var metal := _material(Color(0.10, 0.16, 0.18), 0.62, 0.56)
	var accent := _material(Color(0.72, 0.50, 0.22), 0.20, 0.75, Color(0.12, 0.055, 0.01))
	if map_id == "frostline":
		rock_a = _material(Color(0.34, 0.43, 0.48), 0.04, 0.96)
		rock_b = _material(Color(0.57, 0.66, 0.68), 0.06, 0.90)
		metal = _material(Color(0.13, 0.23, 0.29), 0.66, 0.48)
		accent = _material(Color(0.63, 0.85, 0.91), 0.30, 0.38, Color(0.12, 0.26, 0.32))
	elif map_id == "redstone":
		rock_a = _material(Color(0.28, 0.16, 0.12), 0.0, 1.0)
		rock_b = _material(Color(0.48, 0.28, 0.18), 0.02, 0.98)
		metal = _material(Color(0.18, 0.14, 0.13), 0.48, 0.67)
		accent = _material(Color(0.90, 0.55, 0.23), 0.12, 0.82, Color(0.15, 0.055, 0.01))
	elif map_id == "greenbelt":
		rock_a = _material(Color(0.12, 0.20, 0.15), 0.0, 0.98)
		rock_b = _material(Color(0.25, 0.31, 0.20), 0.0, 0.96)
		metal = _material(Color(0.10, 0.19, 0.18), 0.48, 0.63)
		accent = _material(Color(0.46, 0.71, 0.36), 0.12, 0.78, Color(0.07, 0.14, 0.04))
	elif map_id == "harbor_district":
		rock_a = _material(Color(0.20, 0.28, 0.29), 0.08, 0.88)
		rock_b = _material(Color(0.34, 0.40, 0.39), 0.12, 0.82)
		metal = _material(Color(0.075, 0.13, 0.16), 0.72, 0.42)
		accent = _material(Color(0.88, 0.58, 0.25), 0.22, 0.68, Color(0.18, 0.075, 0.018))

	# Extended map shoulders frame the playable plateau and add distant scale.
	for side_value in [-1.0, 1.0]:
		var side: float = float(side_value)
		for i in range(7):
			var z: float = -57.0 + float(i) * 14.0
			var x: float = side * rng.randf_range(56.0, 63.0)
			_rock(Vector3(x, rng.randf_range(0.8, 1.8), z), rng.randf_range(3.0, 5.2), rock_a if i % 2 == 0 else rock_b, rng)
		_box(Vector3(0.48, 0.46, 74.0), metal, Vector3(side * 54.0, 0.28, 0.0))
		for z in [-32.0, -16.0, 0.0, 16.0, 32.0]:
			_cylinder(0.28, 0.72, accent, Vector3(side * 53.7, 0.58, z))

	if map_id == "relay_plateau":
		_build_relay_outskirts(rock_a, rock_b, metal, accent, rng)
	elif map_id == "frostline":
		_build_frostline(rock_a, rock_b, metal, accent, rng)
	elif map_id == "greenbelt":
		_build_greenbelt(rock_a, rock_b, metal, accent, rng)
	elif map_id == "harbor_district":
		_build_harbor_district(rock_a, rock_b, metal, accent, rng)
	else:
		_build_redstone(rock_a, rock_b, metal, accent, rng)
	if map_id != "greenbelt" and map_id != "harbor_district":
		_build_forests(map_id, rng)
	_build_asset_dressing(map_id, rng)
	_build_distant_forests(map_id, rng)
	_build_theatre_landmark(map_id)


func _build_theatre_landmark(map_id: String) -> void:
	# One map-specific skyline landmark gives each theatre a memorable distant
	# silhouette. These are decorative MeshInstances only: no collision bodies,
	# navigation blockers or gameplay rules are added.
	if map_id == "harbor_district":
		# The port already has its own cranes, quays and moored cargo vessel.
		return

	var landmark := Node3D.new()
	var steel := _material(Color(0.16, 0.22, 0.22), 0.62, 0.54)
	var concrete := _material(Color(0.39, 0.41, 0.37), 0.08, 0.92)
	var pale := _material(Color(0.65, 0.69, 0.62), 0.22, 0.72)
	var accent := _material(Color(0.84, 0.57, 0.22), 0.20, 0.68, Color(0.13, 0.065, 0.018))
	var glass := _material(Color(0.12, 0.35, 0.38), 0.42, 0.34, Color(0.025, 0.11, 0.13))

	match map_id:
		"relay_plateau":
			landmark.name = "RelayPlateau_Overwatch_Gantry"
			landmark.position = Vector3(0.0, 0.0, -154.0)
			add_child(landmark)
			_landmark_box(landmark, Vector3(29.0, 0.48, 15.0), concrete, Vector3(0.0, 0.24, 0.0))
			for side in [-1.0, 1.0]:
				for depth in [-1.0, 1.0]:
					_landmark_box(landmark, Vector3(0.78, 16.0, 0.78), steel, Vector3(side * 11.0, 8.0, depth * 4.8))
					_landmark_box(landmark, Vector3(1.05, 0.38, 1.05), accent, Vector3(side * 11.0, 0.68, depth * 4.8))
				var brace := _landmark_box(landmark, Vector3(15.0, 0.34, 0.42), pale, Vector3(side * 6.3, 8.0, 0.0))
				brace.rotation.z = -side * 0.62
				_landmark_box(landmark, Vector3(0.72, 17.0, 0.72), steel, Vector3(side * 11.0, 8.5, 0.0))
			_landmark_box(landmark, Vector3(25.0, 0.92, 1.15), steel, Vector3(0.0, 16.5, 0.0))
			_landmark_box(landmark, Vector3(18.0, 0.22, 0.34), accent, Vector3(0.0, 15.82, 0.0))
			for index in range(5):
				var lamp_x := -8.0 + float(index) * 4.0
				_landmark_cylinder(landmark, 0.16, 1.2, glass, Vector3(lamp_x, 17.25, 0.0))
			_landmark_box(landmark, Vector3(0.35, 7.0, 0.35), pale, Vector3(0.0, 12.6, -5.2))
			_landmark_box(landmark, Vector3(8.0, 0.26, 0.26), accent, Vector3(0.0, 15.7, -5.2))
		"frostline":
			landmark.name = "Frostline_Sensor_Dome"
			landmark.position = Vector3(0.0, 0.0, 154.0)
			add_child(landmark)
			_landmark_box(landmark, Vector3(22.0, 0.48, 17.0), concrete, Vector3(0.0, 0.24, 0.0))
			_landmark_box(landmark, Vector3(13.0, 0.72, 10.0), steel, Vector3(0.0, 0.78, 0.0))
			var dome_mesh := SphereMesh.new()
			dome_mesh.radius = 1.0
			dome_mesh.height = 1.8
			dome_mesh.radial_segments = 20
			dome_mesh.rings = 12
			var dome := _landmark_mesh_part(landmark, dome_mesh, glass, Vector3(0.0, 4.2, 0.0))
			dome.scale = Vector3(6.2, 4.0, 5.2)
			for side in [-1.0, 1.0]:
				_landmark_cylinder(landmark, 0.95, 7.2, pale, Vector3(side * 8.0, 3.9, 0.0))
				_landmark_cylinder(landmark, 0.20, 3.0, accent, Vector3(side * 8.0, 8.9, 0.0))
				_landmark_box(landmark, Vector3(4.0, 0.24, 0.24), pale, Vector3(side * 5.0, 8.0, 0.0))
			_landmark_cylinder(landmark, 0.16, 8.0, steel, Vector3(0.0, 4.4, -7.0))
			_landmark_box(landmark, Vector3(5.2, 0.24, 0.24), accent, Vector3(0.0, 7.9, -7.0))
			_landmark_cylinder(landmark, 0.32, 0.55, accent, Vector3(0.0, 8.4, -7.0))
		"redstone":
			landmark.name = "Redstone_Excavation_Derrick"
			landmark.position = Vector3(0.0, 0.0, -158.0)
			add_child(landmark)
			_landmark_box(landmark, Vector3(23.0, 0.55, 18.0), concrete, Vector3(0.0, 0.28, 0.0))
			for side in [-1.0, 1.0]:
				var leg := _landmark_box(landmark, Vector3(0.74, 16.0, 0.74), steel, Vector3(side * 6.2, 8.2, -2.0))
				leg.rotation.z = -side * 0.12
				var rear_leg := _landmark_box(landmark, Vector3(0.74, 14.0, 0.74), steel, Vector3(side * 6.2, 7.2, 5.0))
				rear_leg.rotation.z = side * 0.16
				for height in [4.5, 9.0, 13.2]:
					_landmark_box(landmark, Vector3(13.2, 0.38, 0.42), pale, Vector3(0.0, height, 1.5))
					var crossbrace := _landmark_box(landmark, Vector3(11.0, 0.28, 0.32), accent, Vector3(side * 3.0, height - 2.1, 1.5))
					crossbrace.rotation.z = side * 0.42
			_landmark_box(landmark, Vector3(15.0, 0.88, 1.15), accent, Vector3(0.0, 16.0, 1.0))
			_landmark_cylinder(landmark, 0.72, 2.8, steel, Vector3(0.0, 14.0, 1.0))
			_landmark_cylinder(landmark, 0.18, 8.0, pale, Vector3(0.0, 9.6, 1.0))
			for side in [-1.0, 1.0]:
				_landmark_cylinder(landmark, 1.25, 5.2, concrete, Vector3(side * 9.0, 2.8, -5.0))
				_landmark_cylinder(landmark, 1.30, 0.24, accent, Vector3(side * 9.0, 5.45, -5.0))
		"greenbelt":
			landmark.name = "Greenbelt_Bioresearch_Pavilion"
			landmark.position = Vector3(0.0, 0.0, -156.0)
			add_child(landmark)
			_landmark_box(landmark, Vector3(25.0, 0.46, 18.0), concrete, Vector3(0.0, 0.23, 0.0))
			_landmark_box(landmark, Vector3(12.0, 4.8, 8.0), pale, Vector3(0.0, 2.8, 0.0))
			_landmark_box(landmark, Vector3(12.5, 0.30, 8.5), steel, Vector3(0.0, 5.35, 0.0))
			var greenhouse_mesh := SphereMesh.new()
			greenhouse_mesh.radius = 1.0
			greenhouse_mesh.height = 1.6
			greenhouse_mesh.radial_segments = 18
			greenhouse_mesh.rings = 10
			var greenhouse := _landmark_mesh_part(landmark, greenhouse_mesh, glass, Vector3(0.0, 4.2, 6.0))
			greenhouse.scale = Vector3(5.0, 3.8, 4.5)
			for side in [-1.0, 1.0]:
				for depth in [-1.0, 1.0]:
					_landmark_cylinder(landmark, 1.05, 4.2, steel, Vector3(side * 9.0, 2.2, depth * 5.2))
					_landmark_cylinder(landmark, 1.10, 0.20, accent, Vector3(side * 9.0, 4.35, depth * 5.2))
				var pipe := _landmark_cylinder(landmark, 0.22, 13.0, pale, Vector3(side * 7.0, 2.8, 0.0))
				pipe.rotation.z = PI / 2.0
			_landmark_box(landmark, Vector3(0.30, 6.5, 0.30), steel, Vector3(0.0, 3.5, -5.0))
			_landmark_box(landmark, Vector3(6.0, 0.22, 0.22), accent, Vector3(0.0, 6.1, -5.0))

	_disable_landmark_shadows(landmark)


func _disable_landmark_shadows(parent: Node) -> void:
	for child in parent.get_children():
		if child is GeometryInstance3D:
			(child as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_disable_landmark_shadows(child)



func _landmark_box(parent: Node3D, size: Vector3, material: Material, at: Vector3) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	node.mesh = mesh
	node.material_override = material
	node.position = at
	parent.add_child(node)
	return node


func _landmark_cylinder(parent: Node3D, radius: float, height: float, material: Material, at: Vector3) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 12
	node.mesh = mesh
	node.material_override = material
	node.position = at
	parent.add_child(node)
	return node


func _landmark_mesh_part(parent: Node3D, mesh: Mesh, material: Material, at: Vector3) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = material
	node.position = at
	parent.add_child(node)
	return node


func _build_distant_forests(map_id: String, rng: RandomNumberGenerator) -> void:
	# Several independently culled forest belts make the expanded theatre feel inhabited.
	var trunk_material := _material(Color(0.18, 0.13, 0.095), 0.0, 1.0)
	var leaf_a := _material(Color(0.08, 0.23, 0.14), 0.0, 0.98)
	var leaf_b := _material(Color(0.16, 0.34, 0.19), 0.0, 0.96)
	var leaf_c := _material(Color(0.28, 0.43, 0.24), 0.0, 0.94)
	if map_id == "frostline":
		trunk_material = _material(Color(0.16, 0.19, 0.21), 0.0, 1.0)
		leaf_a = _material(Color(0.07, 0.20, 0.27), 0.0, 0.98)
		leaf_b = _material(Color(0.12, 0.31, 0.38), 0.0, 0.96)
		leaf_c = _material(Color(0.42, 0.59, 0.64), 0.0, 0.94)
	elif map_id == "redstone":
		trunk_material = _material(Color(0.29, 0.17, 0.11), 0.0, 1.0)
		leaf_a = _material(Color(0.30, 0.21, 0.12), 0.0, 1.0)
		leaf_b = _material(Color(0.43, 0.29, 0.14), 0.0, 1.0)
		leaf_c = _material(Color(0.57, 0.39, 0.20), 0.0, 1.0)
	elif map_id == "greenbelt":
		leaf_a = _material(Color(0.055, 0.19, 0.10), 0.0, 0.98)
		leaf_b = _material(Color(0.11, 0.29, 0.15), 0.0, 0.96)
		leaf_c = _material(Color(0.20, 0.39, 0.20), 0.0, 0.94)
	elif map_id == "harbor_district":
		leaf_a = _material(Color(0.08, 0.21, 0.19), 0.0, 0.98)
		leaf_b = _material(Color(0.13, 0.31, 0.26), 0.0, 0.96)
		leaf_c = _material(Color(0.24, 0.41, 0.31), 0.0, 0.94)

	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.12
	trunk_mesh.bottom_radius = 0.28
	trunk_mesh.height = 3.2
	trunk_mesh.radial_segments = 8
	var crown_mesh := SphereMesh.new()
	crown_mesh.radius = 1.0
	crown_mesh.height = 1.9
	crown_mesh.radial_segments = 10
	crown_mesh.rings = 6
	var shrub_mesh := SphereMesh.new()
	shrub_mesh.radius = 1.0
	shrub_mesh.height = 1.3
	shrub_mesh.radial_segments = 8
	shrub_mesh.rings = 5

	var centres := [
		Vector2(-224.0, -218.0), Vector2(-224.0, 0.0), Vector2(-224.0, 218.0),
		Vector2(224.0, -218.0), Vector2(224.0, 0.0), Vector2(224.0, 218.0),
		Vector2(-150.0, -226.0), Vector2(0.0, -226.0), Vector2(150.0, -226.0),
		Vector2(-150.0, 226.0), Vector2(0.0, 226.0), Vector2(150.0, 226.0),
		Vector2(-112.0, -150.0), Vector2(-112.0, 150.0), Vector2(112.0, -150.0), Vector2(112.0, 150.0),
		Vector2(-184.0, -75.0), Vector2(-184.0, 75.0), Vector2(184.0, -75.0), Vector2(184.0, 75.0),
		Vector2(-294.0, -116.0), Vector2(-294.0, 116.0), Vector2(294.0, -116.0), Vector2(294.0, 116.0),
		Vector2(-118.0, -294.0), Vector2(118.0, -294.0), Vector2(-118.0, 294.0), Vector2(118.0, 294.0)
	]
	for grove_index in range(centres.size()):
		var centre: Vector2 = centres[grove_index]
		var trunks: Array[Transform3D] = []
		var dark_canopies: Array[Transform3D] = []
		var mid_canopies: Array[Transform3D] = []
		var high_canopies: Array[Transform3D] = []
		var shrubs: Array[Transform3D] = []
		var count := rng.randi_range(10, 15)
		for tree_index in range(count):
			var at := Vector3(centre.x + rng.randf_range(-15.0, 15.0), 0.0, centre.y + rng.randf_range(-15.0, 15.0))
			var tree_scale := rng.randf_range(0.90, 1.65)
			var yaw := rng.randf_range(-PI, PI)
			var trunk_basis := Basis(Vector3.UP, yaw).scaled(Vector3(tree_scale, tree_scale, tree_scale))
			trunks.append(Transform3D(trunk_basis, Vector3(at.x - centre.x, 1.60 * tree_scale, at.z - centre.y)))
			for crown_index in range(3):
				var crown_scale := Vector3(1.34, 1.05, 1.26) * tree_scale
				var crown_at := Vector3(at.x - centre.x + rng.randf_range(-0.45, 0.45), (2.35 + float(crown_index) * 0.62) * tree_scale, at.z - centre.y + rng.randf_range(-0.42, 0.42))
				var crown_transform := Transform3D(Basis(Vector3.UP, yaw + float(crown_index) * 0.24).scaled(crown_scale), crown_at)
				match crown_index:
					0:
						dark_canopies.append(crown_transform)
					1:
						mid_canopies.append(crown_transform)
					_:
						high_canopies.append(crown_transform)
			if tree_index % 2 == 0:
				var shrub_scale := Vector3(rng.randf_range(0.8, 1.5), rng.randf_range(0.35, 0.62), rng.randf_range(0.75, 1.3))
				shrubs.append(Transform3D(Basis(Vector3.UP, rng.randf_range(-PI, PI)).scaled(shrub_scale), Vector3(at.x - centre.x + rng.randf_range(-3.5, 3.5), 0.42, at.z - centre.y + rng.randf_range(-3.5, 3.5))))
		var sector := Node3D.new()
		sector.name = "DistantGrove_%02d" % grove_index
		sector.position = Vector3(centre.x, 0.0, centre.y)
		add_child(sector)
		_add_sector_multimesh(sector, "TreeTrunks", trunk_mesh, trunk_material, trunks)
		_add_sector_multimesh(sector, "TreeCanopy_Dark", crown_mesh, leaf_a, dark_canopies)
		_add_sector_multimesh(sector, "TreeCanopy_Mid", crown_mesh, leaf_b, mid_canopies)
		_add_sector_multimesh(sector, "TreeCanopy_High", crown_mesh, leaf_c, high_canopies)
		_add_sector_multimesh(sector, "Understory", shrub_mesh, leaf_a, shrubs)


func _add_sector_multimesh(parent: Node3D, name_value: String, mesh: Mesh, material: Material, transforms: Array[Transform3D]) -> void:
	if transforms.is_empty():
		return
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = mesh
	multi.instance_count = transforms.size()
	for index in range(transforms.size()):
		multi.set_instance_transform(index, transforms[index])
	var instance := MultiMeshInstance3D.new()
	instance.name = name_value
	instance.multimesh = multi
	instance.material_override = material
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(instance)


var _asset_scene_cache: Dictionary = {}


func _build_asset_dressing(map_id: String, rng: RandomNumberGenerator) -> void:
	# Licensed decorative assets are kept on outer shoulders to preserve open lanes.
	if map_id == "harbor_district":
		var buildings := [
			"res://assets/environment/city/building-type-a.glb",
			"res://assets/environment/city/building-type-b.glb",
			"res://assets/environment/city/building-type-c.glb",
			"res://assets/environment/city/building-type-d.glb",
			"res://assets/environment/city/house-a.glb",
			"res://assets/environment/city/house-b.glb",
			"res://assets/environment/city/tower-a.glb",
			"res://assets/environment/city/tower-c.glb"
		]
		var positions := [
			Vector3(-66.0, 0.0, -43.0), Vector3(-68.0, 0.0, -12.0),
			Vector3(-66.0, 0.0, 20.0), Vector3(-63.0, 0.0, 47.0),
			Vector3(66.0, 0.0, -43.0), Vector3(68.0, 0.0, -12.0),
			Vector3(66.0, 0.0, 20.0), Vector3(63.0, 0.0, 47.0)
		]
		for index in range(buildings.size()):
			_add_imported_asset(buildings[index], positions[index], rng.randf_range(1.0, 1.35), rng.randf_range(-PI, PI))
		for side in [-1.0, 1.0]:
			for z in [-34.0, -1.0, 32.0]:
				_add_imported_asset("res://assets/environment/city/tree-small.glb", Vector3(side * 58.0, 0.0, z), rng.randf_range(1.2, 1.8), rng.randf_range(-PI, PI))
	elif map_id == "pine_valley":
		for side in [-1.0, 1.0]:
			for index in range(7):
				var at := Vector3(side * rng.randf_range(50.0, 74.0), 0.0, rng.randf_range(-64.0, 64.0))
				var path := "res://assets/environment/nature/pine.glb" if index % 3 != 0 else "res://assets/environment/nature/tree.glb"
				_add_imported_asset(path, at, rng.randf_range(1.7, 2.45), rng.randf_range(-PI, PI))
				if index % 2 == 0:
					_add_imported_asset("res://assets/environment/nature/bush.glb", at + Vector3(side * 3.1, 0.0, 1.8), rng.randf_range(0.9, 1.35), rng.randf_range(-PI, PI))
			for index in range(3):
				_add_imported_asset("res://assets/environment/nature/fern.glb", Vector3(side * rng.randf_range(42.0, 52.0), 0.0, rng.randf_range(-52.0, 52.0)), rng.randf_range(0.75, 1.15), rng.randf_range(-PI, PI))
	else:
		for side in [-1.0, 1.0]:
			for index in range(2):
				var at := Vector3(side * rng.randf_range(61.0, 75.0), 0.0, rng.randf_range(-61.0, 61.0))
				var model := "res://assets/environment/nature/tree.glb"
				if map_id == "frostline":
					model = "res://assets/environment/nature/pine.glb"
				elif map_id == "redstone":
					model = "res://assets/environment/nature/dead-tree.glb"
				_add_imported_asset(model, at, rng.randf_range(1.35, 1.9), rng.randf_range(-PI, PI))
				if index == 0:
					_add_imported_asset("res://assets/environment/nature/bush.glb", at + Vector3(side * 2.2, 0.0, -1.2), 0.85, rng.randf_range(-PI, PI))


func _add_imported_asset(path: String, at: Vector3, scale_value: float, yaw: float) -> void:
	if not _asset_scene_cache.has(path):
		_asset_scene_cache[path] = load(path) as PackedScene
	var packed := _asset_scene_cache[path] as PackedScene
	if packed == null:
		push_warning("FRONTLINE environment asset could not be loaded: " + path)
		return
	var instance := packed.instantiate() as Node3D
	if instance == null:
		push_warning("FRONTLINE environment asset root is not Node3D: " + path)
		return
	instance.position = at
	instance.rotation.y = yaw
	instance.scale = Vector3.ONE * scale_value
	instance.name = path.get_file().get_basename().replace("-", "_")
	add_child(instance)


func _build_forests(map_id: String, rng: RandomNumberGenerator) -> void:
	var trunk_material := _material(Color(0.20, 0.15, 0.11), 0.0, 1.0)
	var crown_a := _material(Color(0.13, 0.29, 0.20), 0.0, 0.96)
	var crown_b := _material(Color(0.20, 0.39, 0.25), 0.0, 0.94)
	var crown_c := _material(Color(0.28, 0.46, 0.29), 0.0, 0.92)
	var snow := _material(Color(0.80, 0.88, 0.91), 0.0, 0.92)
	var shrub_material := _material(Color(0.18, 0.31, 0.22), 0.0, 1.0)
	if map_id == "frostline":
		trunk_material = _material(Color(0.13, 0.17, 0.20), 0.0, 1.0)
		crown_a = _material(Color(0.07, 0.20, 0.29), 0.0, 0.96)
		crown_b = _material(Color(0.11, 0.30, 0.40), 0.0, 0.94)
		crown_c = _material(Color(0.22, 0.43, 0.53), 0.0, 0.93)
		shrub_material = _material(Color(0.28, 0.40, 0.45), 0.0, 1.0)
	elif map_id == "redstone":
		trunk_material = _material(Color(0.28, 0.16, 0.10), 0.0, 1.0)
		crown_a = _material(Color(0.35, 0.25, 0.14), 0.0, 1.0)
		crown_b = _material(Color(0.48, 0.32, 0.16), 0.0, 1.0)
		crown_c = _material(Color(0.60, 0.41, 0.20), 0.0, 1.0)
		shrub_material = _material(Color(0.43, 0.31, 0.19), 0.0, 1.0)

	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.12
	trunk_mesh.bottom_radius = 0.24
	trunk_mesh.height = 2.8
	trunk_mesh.radial_segments = 7
	var cone_low := CylinderMesh.new()
	cone_low.bottom_radius = 1.65
	cone_low.top_radius = 0.0
	cone_low.height = 2.45
	cone_low.radial_segments = 7
	var cone_mid := CylinderMesh.new()
	cone_mid.bottom_radius = 1.26
	cone_mid.top_radius = 0.0
	cone_mid.height = 2.05
	cone_mid.radial_segments = 7
	var cone_high := CylinderMesh.new()
	cone_high.bottom_radius = 0.88
	cone_high.top_radius = 0.0
	cone_high.height = 1.62
	cone_high.radial_segments = 7
	var canopy_mesh := SphereMesh.new()
	canopy_mesh.radius = 1.0
	canopy_mesh.height = 1.8
	canopy_mesh.radial_segments = 8
	canopy_mesh.rings = 5
	var shrub_mesh := SphereMesh.new()
	shrub_mesh.radius = 1.0
	shrub_mesh.height = 1.25
	shrub_mesh.radial_segments = 7
	shrub_mesh.rings = 4

	# Four perimeter groves frame the arena; bases and the central routes remain open.
	var grove_centres := [
		Vector2(-49.0, -44.0), Vector2(49.0, -44.0),
		Vector2(-49.0, 44.0), Vector2(49.0, 44.0)
	]
	for grove_index in range(grove_centres.size()):
		var centre: Vector2 = grove_centres[grove_index]
		for tree_index in range(8):
			var at := Vector3(
				centre.x + rng.randf_range(-4.2, 4.2),
				0.0,
				centre.y + rng.randf_range(-4.2, 4.2)
			)
			var scale_factor := rng.randf_range(0.78, 1.28)
			var tree := Node3D.new()
			tree.name = "ForestTree_%02d_%02d" % [grove_index, tree_index]
			tree.position = at
			tree.rotation.y = rng.randf_range(-PI, PI)
			tree.scale = Vector3.ONE * scale_factor
			add_child(tree)
			if map_id == "redstone":
				var trunk := _mesh_part(trunk_mesh, trunk_material, Vector3(0.0, 1.25, 0.0))
				trunk.scale = Vector3(1.0, 0.72, 1.0)
				tree.add_child(trunk)
				for branch_index in range(5):
					var angle := TAU * float(branch_index) / 5.0
					var branch := _mesh_part(cone_mid, crown_b if branch_index % 2 == 0 else crown_c, Vector3(cos(angle) * 0.66, 2.35, sin(angle) * 0.66))
					branch.scale = Vector3(0.52, 0.54, 0.52)
					branch.rotation.z = cos(angle) * 0.35
					tree.add_child(branch)
			else:
				var trunk := _mesh_part(trunk_mesh, trunk_material, Vector3(0.0, 1.38, 0.0))
				tree.add_child(trunk)
				if map_id == "frostline":
					var low := _mesh_part(cone_low, crown_a, Vector3(0.0, 2.35, 0.0))
					var mid := _mesh_part(cone_mid, crown_b, Vector3(0.0, 3.28, 0.0))
					var high := _mesh_part(cone_high, snow if tree_index % 3 == 0 else crown_c, Vector3(0.0, 4.15, 0.0))
					tree.add_child(low)
					tree.add_child(mid)
					tree.add_child(high)
				else:
					for crown_index in range(3):
						var offset := Vector3(
							rng.randf_range(-0.45, 0.45),
							2.4 + float(crown_index) * 0.56,
							rng.randf_range(-0.40, 0.40)
						)
						var crown := _mesh_part(canopy_mesh, crown_a if crown_index == 0 else (crown_b if crown_index == 1 else crown_c), offset)
						crown.scale = Vector3(1.25 - float(crown_index) * 0.13, 0.95, 1.18 - float(crown_index) * 0.10)
						tree.add_child(crown)

		# Small bushes soften the transition from natural ground to the arena floor.
		for shrub_index in range(7):
			var shrub_at := Vector3(
				centre.x + rng.randf_range(-7.0, 7.0),
				0.35,
				centre.y + rng.randf_range(-7.0, 7.0)
			)
			var shrub := _mesh_part(shrub_mesh, shrub_material, shrub_at)
			shrub.scale = Vector3(rng.randf_range(0.55, 1.05), rng.randf_range(0.42, 0.78), rng.randf_range(0.65, 1.12))
			add_child(shrub)


func _mesh_part(mesh: Mesh, material: Material, at: Vector3) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.material_override = material
	part.position = at
	return part





func _build_harbor_district(rock_a: Material, rock_b: Material, metal: Material, accent: Material, rng: RandomNumberGenerator) -> void:
	# Shoreline scenery stays outside central command lanes. Decorative meshes only:
	# no collision bodies are added, so the existing touch and desktop pathing remains reliable.
	var water := _material(Color(0.025, 0.18, 0.24), 0.28, 0.28, Color(0.008, 0.045, 0.065))
	var quay := _material(Color(0.35, 0.39, 0.38), 0.18, 0.84)
	var safety := _material(Color(0.91, 0.58, 0.19), 0.20, 0.72, Color(0.13, 0.055, 0.012))
	var container_red := _material(Color(0.46, 0.18, 0.13), 0.42, 0.66)
	var container_blue := _material(Color(0.10, 0.29, 0.36), 0.48, 0.58)
	var container_olive := _material(Color(0.35, 0.38, 0.22), 0.36, 0.76)
	var container_light := _material(Color(0.62, 0.64, 0.57), 0.34, 0.70)
	var container_materials: Array[Material] = [container_red, container_blue, container_olive, container_light]
	for side_value in [-1.0, 1.0]:
		var side := float(side_value)
		var water_mesh := _box(Vector3(18.0, 0.16, 148.0), water, Vector3(side * 73.0, -0.16, 0.0))
		water_mesh.name = "Harbor_Water_Left" if side < 0.0 else "Harbor_Water_Right"
		var quay_mesh := _box(Vector3(10.0, 0.30, 148.0), quay, Vector3(side * 58.0, 0.02, 0.0))
		quay_mesh.name = "Harbor_Quay_Left" if side < 0.0 else "Harbor_Quay_Right"
		var edge := _box(Vector3(0.30, 0.12, 144.0), safety, Vector3(side * 52.75, 0.22, 0.0))
		edge.name = "Harbor_Safety_Line_%s" % ("L" if side < 0.0 else "R")
		for pier_index in range(4):
			var z := -43.0 + float(pier_index) * 28.5
			var pier := _box(Vector3(17.0, 0.28, 4.5), quay, Vector3(side * 67.0, 0.02, z))
			pier.name = "Harbor_Pier_%s_%02d" % ["L" if side < 0.0 else "R", pier_index]
			for pylon_index in range(3):
				var pylon_z := z - 1.6 + float(pylon_index) * 1.6
				_cylinder(0.26, 1.55, metal, Vector3(side * 73.5, -0.18, pylon_z))
		for row_index in range(6):
			var z := -46.0 + float(row_index) * 18.0
			var x := side * (47.5 + float(row_index % 2) * 4.4)
			var body := _box(Vector3(4.5, 2.25, 5.8), container_materials[row_index % container_materials.size()], Vector3(x, 1.15, z))
			body.name = "Harbor_Cargo_%s_%02d" % ["L" if side < 0.0 else "R", row_index]
			for rib_index in range(5):
				var rib_z := z - 2.3 + float(rib_index) * 1.15
				_box(Vector3(4.56, 2.12, 0.075), metal, Vector3(x, 1.15, rib_z))
			_box(Vector3(4.58, 0.08, 0.12), accent, Vector3(x, 2.27, z))
		for crane_index in range(2):
			var crane_z := -27.0 + float(crane_index) * 54.0
			var crane_name := "Harbor_Crane_%s_%02d" % ["L" if side < 0.0 else "R", crane_index]
			var crane_x := side * 56.0
			var leg_a := _box(Vector3(0.82, 11.5, 0.82), metal, Vector3(crane_x - side * 2.0, 5.75, crane_z))
			leg_a.name = crane_name + "_LegA"
			var leg_b := _box(Vector3(0.82, 11.5, 0.82), metal, Vector3(crane_x + side * 2.0, 5.75, crane_z))
			leg_b.name = crane_name + "_LegB"
			var top_beam := _box(Vector3(5.2, 0.72, 1.05), accent, Vector3(crane_x, 11.5, crane_z))
			top_beam.name = crane_name + "_Top"
			var sea_boom := _box(Vector3(13.0, 0.48, 0.72), metal, Vector3(crane_x + side * 6.3, 10.85, crane_z))
			sea_boom.name = crane_name + "_Boom"
			var hoist := _box(Vector3(0.16, 4.9, 0.16), safety, Vector3(crane_x + side * 8.5, 8.2, crane_z))
			hoist.name = crane_name + "_Hoist"
			var hook := _box(Vector3(0.70, 0.20, 0.42), accent, Vector3(crane_x + side * 8.5, 5.62, crane_z))
			hook.name = crane_name + "_Hook"

	# A moored cargo carrier anchors the far edge and gives the port a recognisable skyline.
	var hull := _box(Vector3(12.5, 2.4, 25.0), metal, Vector3(0.0, 0.42, 75.0))
	hull.name = "Harbor_Cargo_Vessel_Hull"
	var deck := _box(Vector3(10.8, 0.52, 22.0), quay, Vector3(0.0, 1.82, 75.0))
	deck.name = "Harbor_Cargo_Vessel_Deck"
	for stack_index in range(4):
		var stack := _box(Vector3(8.8, 1.6, 3.4), container_materials[stack_index % container_materials.size()], Vector3(0.0, 2.88, 66.8 + float(stack_index) * 5.4))
		stack.name = "Harbor_Vessel_Container_%02d" % stack_index
	_box(Vector3(3.2, 3.4, 4.2), rock_b, Vector3(-2.8, 3.55, 66.5))
	for index in range(12):
		var bollard_side := -1.0 if index % 2 == 0 else 1.0
		var bollard_z := -52.0 + float(index / 2) * 18.0
		_cylinder(0.15, 0.70, safety, Vector3(bollard_side * 53.0, 0.46, bollard_z))
	for index in range(12):
		var beacon_z := -55.0 + float(index) * 10.0
		var beacon_side := -1.0 if index % 2 == 0 else 1.0
		var post := _box(Vector3(0.18, 3.2, 0.18), metal, Vector3(beacon_side * 61.0, 1.62, beacon_z))
		post.name = "Harbor_Light_Post_%02d" % index
		_box(Vector3(0.60, 0.18, 0.60), accent, Vector3(beacon_side * 61.0, 3.32, beacon_z))


func _build_greenbelt(rock_a: Material, rock_b: Material, metal: Material, accent: Material, rng: RandomNumberGenerator) -> void:
	# Six outer groves create a dense visual frame while leaving the central routes readable.
	var trunk_material := _material(Color(0.20, 0.15, 0.10), 0.0, 1.0)
	var leaf_dark := _material(Color(0.055, 0.19, 0.11), 0.0, 0.98)
	var leaf_light := _material(Color(0.16, 0.34, 0.17), 0.0, 0.96)
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.12
	trunk_mesh.bottom_radius = 0.23
	trunk_mesh.height = 3.0
	trunk_mesh.radial_segments = 7
	var canopy_mesh := SphereMesh.new()
	canopy_mesh.radius = 1.0
	canopy_mesh.height = 1.7
	canopy_mesh.radial_segments = 8
	canopy_mesh.rings = 5

	var trunk_transforms: Array[Transform3D] = []
	var dark_canopies: Array[Transform3D] = []
	var light_canopies: Array[Transform3D] = []
	var grove_centres := [
		Vector2(-49.0, -45.0), Vector2(49.0, -45.0),
		Vector2(-49.0, 45.0), Vector2(49.0, 45.0),
		Vector2(-58.0, 0.0), Vector2(58.0, 0.0)
	]
	for grove_index in range(grove_centres.size()):
		var centre: Vector2 = grove_centres[grove_index]
		for tree_index in range(12):
			var at := Vector3(
				centre.x + rng.randf_range(-5.4, 5.4),
				0.0,
				centre.y + rng.randf_range(-5.4, 5.4)
			)
			var tree_scale := rng.randf_range(0.92, 1.48)
			var yaw := rng.randf_range(-PI, PI)
			var tree_basis := Basis(Vector3.UP, yaw).scaled(Vector3.ONE * tree_scale)
			trunk_transforms.append(Transform3D(tree_basis, at + Vector3(0.0, 1.45 * tree_scale, 0.0)))
			for crown_index in range(3):
				var crown_offset := Vector3(
					rng.randf_range(-0.45, 0.45),
					(2.20 + float(crown_index) * 0.72) * tree_scale,
					rng.randf_range(-0.40, 0.40)
				)
				var crown_size := Vector3(1.32, 0.88, 1.22) * tree_scale
				var crown_transform := Transform3D(
					Basis(Vector3.UP, yaw).scaled(crown_size),
					at + crown_offset
				)
				if crown_index == 1:
					light_canopies.append(crown_transform)
				else:
					dark_canopies.append(crown_transform)

	_add_multimesh("Greenbelt_Trunks", trunk_mesh, trunk_material, trunk_transforms)
	_add_multimesh("Greenbelt_Dense_Canopy", canopy_mesh, leaf_dark, dark_canopies)
	_add_multimesh("Greenbelt_Canopy_Highlights", canopy_mesh, leaf_light, light_canopies)

	# A narrow river and two service bridges are scenery only and do not alter collision rules.
	var water := _material(Color(0.08, 0.25, 0.27), 0.08, 0.40, Color(0.015, 0.075, 0.08))
	var concrete := _material(Color(0.35, 0.38, 0.32), 0.08, 0.92)
	for index in range(6):
		var segment := _box(Vector3(7.5, 0.08, 16.0), water, Vector3(42.0 + float(index % 2) * 2.4, 0.025, -40.0 + float(index) * 16.0))
		segment.rotation.y = -0.12 if index % 2 == 0 else 0.18
	for bridge_z in [-17.0, 22.0]:
		var bridge := _box(Vector3(13.0, 0.48, 4.8), concrete, Vector3(43.0, 0.36, bridge_z))
		bridge.rotation.y = 0.06

	# Rock shelves and low shrubs add foreground scale without covering command routes.
	for index in range(18):
		var side := -1.0 if index % 2 == 0 else 1.0
		var at := Vector3(side * rng.randf_range(38.0, 62.0), 0.5, rng.randf_range(-58.0, 58.0))
		_rock(at, rng.randf_range(1.0, 2.8), rock_a if index % 3 == 0 else rock_b, rng)
	var shrub_mesh := SphereMesh.new()
	shrub_mesh.radius = 1.0
	shrub_mesh.height = 1.25
	shrub_mesh.radial_segments = 7
	shrub_mesh.rings = 4
	var shrub_transforms: Array[Transform3D] = []
	for index in range(108):
		var side := -1.0 if index % 2 == 0 else 1.0
		var at := Vector3(side * rng.randf_range(36.0, 63.0), 0.28, rng.randf_range(-60.0, 60.0))
		var shrub_scale := Vector3(rng.randf_range(0.55, 1.05), rng.randf_range(0.38, 0.72), rng.randf_range(0.62, 1.12))
		shrub_transforms.append(Transform3D(Basis(Vector3.UP, rng.randf_range(-PI, PI)).scaled(shrub_scale), at))
	_add_multimesh("Greenbelt_Understory", shrub_mesh, _material(Color(0.10, 0.25, 0.14), 0.0, 1.0), shrub_transforms)


func _add_multimesh(node_name: String, mesh: Mesh, material: Material, transforms: Array[Transform3D]) -> void:
	if transforms.is_empty():
		return
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = mesh
	multi.instance_count = transforms.size()
	for index in range(transforms.size()):
		multi.set_instance_transform(index, transforms[index])
	var instance := MultiMeshInstance3D.new()
	instance.name = node_name
	instance.multimesh = multi
	instance.material_override = material
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(instance)

func _build_relay_outskirts(rock_a: Material, rock_b: Material, metal: Material, accent: Material, rng: RandomNumberGenerator) -> void:
	for i in range(14):
		var side := -1.0 if i % 2 == 0 else 1.0
		var at := Vector3(side * rng.randf_range(48.0, 59.0), 0.08, rng.randf_range(-57.0, 57.0))
		_box(Vector3(rng.randf_range(1.0, 2.6), 0.16, rng.randf_range(1.2, 3.2)), rock_b, at).rotation.y = rng.randf_range(-0.4, 0.4)
		if i % 3 == 0:
			_box(Vector3(0.18, 3.6, 0.18), metal, at + Vector3(0.7, 1.8, 0.3))
			_box(Vector3(1.45, 0.10, 0.16), accent, at + Vector3(0.7, 3.2, 0.3))
	for i in range(10):
		var side := -1.0 if i % 2 == 0 else 1.0
		_rock(Vector3(side * rng.randf_range(35.0, 57.0), 0.55, rng.randf_range(-57.0, 57.0)), rng.randf_range(1.0, 2.7), rock_a, rng)

func _build_frostline(rock_a: Material, rock_b: Material, metal: Material, ice: Material, rng: RandomNumberGenerator) -> void:
	for i in range(18):
		var side := -1.0 if i % 2 == 0 else 1.0
		var x := side * rng.randf_range(31.0, 57.0)
		var z := rng.randf_range(-58.0, 58.0)
		var shard := _rock(Vector3(x, 1.1, z), rng.randf_range(1.7, 3.8), rock_b if i % 3 == 0 else rock_a, rng)
		shard.scale.y *= 1.6
		if i % 4 == 0:
			_box(Vector3(3.8, 0.18, 1.3), ice, Vector3(x - side * 2.1, 0.10, z + 2.4)).rotation.y = 0.2 * side
	for i in range(6):
		var z := -40.0 + float(i) * 16.0
		_box(Vector3(0.22, 2.6, 0.22), metal, Vector3(-56.0, 1.3, z))
		_box(Vector3(0.22, 2.6, 0.22), metal, Vector3(56.0, 1.3, z))

func _build_redstone(rock_a: Material, rock_b: Material, metal: Material, amber: Material, rng: RandomNumberGenerator) -> void:
	for i in range(12):
		var side := -1.0 if i % 2 == 0 else 1.0
		var x := side * rng.randf_range(32.0, 57.0)
		var z := rng.randf_range(-58.0, 58.0)
		var mesa := _rock(Vector3(x, rng.randf_range(1.1, 2.2), z), rng.randf_range(3.2, 5.0), rock_b if i % 2 == 0 else rock_a, rng)
		mesa.scale.y *= 0.68
		_box(Vector3(rng.randf_range(2.5, 5.0), 0.18, rng.randf_range(1.5, 3.5)), rock_b, Vector3(x - side * 3.2, 0.10, z + 2.4))
	for i in range(8):
		var z := -38.0 + float(i) * 11.0
		_box(Vector3(0.16, 2.0, 0.16), metal, Vector3(-55.0, 1.0, z))
		_box(Vector3(0.16, 2.0, 0.16), metal, Vector3(55.0, 1.0, z))

func _material(color: Color, metallic: float, roughness: float, glow: Color = Color.BLACK) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = roughness
	if glow != Color.BLACK:
		material.emission_enabled = true
		material.emission = glow
	return material

func _box(size: Vector3, material: Material, at: Vector3) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	node.mesh = mesh
	node.material_override = material
	node.position = at
	add_child(node)
	return node

func _cylinder(radius: float, height: float, material: Material, at: Vector3) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 12
	node.mesh = mesh
	node.material_override = material
	node.position = at
	add_child(node)
	return node

func _rock(at: Vector3, height: float, material: Material, rng: RandomNumberGenerator) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 1.0
	mesh.height = 1.7
	mesh.radial_segments = 7
	mesh.rings = 4
	node.mesh = mesh
	node.material_override = material
	node.position = at
	node.scale = Vector3(height * rng.randf_range(0.75, 1.35), height * rng.randf_range(0.55, 1.0), height * rng.randf_range(0.80, 1.45))
	node.rotation = Vector3(rng.randf_range(-0.16, 0.16), rng.randf_range(-PI, PI), rng.randf_range(-0.12, 0.12))
	add_child(node)
	return node
