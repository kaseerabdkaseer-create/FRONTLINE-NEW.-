extends Node3D

const MAP_LIMIT := 48.0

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

	# Extended map shoulders frame the playable plateau and add distant scale.
	for side_value in [-1.0, 1.0]:
		var side: float = float(side_value)
		for i in range(7):
			var z: float = -43.0 + float(i) * 14.0
			var x: float = side * rng.randf_range(40.0, 45.0)
			_rock(Vector3(x, rng.randf_range(0.8, 1.8), z), rng.randf_range(3.0, 5.2), rock_a if i % 2 == 0 else rock_b, rng)
		_box(Vector3(0.48, 0.46, 74.0), metal, Vector3(side * 39.0, 0.28, 0.0))
		for z in [-32.0, -16.0, 0.0, 16.0, 32.0]:
			_cylinder(0.28, 0.72, accent, Vector3(side * 38.7, 0.58, z))

	if map_id == "relay_plateau":
		_build_relay_outskirts(rock_a, rock_b, metal, accent, rng)
	elif map_id == "frostline":
		_build_frostline(rock_a, rock_b, metal, accent, rng)
	else:
		_build_redstone(rock_a, rock_b, metal, accent, rng)

func _build_relay_outskirts(rock_a: Material, rock_b: Material, metal: Material, accent: Material, rng: RandomNumberGenerator) -> void:
	for i in range(14):
		var side := -1.0 if i % 2 == 0 else 1.0
		var at := Vector3(side * rng.randf_range(31.0, 40.0), 0.08, rng.randf_range(-43.0, 43.0))
		_box(Vector3(rng.randf_range(1.0, 2.6), 0.16, rng.randf_range(1.2, 3.2)), rock_b, at).rotation.y = rng.randf_range(-0.4, 0.4)
		if i % 3 == 0:
			_box(Vector3(0.18, 3.6, 0.18), metal, at + Vector3(0.7, 1.8, 0.3))
			_box(Vector3(1.45, 0.10, 0.16), accent, at + Vector3(0.7, 3.2, 0.3))
	for i in range(10):
		var side := -1.0 if i % 2 == 0 else 1.0
		_rock(Vector3(side * rng.randf_range(35.0, 43.0), 0.55, rng.randf_range(-43.0, 43.0)), rng.randf_range(1.0, 2.7), rock_a, rng)

func _build_frostline(rock_a: Material, rock_b: Material, metal: Material, ice: Material, rng: RandomNumberGenerator) -> void:
	for i in range(18):
		var side := -1.0 if i % 2 == 0 else 1.0
		var x := side * rng.randf_range(31.0, 43.0)
		var z := rng.randf_range(-44.0, 44.0)
		var shard := _rock(Vector3(x, 1.1, z), rng.randf_range(1.7, 3.8), rock_b if i % 3 == 0 else rock_a, rng)
		shard.scale.y *= 1.6
		if i % 4 == 0:
			_box(Vector3(3.8, 0.18, 1.3), ice, Vector3(x - side * 2.1, 0.10, z + 2.4)).rotation.y = 0.2 * side
	for i in range(6):
		var z := -40.0 + float(i) * 16.0
		_box(Vector3(0.22, 2.6, 0.22), metal, Vector3(-40.0, 1.3, z))
		_box(Vector3(0.22, 2.6, 0.22), metal, Vector3(40.0, 1.3, z))

func _build_redstone(rock_a: Material, rock_b: Material, metal: Material, amber: Material, rng: RandomNumberGenerator) -> void:
	for i in range(12):
		var side := -1.0 if i % 2 == 0 else 1.0
		var x := side * rng.randf_range(32.0, 43.0)
		var z := rng.randf_range(-44.0, 44.0)
		var mesa := _rock(Vector3(x, rng.randf_range(1.1, 2.2), z), rng.randf_range(3.2, 5.0), rock_b if i % 2 == 0 else rock_a, rng)
		mesa.scale.y *= 0.68
		_box(Vector3(rng.randf_range(2.5, 5.0), 0.18, rng.randf_range(1.5, 3.5)), rock_b, Vector3(x - side * 3.2, 0.10, z + 2.4))
	for i in range(8):
		var z := -38.0 + float(i) * 11.0
		_box(Vector3(0.16, 2.0, 0.16), metal, Vector3(-39.0, 1.0, z))
		_box(Vector3(0.16, 2.0, 0.16), metal, Vector3(39.0, 1.0, z))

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
