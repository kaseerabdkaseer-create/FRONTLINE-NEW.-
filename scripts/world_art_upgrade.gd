extends Node3D

# Original static industrial landmarks; all decoration stays on the map shoulders.
func generate() -> void:
	var steel := _material(Color(0.10, 0.15, 0.17), 0.72, 0.43)
	var hull := _material(Color(0.31, 0.38, 0.38), 0.46, 0.62)
	var concrete := _material(Color(0.25, 0.29, 0.28), 0.08, 0.94)
	var glass := _material(Color(0.12, 0.36, 0.40), 0.42, 0.24, Color(0.025, 0.12, 0.15))
	var amber := _material(Color(0.78, 0.53, 0.20), 0.22, 0.66, Color(0.12, 0.055, 0.01))
	var pale := _material(Color(0.48, 0.57, 0.54), 0.28, 0.52)

	_build_substation(Vector3(-31.0, 0.0, -11.5), steel, hull, concrete, glass, amber, pale, "GRID NODE 04")
	_build_substation(Vector3(31.0, 0.0, 11.5), steel, hull, concrete, glass, amber, pale, "GRID NODE 09")
	_build_storage_yard(Vector3(-31.0, 0.0, 22.0), steel, hull, concrete, glass, amber)
	_build_storage_yard(Vector3(31.0, 0.0, -22.0), steel, hull, concrete, glass, amber)


func _build_substation(at: Vector3, steel: Material, hull: Material, concrete: Material, glass: Material, amber: Material, pale: Material, sign_text: String) -> void:
	var site := Node3D.new()
	site.name = sign_text.replace(" ", "_")
	site.position = at
	add_child(site)

	_box(site, Vector3(7.6, 0.28, 5.8), concrete, Vector3(0.0, 0.15, 0.0))
	_box(site, Vector3(3.75, 2.25, 2.65), hull, Vector3(0.0, 1.34, -0.25))
	_box(site, Vector3(4.05, 0.24, 2.95), steel, Vector3(0.0, 2.58, -0.25))
	_box(site, Vector3(2.4, 1.10, 0.12), glass, Vector3(0.0, 1.48, 1.10))
	_box(site, Vector3(2.7, 0.12, 0.20), amber, Vector3(0.0, 0.45, 1.10))
	for side in [-1.0, 1.0]:
		_box(site, Vector3(0.22, 2.5, 0.22), steel, Vector3(side * 2.15, 1.4, -0.35))
		_box(site, Vector3(1.25, 1.15, 1.25), steel, Vector3(side * 2.45, 0.87, 0.85))
		_cylinder(site, 0.52, 1.8, hull, Vector3(side * 2.55, 1.12, -1.7), 0.42)
		_torus(site, 0.56, 0.48, amber, Vector3(side * 2.55, 1.75, -1.7))
		for fin in range(4):
			_box(site, Vector3(0.07, 0.78, 0.72), pale, Vector3(side * (2.12 + float(fin) * 0.18), 1.02, -0.55 + float(fin) * 0.20))
	_box(site, Vector3(0.20, 0.20, 3.0), amber, Vector3(-3.55, 0.46, 0.2))
	_box(site, Vector3(0.20, 0.20, 3.0), amber, Vector3(3.55, 0.46, 0.2))
	_cylinder(site, 0.12, 3.8, steel, Vector3(-3.1, 0.72, -1.4)).rotation.x = PI / 2.0
	_cylinder(site, 0.12, 3.8, steel, Vector3(3.1, 0.72, -1.4)).rotation.x = PI / 2.0
	var mast := Node3D.new()
	mast.position = Vector3(0.0, 0.0, -2.35)
	site.add_child(mast)
	_cylinder(mast, 0.10, 2.5, steel, Vector3(0.0, 1.35, 0.0), 0.08)
	_box(mast, Vector3(1.25, 0.10, 0.12), amber, Vector3(0.0, 2.25, 0.0))
	_sphere(mast, 0.20, glass, Vector3(0.0, 2.62, 0.0))
	_label(site, sign_text, Vector3(0.0, 3.1, 2.05), pale)


func _build_storage_yard(at: Vector3, steel: Material, hull: Material, concrete: Material, glass: Material, amber: Material) -> void:
	var yard := Node3D.new()
	yard.name = "Storage_Yard"
	yard.position = at
	add_child(yard)
	_box(yard, Vector3(8.2, 0.22, 5.8), concrete, Vector3.ZERO)
	for index in range(3):
		var x := -2.55 + float(index) * 2.55
		_cylinder(yard, 0.88, 2.9, hull, Vector3(x, 1.65, -0.15), 0.82)
		_cylinder(yard, 0.84, 0.16, steel, Vector3(x, 3.13, -0.15))
		_torus(yard, 0.92, 0.82, amber, Vector3(x, 2.62, -0.15))
		_cylinder(yard, 0.18, 0.50, glass, Vector3(x, 3.42, -0.15), 0.12)
		_box(yard, Vector3(1.48, 0.12, 0.10), amber, Vector3(x, 0.58, 1.43))
	_box(yard, Vector3(0.20, 0.25, 5.2), steel, Vector3(-3.8, 0.52, 0.0))
	_box(yard, Vector3(0.20, 0.25, 5.2), steel, Vector3(3.8, 0.52, 0.0))
	_cylinder(yard, 0.11, 6.4, steel, Vector3(-3.1, 0.90, 1.7)).rotation.x = PI / 2.0
	_cylinder(yard, 0.11, 6.4, steel, Vector3(3.1, 0.90, 1.7)).rotation.x = PI / 2.0
	_box(yard, Vector3(1.5, 0.18, 0.22), glass, Vector3(0.0, 3.65, -0.15))
	_label(yard, "SUPPLY RESERVE", Vector3(0.0, 4.05, 2.20), amber)


func _material(color: Color, metallic: float, roughness: float, glow: Color = Color.BLACK) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = roughness
	if glow != Color.BLACK:
		material.emission_enabled = true
		material.emission = glow
	return material


func _box(parent: Node3D, size: Vector3, material: Material, at: Vector3) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	part.mesh = mesh
	part.material_override = material
	part.position = at
	parent.add_child(part)
	return part


func _cylinder(parent: Node3D, radius: float, height: float, material: Material, at: Vector3, top_radius: float = -1.0) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.bottom_radius = radius
	mesh.top_radius = radius if top_radius < 0.0 else top_radius
	mesh.height = height
	mesh.radial_segments = 16
	part.mesh = mesh
	part.material_override = material
	part.position = at
	parent.add_child(part)
	return part


func _torus(parent: Node3D, outer_radius: float, inner_radius: float, material: Material, at: Vector3) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	var mesh := TorusMesh.new()
	mesh.outer_radius = outer_radius
	mesh.inner_radius = inner_radius
	mesh.rings = 24
	mesh.ring_segments = 8
	part.mesh = mesh
	part.material_override = material
	part.position = at
	parent.add_child(part)
	return part


func _sphere(parent: Node3D, radius: float, material: Material, at: Vector3) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 12
	mesh.rings = 6
	part.mesh = mesh
	part.material_override = material
	part.position = at
	parent.add_child(part)
	return part


func _label(parent: Node3D, value: String, at: Vector3, material: Material) -> void:
	var label := Label3D.new()
	label.text = value
	label.position = at
	label.font_size = 22
	label.pixel_size = 0.008
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.modulate = Color(0.80, 0.90, 0.86)
	parent.add_child(label)
