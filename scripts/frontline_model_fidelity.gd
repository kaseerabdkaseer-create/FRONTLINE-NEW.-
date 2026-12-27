extends RefCounted

# Expanded fictional hard-surface model kits. Repeated wheel hardware is batched for mobile.
var _mesh_cache: Dictionary = {}
var _material_cache: Dictionary = {}

func dress_tracked_vehicle(parent: Node3D, kind: String, hull: Material, dark: Material, accent: Material, sensor: Material) -> void:
	var root := Node3D.new()
	root.name = "SurfaceFidelity_TrackAndDeck"
	parent.add_child(root)
	var plate := _material(Color(0.24, 0.30, 0.31), 0.42, 0.72)
	var edge := _material(Color(0.075, 0.105, 0.12), 0.52, 0.68)
	var rubber := _material(Color(0.055, 0.075, 0.08), 0.0, 0.94)
	var warm := _material(Color(0.56, 0.42, 0.22), 0.24, 0.76)
	_box(root, Vector3(0.94, 0.075, 0.68), plate, Vector3(-0.48, 1.19, -0.48), "DeckPlate_Left")
	_box(root, Vector3(0.94, 0.075, 0.68), plate, Vector3(0.48, 1.19, -0.48), "DeckPlate_Right")
	_box(root, Vector3(0.22, 0.09, 1.92), edge, Vector3(0.0, 1.20, -0.10), "DeckServiceSpine")
	_box(root, Vector3(0.66, 0.065, 0.44), dark, Vector3(0.0, 1.25, -1.30), "RearServiceAccess")
	for i in range(6):
		_box(root, Vector3(0.50, 0.045, 0.055), edge, Vector3(0.0, 1.30, -1.48 + float(i) * 0.12), "EngineVent_%02d" % i)
	for side in [-1.0, 1.0]:
		_box(root, Vector3(0.16, 0.14, 1.84), edge, Vector3(side * 0.94, 1.19, -0.10), "DeckRail_%s" % ("L" if side < 0.0 else "R"))
		_box(root, Vector3(0.44, 0.34, 0.62), hull, Vector3(side * 0.79, 0.82, -1.00), "UtilityStowage_%s" % ("L" if side < 0.0 else "R"))
		_box(root, Vector3(0.10, 0.07, 0.50), warm, Vector3(side * 0.79, 1.01, -1.00), "StowageLatch_%s" % ("L" if side < 0.0 else "R"))
		_box(root, Vector3(0.10, 0.10, 0.56), accent, Vector3(side * 1.43, 0.77, -0.88), "TrackSideMarker_%s" % ("L" if side < 0.0 else "R"))
		_cylinder(root, 0.10, 0.18, rubber, Vector3(side * 0.90, 0.52, -1.91), Vector3(PI / 2.0, 0.0, 0.0), "TowSocket_%s" % ("L" if side < 0.0 else "R"))
	var rings: Array[Vector3] = []
	var hubs: Array[Vector3] = []
	var bolts: Array[Vector3] = []
	var is_strider := kind == "strider"
	var wheel_count := 4 if is_strider else 5
	for side in [-1.0, 1.0]:
		for wheel_index in range(wheel_count):
			var z := (-0.90 + float(wheel_index) * 0.60) if is_strider else (-1.18 + float(wheel_index) * 0.58)
			var wheel_x := 1.235 if is_strider else 1.405
			var wheel_y := 0.42 if is_strider else 0.48
			rings.append(Vector3(side * wheel_x, wheel_y, z))
			hubs.append(Vector3(side * (wheel_x + 0.03), wheel_y, z))
			for bolt in range(4):
				var angle := TAU * float(bolt) / 4.0
				var bolt_x := wheel_x + (0.065 if is_strider else 0.065)
				bolts.append(Vector3(side * (bolt_x + 0.03), wheel_y + cos(angle) * (0.16 if is_strider else 0.205), z + sin(angle) * (0.16 if is_strider else 0.205)))
	var track_pin_heads: Array[Vector3] = []
	for side in [-1.0, 1.0]:
		var pin_count := 12 if is_strider else 14
		for pin_index in range(pin_count):
			var pin_z := (-1.24 + float(pin_index) * 0.225) if is_strider else (-1.52 + float(pin_index) * 0.235)
			track_pin_heads.append(Vector3(side * (1.245 if is_strider else 1.455), 0.42 if is_strider else 0.48, pin_z))
	_add_sphere_batch(root, "TrackLinkPinHeads", track_pin_heads, Vector3(0.035, 0.035, 0.035), warm)
	_add_torus_batch(root, "WheelRim_Rings", rings, 0.265, 0.035, sensor)
	_add_sphere_batch(root, "WheelHub_Caps", hubs, Vector3(0.10, 0.16, 0.16), plate)
	_add_sphere_batch(root, "WheelHub_Fasteners", bolts, Vector3(0.045, 0.045, 0.045), warm)
	if kind == "bulwark":
		_box(root, Vector3(1.92, 0.20, 0.72), plate, Vector3(0.0, 1.16, -0.72), "Bulwark_ReinforcedDeck")
		_box(root, Vector3(0.20, 0.18, 0.92), accent, Vector3(-1.22, 1.04, 0.0), "Bulwark_SideSignal_L")
		_box(root, Vector3(0.20, 0.18, 0.92), accent, Vector3(1.22, 1.04, 0.0), "Bulwark_SideSignal_R")
	elif kind == "skyguard":
		_box(root, Vector3(0.86, 0.10, 0.46), plate, Vector3(0.0, 1.16, -0.94), "Skyguard_RadarBase")
		_cylinder(root, 0.12, 0.36, sensor, Vector3(0.0, 1.39, -0.94), Vector3.ZERO, "Skyguard_SensorMast")
	elif kind == "strider":
		_box(root, Vector3(0.54, 0.08, 0.48), plate, Vector3(0.0, 1.10, -0.72), "Strider_ReconDeck")
		_box(root, Vector3(0.14, 0.32, 0.14), edge, Vector3(0.0, 1.29, -0.72), "Strider_SensorMast")
		_sphere(root, 0.16, sensor, Vector3(0.0, 1.48, -0.72), Vector3(1.0, 0.6, 1.0), "Strider_ReconOptic")
	else:
		_box(root, Vector3(0.78, 0.09, 0.46), plate, Vector3(0.0, 1.18, -0.94), "Vanguard_DeckServicePanel")


func dress_tracked_turret(turret: Node3D, kind: String, hull: Material, dark: Material, accent: Material, sensor: Material) -> void:
	var root := Node3D.new()
	root.name = "SurfaceFidelity_Turret"
	turret.add_child(root)
	var plate := _material(Color(0.26, 0.32, 0.33), 0.44, 0.68)
	var edge := _material(Color(0.065, 0.095, 0.11), 0.50, 0.72)
	_box(root, Vector3(0.68, 0.075, 0.48), dark, Vector3(-0.38, 0.78, -0.38), "Turret_HatchRecess")
	_torus(root, 0.31, 0.045, accent, Vector3(-0.38, 0.83, -0.38), Vector3.ZERO, "Turret_HatchRing")
	_box(root, Vector3(0.48, 0.09, 0.42), plate, Vector3(-0.38, 0.87, -0.38), "Turret_Hatch")
	_box(root, Vector3(0.66, 0.07, 0.30), edge, Vector3(0.45, 0.79, -0.40), "Turret_OpticBed")
	_sphere(root, 0.16, sensor, Vector3(0.45, 0.89, -0.40), Vector3(1.25, 0.62, 1.15), "Turret_Optic")
	_box(root, Vector3(0.16, 0.13, 0.62), accent, Vector3(0.72, 0.55, -0.20), "Turret_SignalPanel")
	_box(root, Vector3(0.16, 0.13, 0.62), accent, Vector3(-0.72, 0.55, -0.20), "Turret_SignalPanel_L")
	for side in [-1.0, 1.0]:
		_box(root, Vector3(0.08, 0.24, 0.72), plate, Vector3(side * 0.82, 0.45, -0.40), "Turret_SidePanel_%s" % ("L" if side < 0.0 else "R"))
		_sphere(root, 0.075, sensor, Vector3(side * 0.72, 0.72, 0.28), Vector3.ONE, "Turret_StatusLamp_%s" % ("L" if side < 0.0 else "R"))
	if kind == "skyguard":
		_box(root, Vector3(0.92, 0.075, 0.18), sensor, Vector3(0.0, 0.88, -0.62), "Skyguard_SensorBar")
		for i in range(3):
			_box(root, Vector3(0.07, 0.22, 0.42), edge, Vector3(-0.35 + float(i) * 0.35, 0.68, 0.28), "Skyguard_DeckFin_%d" % i)
	elif kind == "strider":
		_box(root, Vector3(0.46, 0.07, 0.28), plate, Vector3(0.0, 0.88, -0.48), "Strider_LowProfileMantle")
		_box(root, Vector3(0.18, 0.09, 0.36), sensor, Vector3(0.0, 0.94, -0.16), "Strider_OpticMark")
	elif kind == "bulwark":
		_box(root, Vector3(1.10, 0.10, 0.54), plate, Vector3(0.0, 0.84, -0.68), "Bulwark_UpperMantle")
		for side in [-1.0, 1.0]:
			_box(root, Vector3(0.13, 0.32, 0.64), accent, Vector3(side * 0.82, 0.60, -0.18), "Bulwark_MantleMark_%s" % ("L" if side < 0.0 else "R"))


func dress_aircraft(parent: Node3D, hull: Material, dark: Material, accent: Material, sensor: Material) -> void:
	var root := Node3D.new()
	root.name = "SurfaceFidelity_Airframe"
	parent.add_child(root)
	var plate := _material(Color(0.25, 0.32, 0.34), 0.48, 0.64)
	var edge := _material(Color(0.06, 0.10, 0.12), 0.58, 0.48)
	var glass := _material(Color(0.08, 0.24, 0.28), 0.58, 0.20, Color(0.025, 0.12, 0.17))
	_sphere(root, 0.82, glass, Vector3(0.0, 0.22, 1.35), Vector3(0.52, 0.32, 0.72), "Cockpit_Visor")
	_box(root, Vector3(0.94, 0.09, 0.14), edge, Vector3(0.0, 0.12, 1.72), "Cockpit_LowerFrame")
	for side in [-1.0, 1.0]:
		for panel_index in range(3):
			var wing := _box(root, Vector3(0.70, 0.055, 0.62), plate, Vector3(side * (0.78 + float(panel_index) * 0.76), 0.13, 0.18), "WingPanel_%s_%02d" % ["L" if side < 0.0 else "R", panel_index])
			wing.rotation.y = side * (0.035 + float(panel_index) * 0.018)
		_box(root, Vector3(0.18, 0.16, 1.06), edge, Vector3(side * 1.80, -0.28, -0.32), "EngineFairing_%s" % ("L" if side < 0.0 else "R"))
		_torus(root, 0.38, 0.055, sensor, Vector3(side * 1.80, -0.01, -0.35), Vector3(0.0, PI / 2.0, 0.0), "EngineRim_%s" % ("L" if side < 0.0 else "R"))
		_box(root, Vector3(0.52, 0.07, 0.82), hull, Vector3(side * 0.58, -0.43, -0.10), "LandingSkid_%s" % ("L" if side < 0.0 else "R"))
		_box(root, Vector3(0.12, 0.34, 0.16), edge, Vector3(side * 0.58, -0.25, 0.18), "LandingStrut_%s" % ("L" if side < 0.0 else "R"))
		_box(root, Vector3(0.24, 0.12, 0.55), accent, Vector3(side * 2.25, 0.08, 0.82), "WingSignal_%s" % ("L" if side < 0.0 else "R"))
		_box(root, Vector3(0.36, 0.045, 0.78), edge, Vector3(side * 0.72, 0.12, -1.20), "RearServicePanel_%s" % ("L" if side < 0.0 else "R"))
	for fin in range(3):
		_box(root, Vector3(0.10, 0.22, 0.56), plate, Vector3(-0.18 + float(fin) * 0.18, 0.34, -1.55), "TailFin_%d" % fin)
	_box(root, Vector3(0.72, 0.09, 0.32), edge, Vector3(0.0, -0.22, -1.35), "LowerServicePanel")


func dress_infantry_squad(parent: Node3D, hull: Material, dark: Material, accent: Material, sensor: Material) -> void:
	var root := Node3D.new()
	root.name = "SurfaceFidelity_InfantrySquad"
	parent.add_child(root)
	var armour := _material(Color(0.23, 0.30, 0.32), 0.34, 0.82)
	var visor := _material(Color(0.07, 0.22, 0.27), 0.42, 0.24, Color(0.03, 0.14, 0.20))
	var formation := [
		Vector3(-0.58, 0.0, 0.34),
		Vector3(0.0, 0.0, -0.18),
		Vector3(0.58, 0.0, 0.34)
	]
	for index in range(formation.size()):
		var soldier := Node3D.new()
		soldier.name = "Ranger_Operative_%02d" % (index + 1)
		soldier.position = formation[index]
		soldier.rotation.y = -0.08 if index == 0 else (0.08 if index == 2 else 0.0)
		root.add_child(soldier)
		_box(soldier, Vector3(0.34, 0.50, 0.23), hull, Vector3(0.0, 0.84, 0.0), "ArmouredTorso")
		_box(soldier, Vector3(0.40, 0.18, 0.27), armour, Vector3(0.0, 0.96, 0.0), "ChestPlate")
		_sphere(soldier, 0.17, armour, Vector3(0.0, 1.23, 0.02), Vector3(0.88, 1.0, 0.94), "Helmet")
		_box(soldier, Vector3(0.22, 0.075, 0.045), visor, Vector3(0.0, 1.25, 0.17), "Visor")
		for side in [-1.0, 1.0]:
			_box(soldier, Vector3(0.12, 0.35, 0.14), hull, Vector3(side * 0.25, 0.83, 0.0), "ArmouredArm_%s" % ("L" if side < 0.0 else "R"))
			_box(soldier, Vector3(0.13, 0.38, 0.15), dark, Vector3(side * 0.12, 0.39, 0.0), "Leg_%s" % ("L" if side < 0.0 else "R"))
			_box(soldier, Vector3(0.17, 0.09, 0.25), dark, Vector3(side * 0.12, 0.17, 0.05), "Boot_%s" % ("L" if side < 0.0 else "R"))
		_box(soldier, Vector3(0.09, 0.14, 0.08), accent, Vector3(0.20, 0.98, -0.08), "FactionShoulderMark")
		_sphere(soldier, 0.045, sensor, Vector3(0.0, 0.98, 0.16), Vector3.ONE, "ChestStatusLight")


func dress_support_rover(parent: Node3D, kind: String, hull: Material, dark: Material, accent: Material, sensor: Material) -> void:
	var root := Node3D.new()
	root.name = "SurfaceFidelity_SupportRover"
	parent.add_child(root)
	var plate := _material(Color(0.27, 0.34, 0.35), 0.40, 0.72)
	var edge := _material(Color(0.055, 0.085, 0.10), 0.0, 0.92)
	_box(root, Vector3(1.18, 0.12, 0.88), plate, Vector3(0.0, 1.29, -0.02), "Rover_Roof")
	_box(root, Vector3(1.10, 0.28, 0.075), sensor, Vector3(0.0, 1.15, 1.00), "Rover_Windscreen")
	_box(root, Vector3(1.18, 0.08, 0.10), edge, Vector3(0.0, 0.99, 1.02), "Rover_GlassFrame")
	_box(root, Vector3(1.92, 0.16, 0.16), edge, Vector3(0.0, 0.29, 1.13), "Rover_FrontBumper")
	_box(root, Vector3(1.82, 0.10, 0.12), accent, Vector3(0.0, 0.41, 1.19), "Rover_BumperSignal")
	_sphere(root, 0.13, sensor, Vector3(-0.62, 0.92, 1.04), Vector3.ONE, "Rover_Headlamp_L")
	_sphere(root, 0.13, sensor, Vector3(0.62, 0.92, 1.04), Vector3.ONE, "Rover_Headlamp_R")
	var hubs: Array[Vector3] = []
	for side in [-1.0, 1.0]:
		for axle in [-0.62, 0.62]:
			hubs.append(Vector3(side * 0.98, 0.38, axle))
		_box(root, Vector3(0.08, 0.28, 0.72), edge, Vector3(side * 0.91, 0.80, -0.03), "Rover_SideGuard_%s" % ("L" if side < 0.0 else "R"))
	_add_sphere_batch(root, "Rover_WheelHub_Caps", hubs, Vector3(0.12, 0.18, 0.18), plate)
	if kind == "surveyor":
		_cylinder(root, 0.055, 0.58, dark, Vector3(-0.34, 1.62, -0.20), Vector3.ZERO, "Surveyor_Antenna")
		_sphere(root, 0.12, sensor, Vector3(-0.34, 1.96, -0.20), Vector3.ONE, "Surveyor_AntennaTip")
		_box(root, Vector3(0.76, 0.10, 0.30), accent, Vector3(0.0, 1.42, -0.38), "Surveyor_SensorRack")
	elif kind == "engineer":
		_box(root, Vector3(0.78, 0.38, 0.64), hull, Vector3(0.0, 1.52, -0.30), "Engineer_UtilityPack")
		_box(root, Vector3(0.12, 0.52, 0.12), dark, Vector3(0.42, 1.62, -0.30), "Engineer_ServiceArm")
		_box(root, Vector3(0.42, 0.08, 0.26), accent, Vector3(0.0, 1.76, -0.30), "Engineer_UtilityTop")
	elif kind == "aegis":
		_cylinder(root, 0.16, 0.48, accent, Vector3(0.0, 1.58, -0.22), Vector3.ZERO, "Aegis_FieldSpine")
		_torus(root, 0.36, 0.055, sensor, Vector3(0.0, 1.88, -0.22), Vector3.ZERO, "Aegis_SignalRing")
		_sphere(root, 0.17, sensor, Vector3(0.0, 1.95, -0.22), Vector3.ONE, "Aegis_SignalCore")
	else:
		_box(root, Vector3(0.68, 0.08, 0.28), accent, Vector3(0.0, 1.43, -0.30), "Sentinel_UpperMark")


func dress_structure(parent: Node3D, kind: String, hull: Material, dark: Material, accent: Material, glass: Material, hazard: Material) -> void:
	var root := Node3D.new()
	root.name = "ArchitectureDetailPass"
	parent.add_child(root)
	var plate := _material(Color(0.25, 0.31, 0.32), 0.42, 0.72)
	var edge := _material(Color(0.055, 0.09, 0.105), 0.58, 0.62)
	var concrete := _material(Color(0.30, 0.33, 0.31), 0.05, 0.95)
	match kind:
		"command":
			_box(root, Vector3(4.74, 0.18, 3.74), concrete, Vector3(0.0, 0.18, 0.0), "Command_FoundationLip")
			for side in [-1.0, 1.0]:
				_box(root, Vector3(0.18, 1.8, 0.24), edge, Vector3(side * 2.12, 1.05, 0.0), "Command_Buttress_%s" % ("L" if side < 0.0 else "R"))
				_box(root, Vector3(0.72, 0.10, 0.38), plate, Vector3(side * 1.20, 2.52, -0.68), "Command_RoofPanel_%s" % ("L" if side < 0.0 else "R"))
				_sphere(root, 0.10, glass, Vector3(side * 2.18, 1.75, 0.62), Vector3.ONE, "Command_StatusLight_%s" % ("L" if side < 0.0 else "R"))
			_box(root, Vector3(2.24, 0.08, 0.18), hazard, Vector3(0.0, 0.25, 1.95), "Command_EntryStripe")
			_cylinder(root, 0.12, 0.48, accent, Vector3(-1.55, 2.90, -0.90), Vector3.ZERO, "Command_RoofBeacon")
		"workshop":
			_box(root, Vector3(4.42, 0.14, 0.20), edge, Vector3(0.0, 2.12, 1.78), "Workshop_DoorHeader")
			for side in [-1.0, 1.0]:
				_box(root, Vector3(0.18, 2.20, 0.20), edge, Vector3(side * 1.96, 1.14, 1.74), "Workshop_DoorFrame_%s" % ("L" if side < 0.0 else "R"))
				_box(root, Vector3(0.58, 0.10, 0.42), glass, Vector3(side * 1.35, 2.23, -0.78), "Workshop_RoofGlass_%s" % ("L" if side < 0.0 else "R"))
			for i in range(5):
				_box(root, Vector3(0.50, 0.06, 0.08), plate, Vector3(-0.82 + float(i) * 0.41, 2.20, -1.28), "Workshop_RoofVent_%d" % i)
		"generator":
			_box(root, Vector3(2.92, 0.18, 2.92), concrete, Vector3(0.0, 0.18, 0.0), "Generator_Foundation")
			for side in [-1.0, 1.0]:
				for i in range(4):
					_box(root, Vector3(0.12, 1.35, 0.24), plate, Vector3(side * 1.24, 1.28, -0.74 + float(i) * 0.48), "Generator_CoolingFin_%s_%d" % ["L" if side < 0.0 else "R", i])
				_cylinder(root, 0.10, 1.60, edge, Vector3(side * 1.34, 1.12, 0.92), Vector3(PI / 2.0, 0.0, PI / 2.0), "Generator_ServicePipe_%s" % ("L" if side < 0.0 else "R"))
			_torus(root, 1.52, 0.045, accent, Vector3(0.0, 2.42, 0.0), Vector3.ZERO, "Generator_CrownRing")
		"extractor":
			_box(root, Vector3(3.0, 0.13, 3.0), concrete, Vector3(0.0, 0.13, 0.0), "Extractor_BasePlate")
			for side in [-1.0, 1.0]:
				_box(root, Vector3(0.16, 1.45, 0.18), edge, Vector3(side * 1.05, 0.90, 0.0), "Extractor_Support_%s" % ("L" if side < 0.0 else "R"))
				_cylinder(root, 0.10, 2.2, plate, Vector3(side * 1.10, 0.70, -0.20), Vector3(PI / 2.0, 0.0, 0.0), "Extractor_Conduit_%s" % ("L" if side < 0.0 else "R"))
			_torus(root, 0.98, 0.06, hazard, Vector3(0.0, 2.16, 0.0), Vector3.ZERO, "Extractor_ServiceRing")
		"research_lab":
			_box(root, Vector3(2.65, 0.10, 2.35), edge, Vector3(0.0, 1.56, 0.0), "Lab_RoofTray")
			for i in range(3):
				_box(root, Vector3(0.70, 0.055, 1.42), glass, Vector3(-0.78 + float(i) * 0.78, 1.69, -0.02), "Lab_RoofGlass_%d" % i)
			_torus(root, 1.22, 0.055, accent, Vector3(0.0, 2.02, 0.0), Vector3.ZERO, "Lab_ResearchRing")
			_box(root, Vector3(3.12, 0.12, 0.18), plate, Vector3(0.0, 1.32, 1.82), "Lab_FrontCanopy")
		"warehouse":
			_box(root, Vector3(4.05, 0.14, 0.16), edge, Vector3(0.0, 2.65, 2.30), "Warehouse_DoorHeader")
			for i in range(7):
				_box(root, Vector3(0.075, 1.55, 0.07), plate, Vector3(-1.50 + float(i) * 0.50, 1.06, 2.39), "Warehouse_DoorRib_%d" % i)
			_box(root, Vector3(6.10, 0.10, 0.32), hazard, Vector3(0.0, 0.24, 2.72), "Warehouse_LoadingEdge")
			for i in range(4):
				_box(root, Vector3(0.74, 0.07, 0.16), edge, Vector3(-2.0 + float(i) * 1.33, 3.12, -0.80), "Warehouse_RoofVent_%d" % i)
		"hangar":
			_box(root, Vector3(4.18, 0.18, 0.16), edge, Vector3(0.0, 2.40, 1.30), "Hangar_DoorHeader")
			for i in range(8):
				_box(root, Vector3(0.07, 1.85, 0.08), plate, Vector3(-1.62 + float(i) * 0.46, 1.22, 1.40), "Hangar_DoorRib_%d" % i)
			for side in [-1.0, 1.0]:
				_box(root, Vector3(0.18, 2.55, 0.18), accent, Vector3(side * 2.42, 1.40, 1.16), "Hangar_Pillar_%s" % ("L" if side < 0.0 else "R"))
				_sphere(root, 0.12, glass, Vector3(side * 2.42, 2.88, 1.16), Vector3.ONE, "Hangar_Guidelight_%s" % ("L" if side < 0.0 else "R"))
		"bastion":
			_cylinder(root, 1.64, 0.16, concrete, Vector3(0.0, 0.58, 0.0), Vector3.ZERO, "Bastion_FoundationRing")
			_torus(root, 1.26, 0.08, accent, Vector3(0.0, 1.86, 0.0), Vector3.ZERO, "Bastion_SignalRing")
			_cylinder(root, 0.10, 0.74, edge, Vector3(0.0, 2.72, -0.42), Vector3.ZERO, "Bastion_SensorMast")
			for side in [-1.0, 1.0]:
				_box(root, Vector3(0.24, 0.82, 0.62), plate, Vector3(side * 1.02, 1.20, -0.30), "Bastion_SidePlate_%s" % ("L" if side < 0.0 else "R"))
		_:
			_cylinder(root, 0.74, 0.12, concrete, Vector3(0.0, 0.25, 0.0), Vector3.ZERO, "Relay_Foundation")
			_torus(root, 0.70, 0.065, accent, Vector3(0.0, 2.12, 0.0), Vector3.ZERO, "Relay_EmissiveRing")

	# Shared fastening points are instanced in one draw call instead of dozens of separate nodes.
	if ["command", "workshop", "generator", "extractor", "research_lab", "warehouse", "hangar", "bastion"].has(kind):
		var foundation_fasteners: Array[Vector3] = []
		for x in [-1.15, 0.0, 1.15]:
			for z in [-1.25, 1.25]:
				foundation_fasteners.append(Vector3(x, 0.30, z))
		_add_sphere_batch(root, kind.capitalize() + "_FoundationFasteners", foundation_fasteners, Vector3(0.055, 0.035, 0.055), hazard)


func _box(parent: Node3D, size: Vector3, material: Material, at: Vector3, part_name: String = "") -> MeshInstance3D:
	var key := "box|%.3f|%.3f|%.3f" % [size.x, size.y, size.z]
	var mesh := _mesh_cache.get(key) as BoxMesh
	if mesh == null:
		mesh = BoxMesh.new()
		mesh.size = size
		_mesh_cache[key] = mesh
	var node := MeshInstance3D.new()
	node.name = part_name if not part_name.is_empty() else "DetailBox"
	node.mesh = mesh
	node.material_override = material
	node.position = at
	parent.add_child(node)
	return node


func _cylinder(parent: Node3D, radius: float, height: float, material: Material, at: Vector3, rotation: Vector3 = Vector3.ZERO, part_name: String = "") -> MeshInstance3D:
	var key := "cyl|%.3f|%.3f" % [radius, height]
	var mesh := _mesh_cache.get(key) as CylinderMesh
	if mesh == null:
		mesh = CylinderMesh.new()
		mesh.top_radius = radius
		mesh.bottom_radius = radius
		mesh.height = height
		mesh.radial_segments = 24
		_mesh_cache[key] = mesh
	var node := MeshInstance3D.new()
	node.name = part_name if not part_name.is_empty() else "DetailCylinder"
	node.mesh = mesh
	node.material_override = material
	node.position = at
	node.rotation = rotation
	parent.add_child(node)
	return node


func _torus(parent: Node3D, outer_radius: float, inner_radius: float, material: Material, at: Vector3, rotation: Vector3 = Vector3.ZERO, part_name: String = "") -> MeshInstance3D:
	var key := "torus|%.3f|%.3f" % [outer_radius, inner_radius]
	var mesh := _mesh_cache.get(key) as TorusMesh
	if mesh == null:
		mesh = TorusMesh.new()
		mesh.outer_radius = outer_radius
		mesh.inner_radius = inner_radius
		mesh.rings = 28
		mesh.ring_segments = 10
		_mesh_cache[key] = mesh
	var node := MeshInstance3D.new()
	node.name = part_name if not part_name.is_empty() else "DetailRing"
	node.mesh = mesh
	node.material_override = material
	node.position = at
	node.rotation = rotation
	parent.add_child(node)
	return node


func _sphere(parent: Node3D, radius: float, material: Material, at: Vector3, scale_value: Vector3 = Vector3.ONE, part_name: String = "") -> MeshInstance3D:
	var key := "sphere|%.3f" % radius
	var mesh := _mesh_cache.get(key) as SphereMesh
	if mesh == null:
		mesh = SphereMesh.new()
		mesh.radius = radius
		mesh.height = radius * 2.0
		mesh.radial_segments = 18
		mesh.rings = 10
		_mesh_cache[key] = mesh
	var node := MeshInstance3D.new()
	node.name = part_name if not part_name.is_empty() else "DetailSphere"
	node.mesh = mesh
	node.material_override = material
	node.position = at
	node.scale = scale_value
	parent.add_child(node)
	return node


func _add_sphere_batch(parent: Node3D, batch_name: String, positions: Array[Vector3], scale_value: Vector3, material: Material) -> void:
	if positions.is_empty():
		return
	var sphere := SphereMesh.new()
	sphere.radius = 1.0
	sphere.height = 2.0
	sphere.radial_segments = 12
	sphere.rings = 8
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = sphere
	multi.instance_count = positions.size()
	for i in range(positions.size()):
		multi.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(scale_value), positions[i]))
	var instance := MultiMeshInstance3D.new()
	instance.name = batch_name
	instance.multimesh = multi
	instance.material_override = material
	parent.add_child(instance)


func _add_torus_batch(parent: Node3D, batch_name: String, positions: Array[Vector3], outer_radius: float, inner_radius: float, material: Material) -> void:
	if positions.is_empty():
		return
	var torus := TorusMesh.new()
	torus.outer_radius = outer_radius
	torus.inner_radius = inner_radius
	torus.rings = 24
	torus.ring_segments = 8
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = torus
	multi.instance_count = positions.size()
	var face_forward := Basis(Vector3.UP, PI / 2.0)
	for i in range(positions.size()):
		multi.set_instance_transform(i, Transform3D(face_forward, positions[i]))
	var instance := MultiMeshInstance3D.new()
	instance.name = batch_name
	instance.multimesh = multi
	instance.material_override = material
	parent.add_child(instance)


func _material(color: Color, metallic: float, roughness: float, glow: Color = Color.BLACK) -> StandardMaterial3D:
	var key := "%s|%.2f|%.2f|%s" % [color.to_html(true), metallic, roughness, glow.to_html(true)]
	if _material_cache.has(key):
		return _material_cache[key] as StandardMaterial3D
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = roughness
	if glow != Color.BLACK:
		material.emission_enabled = true
		material.emission = glow
	_material_cache[key] = material
	return material
