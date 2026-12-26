extends Node3D

# Original static industrial landmarks; geometry is shared and details do not cast mobile-expensive shadows.
var _mesh_cache: Dictionary = {}


func generate() -> void:
	var steel := _material(Color(0.19, 0.25, 0.24), 0.66, 0.48)
	var hull := _material(Color(0.40, 0.45, 0.41), 0.38, 0.66)
	var concrete := _material(Color(0.43, 0.45, 0.39), 0.06, 0.94)
	var glass := _material(Color(0.15, 0.41, 0.42), 0.38, 0.28, Color(0.025, 0.12, 0.13))
	var amber := _material(Color(0.86, 0.62, 0.27), 0.18, 0.68, Color(0.12, 0.065, 0.018))
	var pale := _material(Color(0.64, 0.69, 0.59), 0.22, 0.58)

	_build_substation(Vector3(-31.0, 0.0, -11.5), steel, hull, concrete, glass, amber, pale, "GRID NODE 04")
	_build_substation(Vector3(31.0, 0.0, 11.5), steel, hull, concrete, glass, amber, pale, "GRID NODE 09")
	_build_storage_yard(Vector3(-31.0, 0.0, 22.0), steel, hull, concrete, glass, amber)
	_build_storage_yard(Vector3(31.0, 0.0, -22.0), steel, hull, concrete, glass, amber)
	_build_cooling_exchange(Vector3(-142.0, 0.0, -94.0), steel, hull, concrete, glass, amber, pale)
	_build_signal_spire(Vector3(142.0, 0.0, 94.0), steel, hull, concrete, glass, amber, pale)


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


func _build_cooling_exchange(at: Vector3, steel: Material, hull: Material, concrete: Material, glass: Material, amber: Material, pale: Material) -> void:
	var hall := Node3D.new()
	hall.name = "Monumental_Cooling_Exchange"
	hall.position = at
	add_child(hall)
	_box(hall, Vector3(19.0, 0.34, 13.0), concrete, Vector3(0.0, 0.18, 0.0))
	_box(hall, Vector3(9.4, 4.8, 7.0), hull, Vector3(0.0, 2.72, 0.0))
	_box(hall, Vector3(10.2, 0.42, 7.8), steel, Vector3(0.0, 5.32, 0.0))
	_box(hall, Vector3(8.7, 0.16, 0.12), amber, Vector3(0.0, 4.78, 3.58))
	for window_index in range(5):
		var window_x := -3.55 + float(window_index) * 1.78
		_box(hall, Vector3(1.05, 0.88, 0.10), glass, Vector3(window_x, 3.25, 3.56))
		_box(hall, Vector3(1.12, 0.08, 0.16), pale, Vector3(window_x, 3.76, 3.60))
	for side in [-1.0, 1.0]:
		var tower_x: float = float(side) * 6.2
		_cylinder(hall, 1.95, 6.6, hull, Vector3(tower_x, 3.45, -0.45), 1.55)
		_cylinder(hall, 1.62, 0.20, steel, Vector3(tower_x, 6.82, -0.45))
		_torus(hall, 2.02, 1.88, amber, Vector3(tower_x, 1.22, -0.45))
		_torus(hall, 1.75, 1.62, pale, Vector3(tower_x, 5.70, -0.45))
		for rib_index in range(6):
			var angle := TAU * float(rib_index) / 6.0
			var rib := _box(hall, Vector3(0.14, 4.6, 0.24), pale, Vector3(tower_x + cos(angle) * 1.72, 3.35, -0.45 + sin(angle) * 1.72))
			rib.rotation.y = -angle
		var cap := _sphere(hall, 0.22, glass, Vector3(tower_x, 7.08, -0.45))
		cap.scale = Vector3(1.0, 0.60, 1.0)
	for pipe_index in range(3):
		var pipe := _cylinder(hall, 0.18 + float(pipe_index) * 0.035, 13.0, steel, Vector3(0.0, 1.10 + float(pipe_index) * 0.62, -3.35))
		pipe.rotation.z = PI / 2.0
		_box(hall, Vector3(0.16, 0.16, 13.0), amber, Vector3(0.0, 0.77 + float(pipe_index) * 0.62, -3.35))
	_box(hall, Vector3(14.5, 0.16, 0.28), amber, Vector3(0.0, 0.45, 6.2))
	_label(hall, "THERMAL EXCHANGE", Vector3(0.0, 5.15, 4.10), pale)
	_reduce_detail_shadows(hall)


func _build_signal_spire(at: Vector3, steel: Material, hull: Material, concrete: Material, glass: Material, amber: Material, pale: Material) -> void:
	var spire := Node3D.new()
	spire.name = "Terraced_Signal_Spire"
	spire.position = at
	add_child(spire)
	_box(spire, Vector3(13.0, 0.34, 13.0), concrete, Vector3(0.0, 0.18, 0.0))
	_box(spire, Vector3(7.5, 0.34, 7.5), steel, Vector3(0.0, 0.52, 0.0))
	_box(spire, Vector3(3.0, 8.5, 3.0), hull, Vector3(0.0, 4.85, 0.0))
	for side in [-1.0, 1.0]:
		for axis in [-1.0, 1.0]:
			var leg := _box(spire, Vector3(0.48, 8.8, 0.48), steel, Vector3(side * 3.35, 4.75, axis * 3.35))
			leg.rotation.z = side * -0.11
			_box(spire, Vector3(0.85, 0.28, 0.85), amber, Vector3(side * 3.35, 0.48, axis * 3.35))
	for height in [2.4, 4.6, 6.8]:
		_box(spire, Vector3(7.1, 0.20, 0.24), pale, Vector3(0.0, height, 0.0))
		_box(spire, Vector3(0.24, 0.20, 7.1), pale, Vector3(0.0, height, 0.0))
	_torus(spire, 3.05, 2.78, amber, Vector3(0.0, 8.05, 0.0))
	_torus(spire, 2.18, 1.98, glass, Vector3(0.0, 9.05, 0.0))
	_box(spire, Vector3(5.2, 0.42, 5.2), hull, Vector3(0.0, 8.55, 0.0))
	_sphere(spire, 1.22, glass, Vector3(0.0, 9.45, 0.0))
	_cylinder(spire, 0.12, 3.5, amber, Vector3(0.0, 11.65, 0.0), 0.055)
	for fin_index in range(8):
		var angle := TAU * float(fin_index) / 8.0
		var beacon := _sphere(spire, 0.12, amber, Vector3(cos(angle) * 2.25, 8.96, sin(angle) * 2.25))
		beacon.scale = Vector3(1.1, 1.1, 1.1)
	_label(spire, "FIELD NETWORK", Vector3(0.0, 7.45, 3.82), pale)
	_reduce_detail_shadows(spire)


func _reduce_detail_shadows(parent: Node3D) -> void:
	for child in parent.get_children():
		if child is GeometryInstance3D:
			(child as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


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
	var key := "box|%.3f|%.3f|%.3f" % [size.x, size.y, size.z]
	var mesh := _mesh_cache.get(key) as BoxMesh
	if mesh == null:
		mesh = BoxMesh.new()
		mesh.size = size
		_mesh_cache[key] = mesh
	part.mesh = mesh
	part.material_override = material
	part.position = at
	parent.add_child(part)
	return part


func _cylinder(parent: Node3D, radius: float, height: float, material: Material, at: Vector3, top_radius: float = -1.0) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	var resolved_top := radius if top_radius < 0.0 else top_radius
	var key := "cyl|%.3f|%.3f|%.3f" % [radius, resolved_top, height]
	var mesh := _mesh_cache.get(key) as CylinderMesh
	if mesh == null:
		mesh = CylinderMesh.new()
		mesh.bottom_radius = radius
		mesh.top_radius = resolved_top
		mesh.height = height
		mesh.radial_segments = 16
		_mesh_cache[key] = mesh
	part.mesh = mesh
	part.material_override = material
	part.position = at
	parent.add_child(part)
	return part


func _torus(parent: Node3D, outer_radius: float, inner_radius: float, material: Material, at: Vector3) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	var key := "torus|%.3f|%.3f" % [outer_radius, inner_radius]
	var mesh := _mesh_cache.get(key) as TorusMesh
	if mesh == null:
		mesh = TorusMesh.new()
		mesh.outer_radius = outer_radius
		mesh.inner_radius = inner_radius
		mesh.rings = 24
		mesh.ring_segments = 8
		_mesh_cache[key] = mesh
	part.mesh = mesh
	part.material_override = material
	part.position = at
	parent.add_child(part)
	return part


func _sphere(parent: Node3D, radius: float, material: Material, at: Vector3) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	var key := "sphere|%.3f" % radius
	var mesh := _mesh_cache.get(key) as SphereMesh
	if mesh == null:
		mesh = SphereMesh.new()
		mesh.radius = radius
		mesh.height = radius * 2.0
		mesh.radial_segments = 12
		mesh.rings = 6
		_mesh_cache[key] = mesh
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
