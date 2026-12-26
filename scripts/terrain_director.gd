extends Node3D

# Lightweight, collision-free scenery. Keep decoration on the map shoulders so
# the central Relay lanes stay readable and fast on Android devices.
func generate() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 4202604
	var rock_dark := _material(Color(0.24, 0.27, 0.24), 0.0, 1.0)
	var rock_warm := _material(Color(0.40, 0.35, 0.27), 0.0, 1.0)
	var concrete := _material(Color(0.46, 0.47, 0.40), 0.08, 0.94)
	var metal := _material(Color(0.18, 0.25, 0.24), 0.52, 0.60)
	var rust := _material(Color(0.52, 0.33, 0.20), 0.32, 0.84)
	var hazard := _material(Color(0.80, 0.59, 0.25), 0.16, 0.75, Color(0.12, 0.065, 0.018))

	# Weathered shoulders and worn edge markings around the central service road.
	for side in [-1.0, 1.0]:
		_box(Vector3(0.42, 0.055, 92.0), concrete, Vector3(side * 2.15, 0.035, 0.0))
		for z in range(-56, 57, 8):
			_box(Vector3(0.12, 0.045, 3.2), hazard, Vector3(side * 1.86, 0.075, float(z)))
	for i in range(10):
		var z := -57.0 + float(i) * 9.2
		var patch := _box(Vector3(rng.randf_range(1.0, 2.4), 0.035, rng.randf_range(1.1, 2.8)), rock_dark, Vector3(rng.randf_range(-1.0, 1.0), 0.045, z))
		patch.rotation.y = rng.randf_range(-0.2, 0.2)

	# Broken concrete pads, drainage channels and service-yard aprons.
	for side in [-1.0, 1.0]:
		for z in [-24.0, -8.0, 10.0, 25.0]:
			var pad := _box(Vector3(rng.randf_range(3.0, 5.2), 0.13, rng.randf_range(2.4, 4.4)), concrete, Vector3(side * rng.randf_range(23.0, 27.0), 0.02, z))
			pad.rotation.y = rng.randf_range(-0.12, 0.12)
		_box(Vector3(0.28, 0.22, 57.0), metal, Vector3(side * 34.0, 0.10, 0.0))
		for z in [-26.0, -13.0, 0.0, 13.0, 26.0]:
			_cylinder(0.24, 0.60, rust, Vector3(side * 33.65, 0.36, z))

	# Low-poly rock field and eroded berms along both outer shoulders.
	for i in range(58):
		var side := -1.0 if i % 2 == 0 else 1.0
		var x := side * rng.randf_range(42.0, 59.0)
		var z := rng.randf_range(-58.0, 58.0)
		var size := rng.randf_range(0.36, 1.55)
		_rock(Vector3(x, size * 0.34, z), size, rock_dark if i % 3 == 0 else rock_warm, rng)
	for i in range(22):
		var side := -1.0 if i % 2 == 0 else 1.0
		var x := side * rng.randf_range(41.0, 55.0)
		var z := -58.0 if i < 11 else 58.0
		var size := rng.randf_range(1.2, 2.8)
		_rock(Vector3(x, size * 0.22, z + rng.randf_range(-2.2, 2.2)), size, rock_dark, rng)

	# Rusted fragments, cable spools and abandoned supply crates.
	for i in range(22):
		var side := -1.0 if i % 2 == 0 else 1.0
		var at := Vector3(side * rng.randf_range(24.0, 38.0), 0.18, rng.randf_range(-42.0, 42.0))
		var scrap := _box(Vector3(rng.randf_range(0.35, 1.45), rng.randf_range(0.12, 0.34), rng.randf_range(0.3, 1.2)), rust if i % 2 == 0 else metal, at)
		scrap.rotation.y = rng.randf_range(-PI, PI)
		if i % 4 == 0:
			_cylinder(rng.randf_range(0.24, 0.48), 0.58, metal, at + Vector3(0.8, 0.28, 0.15))
		if i % 5 == 0:
			var crate := _box(Vector3(1.0, 0.82, 0.92), concrete, at + Vector3(-0.85, 0.42, -0.45))
			crate.rotation.y = rng.randf_range(-0.3, 0.3)

	# Distant shoulders add scale and visual landmarks without blocking central navigation lanes.
	for index in range(34):
		var side := -1.0 if index % 2 == 0 else 1.0
		var x := side * rng.randf_range(60.0, 84.0)
		var z := rng.randf_range(-82.0, 82.0)
		var size := rng.randf_range(0.48, 2.15)
		_rock(Vector3(x, size * 0.24, z), size, rock_dark if index % 3 == 0 else rock_warm, rng)
	for index in range(18):
		var side := -1.0 if index % 2 == 0 else 1.0
		var x := side * rng.randf_range(48.0, 70.0)
		var z := rng.randf_range(-76.0, 76.0)
		var gravel := _box(Vector3(rng.randf_range(1.0, 2.8), 0.035, rng.randf_range(1.0, 3.1)), concrete, Vector3(x, 0.025, z))
		gravel.rotation.y = rng.randf_range(-0.45, 0.45)

	_build_surface_microdetail(rng)

	# A handful of snapped pylons and broken barriers strengthen the industrial silhouette.
	for side in [-1.0, 1.0]:
		for i in range(4):
			var z := -25.0 + float(i) * 16.0
			_box(Vector3(0.22, 2.8, 0.22), metal, Vector3(side * 58.0, 1.4, z))
			_box(Vector3(1.2, 0.18, 0.18), hazard, Vector3(side * 58.0, 2.3, z))
			_box(Vector3(2.8, 0.28, 0.48), concrete, Vector3(side * 37.0, 0.24, z + 2.7)).rotation.y = side * 0.20


func _build_surface_microdetail(rng: RandomNumberGenerator) -> void:
	var chip_material := _material(Color(0.29, 0.32, 0.27), 0.02, 0.98)
	var scuff_material := _material(Color(0.20, 0.25, 0.22), 0.0, 1.0)
	var chips: Array[Transform3D] = []
	var scuffs: Array[Transform3D] = []
	for index in range(150):
		var side := -1.0 if index % 2 == 0 else 1.0
		var size := rng.randf_range(0.12, 0.46)
		var at := Vector3(side * rng.randf_range(25.0, 65.0), 0.065, rng.randf_range(-82.0, 82.0))
		var basis := Basis(Vector3.UP, rng.randf_range(-PI, PI)).scaled(Vector3(size, size * rng.randf_range(0.18, 0.38), size * rng.randf_range(1.0, 2.4)))
		chips.append(Transform3D(basis, at))
	for index in range(46):
		var side := -1.0 if index % 2 == 0 else 1.0
		var at := Vector3(side * rng.randf_range(3.0, 12.0), 0.022, rng.randf_range(-58.0, 58.0))
		var length := rng.randf_range(1.4, 4.2)
		var width := rng.randf_range(0.07, 0.20)
		var basis := Basis(Vector3.UP, rng.randf_range(-0.12, 0.12)).scaled(Vector3(width, 0.018, length))
		scuffs.append(Transform3D(basis, at))
	var chip_mesh := SphereMesh.new()
	chip_mesh.radius = 1.0
	chip_mesh.height = 1.35
	chip_mesh.radial_segments = 7
	chip_mesh.rings = 4
	_add_multimesh_batch("WeatheredStoneChipBatch", chip_mesh, chip_material, chips)
	var scuff_mesh := BoxMesh.new()
	scuff_mesh.size = Vector3.ONE
	_add_multimesh_batch("RoadWearScuffBatch", scuff_mesh, scuff_material, scuffs)


func _add_multimesh_batch(batch_name: String, mesh: Mesh, material: Material, transforms: Array[Transform3D]) -> void:
	if transforms.is_empty():
		return
	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = mesh
	multimesh.instance_count = transforms.size()
	for index in range(transforms.size()):
		multimesh.set_instance_transform(index, transforms[index])
	var instance := MultiMeshInstance3D.new()
	instance.name = batch_name
	instance.multimesh = multimesh
	instance.material_override = material
	# These tiny surface marks add texture, not useful cast shadows.
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(instance)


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
	mesh.radial_segments = 10
	node.mesh = mesh
	node.material_override = material
	node.position = at
	add_child(node)
	return node


func _rock(at: Vector3, size: float, material: Material, rng: RandomNumberGenerator) -> void:
	var node := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 1.0
	mesh.height = 1.7
	mesh.radial_segments = 7
	mesh.rings = 4
	node.mesh = mesh
	node.material_override = material
	node.position = at
	node.scale = Vector3(size * rng.randf_range(0.72, 1.25), size * rng.randf_range(0.36, 0.72), size * rng.randf_range(0.72, 1.35))
	node.rotation = Vector3(rng.randf_range(-0.25, 0.25), rng.randf_range(-PI, PI), rng.randf_range(-0.18, 0.18))
	if size < 2.0:
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
