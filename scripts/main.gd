extends Node3D

const MAP_LIMIT := 340.0
const CAMERA_START_SIZE := 36.0
const CAMERA_MIN_SIZE := 22.0
const CAMERA_MAX_SIZE := 220.0
const SITE_RADIUS := 5.6
const FOG_GRID_COUNT := 24
const FOG_CELL_SIZE := 28.333333
const WIN_HOLD_SECONDS := 65.0
const SUPPLY_CARGO_CAPACITY := 120.0
const SUPPLY_GATHER_RATE := 18.0
const CONTACT_SHADOW_CAPACITY := 192

var camera: Camera3D
var menu_camera: Camera3D
var main_sun: DirectionalLight3D
var camera_speed_multiplier := 1.0
var edge_scroll_enabled := true
var world_environment: Environment
var terrain_surface_material: ShaderMaterial
var backdrop_material: StandardMaterial3D
var map_visuals: Node3D
var selected_map_id := "relay_plateau"
var camera_zoom_target := CAMERA_START_SIZE
var active_touch_positions: Dictionary = {}
var pinch_last_distance := 0.0
var pinch_last_center := Vector2.ZERO
var multi_touch_active := false
var touch_started_at_msec := 0
var touch_long_press_ready := false
var touch_marquee_active := false
var world_root: Node3D
var unit_root: Node3D
var structure_root: Node3D
var ui_root: Control
var battle_fx: Node3D
var menu_overlay: Control
var start_screen: Control
var splash_screen: Control
var pilot_name := ""
var navigation: RefCounted
var mission_director: RefCounted
var model_fidelity: RefCounted
var rival_tactics: RefCounted
var mission_key := "relay_belt"
var mission_objective_mode := "network"
var win_hold_seconds := 65.0
var match_time_limit := 900.0
var match_elapsed := 0.0
var player_units_lost := 0
var rival_units_lost := 0

var units: Array[Dictionary] = []
var projectiles: Array[Dictionary] = []
var structures: Array[Dictionary] = []
var sites: Array[Dictionary] = []
var resource_deposits: Array[Vector3] = []
var deposit_stock: Array[Dictionary] = []
var cover_zones: Array[Dictionary] = []
var selected_units: Array[Dictionary] = []
var selected_structure: Dictionary = {}
var active_command_profile := "atlas_logistics"
var player_faction_color := PLAYER_COLOR
var active_ai_difficulty := "standard"
var doctrine_income_multiplier := 1.0
var doctrine_vision_bonus := 0.0
var doctrine_build_cost_multiplier := 1.0
var rival_income_multiplier := 1.0
var rival_ai_interval := 17.0
var scan_timer := 0.0
var scan_cooldown := 0.0
var fog_refresh_timer := 0.0
var fog_shroud_instance: MeshInstance3D
var fog_mask_image: Image
var fog_mask_texture: ImageTexture
var fog_explored_tiles: Array[bool] = []
var fog_unknown_material: ShaderMaterial
var hud_compact_layout := false
var autosave_timer := 0.0
var operation_active := false
var mission_opening_seconds := 300.0
var formation_mode := "LINE"
var signal_surge_timer := 0.0
var signal_surge_cooldown := 0.0
var attack_move_mode := false
var research_flags := {"armor": false, "optics": false, "logistics": false}
var command_tabs: TabContainer
var command_context_title: Label
var command_context_hint: Label
var command_context_empty: Label
var command_context_override_page := -1
var operations_shortcut: Button
var general_shortcut: Button
var market_shortcut: Button
var layout_edit_shortcut: Button
var operations_board: ScrollContainer
var general_board: ScrollContainer
var market_board: ScrollContainer
var market_balance_label: Label
var market_quantity_label: Label
var market_alloy_quote_label: Label
var market_energy_quote_label: Label
var market_last_trade_label: Label
var market_quantity := 100
var layout_edit_panel: PanelContainer
var layout_edit_status_label: Label
var layout_rotate_button: Button
var layout_confirm_button: Button
var layout_cancel_button: Button
var layout_preview: MeshInstance3D
var layout_preview_material: StandardMaterial3D
var layout_edit_mode := false
var layout_edit_building: Dictionary = {}
var layout_edit_origin_position := Vector3.ZERO
var layout_edit_origin_rotation := 0.0
var layout_edit_candidate_position := Vector3.ZERO
var layout_edit_candidate_rotation := 0.0
var layout_edit_valid := true
var general_rank_label: Label
var general_rank_progress: ProgressBar
var general_doctrine_label: Label
var general_doctrine_description: Label
var command_points_label: Label
var general_passive_label: Label
var general_supply_info_label: Label
var general_promote_button: Button
var general_power_button: Button
var supply_convoy_button: Button
var selection_rect: Panel
var hud_structure_image: TextureRect
var hud_structure_description: Label
var hud_structure_preview: SubViewport
var hud_structure_preview_root: Node3D
var hud_structure_preview_camera: Camera3D
var _building_preview_model: Node3D
var _previewed_structure_id := -1
var quick_command_grid: GridContainer
var mobile_control_mode_row: HBoxContainer
var mobile_group_header_row: HBoxContainer
var mobile_group_slots_row: HBoxContainer
var mobile_select_mode_button: Button
var mobile_camera_mode_button: Button
var mobile_all_button: Button
var mobile_attack_button: Button
var mobile_group_save_button: Button
var mobile_group_buttons: Dictionary = {}
var mobile_selection_mode := false
var attack_target_mode := false
var pending_mobile_group_save := false
var right_drag_origin := Vector2.ZERO
var right_drag_moved := false

var general_rank := 1
var command_points := 1
var command_points_cap := 3
var command_power_cooldown := 0.0
var ion_cascade_cooldown := 0.0
var rapid_fabrication_timer := 0.0
var rewarded_relay_names: Array[String] = []
var control_groups: Dictionary = {"1": [], "2": [], "3": [], "4": []}
var combat_flash_counter := 0
var _material_cache: Dictionary = {}
var _mesh_cache: Dictionary = {}
var alloy_income_rate := 1.5
var energy_income_rate := 2.0
var energy_upkeep_rate := 0.0
var rival_upkeep_rate := 0.0
var credits_income_rate := 0.0
var economy_help_button: Button
var economy_help_panel: PanelContainer
var contact_shadow_batch: MultiMeshInstance3D
var contact_shadow_tick := 0.0
var dismantle_button: Button
var dismantle_confirm_id := -1

var resources := {"alloy": 620.0, "energy": 360.0}
var credits := 1000.0
var market_stock := {"alloy": 1200.0, "energy": 1200.0}
var market_ledger: Array[Dictionary] = []
var enemy_resources := 420.0
var placement_mode := ""
var gather_target_mode := false
var rally_mode := false
var player_rally_point := Vector3(-7.0, 0.0, -10.5)
var match_finished := false
var player_hold := 0.0
var rival_hold := 0.0

var hud_title: Label
var hud_alloy: Label
var hud_energy: Label
var hud_credits: Label
var hud_network: Label
var hud_force: Label
var hud_status: Label
var hud_selection: Label
var hud_objective: Label
var hud_production: Label
var hud_timer: Label
var hud_hold: ProgressBar
var hud_hold_fill: StyleBoxFlat
var end_panel: PanelContainer
var pause_overlay: Control
var formation_button: Button
var pause_button: Button
var user_paused := false

var hud_tick := 0.0
var economy_tick := 0.0
var economy_alert_cooldown := 0.0
var ai_tick := 0.0
var ai_production_tick := 14.0
var touch_origin := Vector2.ZERO
var touch_moved := false
var right_dragging := false
var left_dragging := false
var left_drag_moved := false
var left_drag_origin := Vector2.ZERO
var minimap: Control
var rally_marker: Node3D
var last_tapped_unit_id := 0
var last_tapped_unit_time := 0

var _training_launch_pending := false
var training_mode := false
var training_step := -1
var training_workshop_id := -1
var training_target_unit_id := -1
var training_target_site_name := ""
var tutorial_panel: PanelContainer
var tutorial_progress: Label
var tutorial_title: Label
var tutorial_body: Label
var tutorial_hint: Label
var tutorial_arrow: Label
var tutorial_next_button: Button
var tutorial_skip_button: Button
var tutorial_marker: Node3D
var tutorial_target_node: Node3D

const TUTORIAL_STEP_TITLE_KEYS := [
	"tutorial.step.camera.title",
	"tutorial.step.builder.title",
	"tutorial.step.generator.title",
	"tutorial.step.generator_place.title",
	"tutorial.step.generator_wait.title",
	"tutorial.step.extractor.title",
	"tutorial.step.extractor_place.title",
	"tutorial.step.extractor_wait.title",
	"tutorial.step.workshop.title",
	"tutorial.step.workshop_place.title",
	"tutorial.step.workshop_wait.title",
	"tutorial.step.select_workshop.title",
	"tutorial.step.queue_surveyor.title",
	"tutorial.step.wait_surveyor.title",
	"tutorial.step.select_surveyor.title",
	"tutorial.step.move_surveyor.title",
	"tutorial.step.supply_order.title",
	"tutorial.step.supply_field.title",
	"tutorial.step.supply_delivery.title",
	"tutorial.step.relay_goal.title",
	"tutorial.step.relay_move.title",
	"tutorial.step.relay_capture.title",
	"tutorial.step.complete.title"
]
const TUTORIAL_STEP_BODY_KEYS := [
	"tutorial.step.camera.body",
	"tutorial.step.builder.body",
	"tutorial.step.generator.body",
	"tutorial.step.generator_place.body",
	"tutorial.step.generator_wait.body",
	"tutorial.step.extractor.body",
	"tutorial.step.extractor_place.body",
	"tutorial.step.extractor_wait.body",
	"tutorial.step.workshop.body",
	"tutorial.step.workshop_place.body",
	"tutorial.step.workshop_wait.body",
	"tutorial.step.select_workshop.body",
	"tutorial.step.queue_surveyor.body",
	"tutorial.step.wait_surveyor.body",
	"tutorial.step.select_surveyor.body",
	"tutorial.step.move_surveyor.body",
	"tutorial.step.supply_order.body",
	"tutorial.step.supply_field.body",
	"tutorial.step.supply_delivery.body",
	"tutorial.step.relay_goal.body",
	"tutorial.step.relay_move.body",
	"tutorial.step.relay_capture.body",
	"tutorial.step.complete.body"
]

const PLAYER_COLOR := Color(0.10, 0.40, 0.96)
const RIVAL_COLOR := Color(0.92, 0.16, 0.19)
const NEUTRAL_COLOR := Color(0.72, 0.75, 0.70)
const DARK_PANEL := Color(0.145, 0.245, 0.225, 0.98)
const LIGHT_TEXT := Color(0.97, 0.95, 0.88)
const UI_PAPER := Color(0.925, 0.905, 0.835, 0.99)
const UI_PAPER_LIGHT := Color(0.985, 0.972, 0.925, 1.0)
const UI_PAPER_INSET := Color(0.855, 0.842, 0.755, 1.0)
const UI_INK := Color(0.145, 0.235, 0.205, 1.0)
const UI_MUTED := Color(0.315, 0.405, 0.355, 1.0)
const UI_GOLD := Color(0.56, 0.385, 0.125, 1.0)
const UI_BORDER := Color(0.72, 0.555, 0.285, 0.94)

# Fictional, game-only unit roles. Values are balance inputs, not real-world specifications.
const AIR_UNIT_KINDS := ["wraith", "falcon", "scout_drone", "viper_heli", "medevac_heli"]
const AIRCRAFT_CAPACITY := 4

const UNIT_RULES := {
	"surveyor": {"alloy": 95.0, "energy": 30.0, "build": 5.0, "hp": 125.0, "speed": 6.2, "capture": 1.2, "damage": 4.0, "range": 5.2, "cooldown": 1.65, "vision": 16.0, "siege": 0.10, "shield": 0.0 , "upkeep": 0.08},
	"ranger": {"alloy": 165.0, "energy": 70.0, "build": 8.0, "hp": 210.0, "speed": 5.0, "capture": 0.85, "damage": 13.0, "range": 7.0, "cooldown": 1.3, "vision": 11.0, "siege": 0.15, "shield": 0.0, "upkeep": 0.18},
	"strider": {"alloy": 235.0, "energy": 110.0, "build": 10.0, "hp": 320.0, "speed": 5.8, "capture": 0.10, "damage": 17.0, "range": 8.5, "cooldown": 1.6, "vision": 17.0, "siege": 0.55, "shield": 0.0, "upkeep": 0.30},
	"falcon": {"alloy": 380.0, "energy": 240.0, "build": 20.0, "hp": 320.0, "speed": 8.3, "capture": 0.0, "damage": 27.0, "range": 12.0, "cooldown": 1.85, "vision": 19.0, "siege": 0.15, "shield": 0.0, "upkeep": 0.55},
	"scout_drone": {"alloy": 180.0, "energy": 130.0, "build": 9.0, "hp": 150.0, "speed": 9.0, "capture": 0.0, "damage": 0.0, "range": 0.0, "cooldown": 2.0, "vision": 24.0, "siege": 0.0, "shield": 0.0, "upkeep": 0.16},
	"viper_heli": {"alloy": 310.0, "energy": 210.0, "build": 18.0, "hp": 310.0, "speed": 7.0, "capture": 0.0, "damage": 21.0, "range": 8.8, "cooldown": 1.7, "vision": 15.0, "siege": 0.10, "shield": 0.0, "upkeep": 0.58},
	"medevac_heli": {"alloy": 260.0, "energy": 180.0, "build": 16.0, "hp": 280.0, "speed": 7.8, "capture": 0.0, "damage": 0.0, "range": 0.0, "cooldown": 2.0, "vision": 20.0, "siege": 0.0, "shield": 0.0, "upkeep": 0.48},
	"engineer": {"alloy": 140.0, "energy": 65.0, "build": 7.0, "hp": 155.0, "speed": 4.7, "capture": 2.0, "damage": 0.0, "range": 0.0, "cooldown": 2.0, "vision": 10.0, "siege": 0.0, "shield": 0.0 , "upkeep": 0.12},
	"sentinel": {"alloy": 190.0, "energy": 100.0, "build": 9.0, "hp": 270.0, "speed": 4.1, "capture": 0.25, "damage": 20.0, "range": 8.0, "cooldown": 1.25, "vision": 12.0, "siege": 0.25, "shield": 0.0 , "upkeep": 0.28},
	"bulwark": {"alloy": 300.0, "energy": 165.0, "build": 13.0, "hp": 560.0, "speed": 2.55, "capture": 0.05, "damage": 34.0, "range": 6.8, "cooldown": 2.65, "vision": 9.0, "siege": 1.9, "shield": 0.0 , "upkeep": 0.58},
	"aegis": {"alloy": 225.0, "energy": 145.0, "build": 11.0, "hp": 245.0, "speed": 3.7, "capture": 0.45, "damage": 8.0, "range": 6.0, "cooldown": 1.75, "vision": 11.0, "siege": 0.0, "shield": 0.22 , "upkeep": 0.32},
	"vanguard": {"alloy": 325.0, "energy": 155.0, "build": 16.0, "hp": 510.0, "speed": 3.55, "capture": 0.0, "damage": 31.0, "range": 10.5, "cooldown": 1.85, "vision": 13.0, "siege": 1.05, "shield": 0.0 , "upkeep": 0.48},
	"skyguard": {"alloy": 285.0, "energy": 175.0, "build": 15.0, "hp": 390.0, "speed": 3.25, "capture": 0.0, "damage": 29.0, "range": 14.0, "cooldown": 2.05, "vision": 16.0, "siege": 0.0, "shield": 0.0 , "upkeep": 0.42},
	"wraith": {"alloy": 420.0, "energy": 260.0, "build": 22.0, "hp": 300.0, "speed": 7.2, "capture": 0.0, "damage": 36.0, "range": 11.5, "cooldown": 2.35, "vision": 18.0, "siege": 0.65, "shield": 0.0 , "upkeep": 0.68}
}

const STRUCTURE_RULES := {
	"command": {"hp": 1250.0, "vision": 17.0},
	"workshop": {"hp": 680.0, "vision": 10.0},
	"generator": {"hp": 440.0, "vision": 9.0},
	"extractor": {"hp": 340.0, "vision": 8.0},
	"relay": {"hp": 520.0, "vision": 12.0},
	"bastion": {"hp": 760.0, "vision": 12.0},
	"research_lab": {"hp": 620.0, "vision": 13.0},
	"hangar": {"hp": 1100.0, "vision": 16.0},
	"warehouse": {"hp": 780.0, "vision": 8.0},
	"trade_exchange": {"hp": 720.0, "vision": 10.0}
}

const STRUCTURE_UPKEEP := {
	"command": 0.20, "workshop": 0.70, "generator": 0.12, "extractor": 0.42,
	"relay": 0.18, "bastion": 0.65, "research_lab": 0.72, "hangar": 0.95, "warehouse": 0.28,
	"trade_exchange": 0.24
}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	model_fidelity = load("res://scripts/frontline_model_fidelity.gd").new() as RefCounted
	_build_world()
	battle_fx = load("res://scripts/battle_fx.gd").new() as Node3D
	battle_fx.name = "BattleFX"
	world_root.add_child(battle_fx)
	_create_cover_zones()
	_create_deposits()
	_create_sites()
	rival_tactics = load("res://scripts/frontline_rival_tactics.gd").new() as RefCounted
	_create_initial_bases()
	navigation = load("res://scripts/frontline_navigation.gd").new() as RefCounted
	mission_director = load("res://scripts/frontline_mission_director.gd").new() as RefCounted
	_rebuild_navigation()
	_build_hud()
	_build_main_menu()
	_build_start_flow()
	FrontlinePreferences.setting_changed.connect(_on_preference_changed)
	_apply_all_preferences()
	FrontlineLocale.language_changed.connect(_apply_localization)
	_apply_localization(FrontlineLocale.current_language)
	_refresh_hud()
	FrontlineAudio.play_menu_music()
	get_tree().paused = true
	set_process(true)
	set_process_unhandled_input(true)


func _build_start_flow() -> void:
	menu_overlay.visible = false
	start_screen = load("res://scripts/frontline_start_screen.gd").new() as Control
	start_screen.name = "FrontlineStartScreen"
	ui_root.add_child(start_screen)
	start_screen.connect("skirmish_requested", _open_deployment_menu)
	start_screen.connect("training_requested", _open_training_from_start)
	start_screen.connect("sound_changed", _set_audio_enabled)
	start_screen.connect("ui_sound_requested", _play_ui_feedback)
	start_screen.connect("profile_confirmed", _on_profile_confirmed)
	start_screen.connect("continue_requested", _continue_saved_operation)
	pilot_name = String(start_screen.call("get_profile_name"))
	if not pilot_name.is_empty():
		menu_overlay.call("set_pilot_name", pilot_name)

	splash_screen = load("res://scripts/frontline_splash_screen.gd").new() as Control
	splash_screen.name = "FrontlineSplashScreen"
	ui_root.add_child(splash_screen)
	splash_screen.connect("finished", _on_splash_finished)


func _continue_saved_operation() -> void:
	var save_path := "user://frontline_save.json"
	if not FileAccess.file_exists(save_path):
		if is_instance_valid(hud_status):
			hud_status.text = FrontlineLocale.text_for("status.no_save")
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(save_path))
	if not parsed is Dictionary:
		return
	var saved_mission := String(parsed.get("mission_key", "frontier_survey"))
	var saved_map := String(parsed.get("map_id", "relay_plateau"))
	var saved_doctrine := String(parsed.get("command_profile", "atlas_logistics"))
	var saved_difficulty := String(parsed.get("difficulty", "easy"))
	if is_instance_valid(start_screen):
		start_screen.visible = false
	_start_operation(saved_mission, saved_map, saved_doctrine, saved_difficulty)
	_load_game()


func _on_splash_finished() -> void:
	if is_instance_valid(start_screen):
		start_screen.visible = true
	FrontlineAudio.play_menu_music()



func _update_menu_camera(_delta: float) -> void:
	if not is_instance_valid(menu_camera):
		return
	var menu_active := (
		(is_instance_valid(start_screen) and start_screen.visible)
		or (is_instance_valid(splash_screen) and splash_screen.visible)
		or (is_instance_valid(menu_overlay) and menu_overlay.visible)
	)
	if not menu_active:
		return
	var elapsed := float(Time.get_ticks_msec()) * 0.001
	var reveal := 1.0
	if is_instance_valid(splash_screen) and splash_screen.visible and splash_screen.has_method("get_elapsed_seconds"):
		var intro_time := float(splash_screen.call("get_elapsed_seconds"))
		reveal = smoothstep(0.0, 2.8, intro_time)
	var camera_x := lerpf(-3.2, 0.0, reveal) + sin(elapsed * 0.105) * 1.5
	var camera_y := lerpf(36.0, 29.0, reveal) + sin(elapsed * 0.075) * 0.4
	var camera_z := lerpf(54.0, 38.0, reveal) + cos(elapsed * 0.085) * 1.0
	menu_camera.position = Vector3(camera_x, camera_y, camera_z)
	menu_camera.fov = lerpf(49.0, 44.0, reveal) + sin(elapsed * 0.055) * 0.25
	menu_camera.look_at(Vector3(0.0, 1.5, 0.0), Vector3.UP)


func _apply_all_preferences() -> void:
	camera_speed_multiplier = float(FrontlinePreferences.get_setting("camera_speed", 1.0))
	edge_scroll_enabled = bool(FrontlinePreferences.get_setting("edge_scroll", true))
	_apply_graphics_quality(String(FrontlinePreferences.get_setting("graphics_quality", "medium")))


func _on_preference_changed(key: String, value: Variant) -> void:
	match key:
		"camera_speed":
			camera_speed_multiplier = float(value)
		"edge_scroll":
			edge_scroll_enabled = bool(value)
		"graphics_quality":
			_apply_graphics_quality(String(value))


func _apply_graphics_quality(quality: String) -> void:
	var selected := quality if ["low", "medium", "high"].has(quality) else "medium"
	if is_instance_valid(main_sun):
		# Two shadow cascades are the balanced default; four are reserved for High.
		main_sun.shadow_enabled = selected != "low"
		main_sun.directional_shadow_blend_splits = true
		main_sun.directional_shadow_fade_start = 0.78
		main_sun.shadow_bias = 0.075
		main_sun.shadow_normal_bias = 1.65
		main_sun.shadow_opacity = 0.88
		match selected:
			"low":
				main_sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
				main_sun.directional_shadow_max_distance = 92.0
			"high":
				main_sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
				main_sun.directional_shadow_max_distance = 218.0
				main_sun.directional_shadow_split_1 = 0.11
				main_sun.directional_shadow_split_2 = 0.22
				main_sun.directional_shadow_split_3 = 0.52
			_:
				main_sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
				main_sun.directional_shadow_max_distance = 150.0
				main_sun.directional_shadow_split_1 = 0.20
	if is_instance_valid(world_environment):
		world_environment.fog_enabled = true
		world_environment.fog_depth_begin = 132.0
		world_environment.fog_depth_end = 410.0 if selected == "high" else (330.0 if selected == "low" else 370.0)
		world_environment.fog_depth_curve = 1.22
		world_environment.ambient_light_energy = 0.76 if selected == "high" else (0.66 if selected == "low" else 0.71)


func _on_profile_confirmed(display_name: String) -> void:
	pilot_name = display_name.strip_edges().left(22)
	if is_instance_valid(menu_overlay):
		menu_overlay.call("set_pilot_name", pilot_name)


func _open_deployment_menu() -> void:
	if is_instance_valid(start_screen):
		start_screen.visible = false
	if is_instance_valid(menu_overlay):
		menu_overlay.visible = true
		menu_overlay.call("set_pilot_name", pilot_name)
	FrontlineAudio.play_menu_music()


func _open_training_from_start() -> void:
	if is_instance_valid(start_screen):
		start_screen.visible = false
	_training_launch_pending = true
	_start_operation("frontier_survey", "relay_plateau", "atlas_logistics", "easy")
	_training_launch_pending = false


func _process(delta: float) -> void:
	_update_menu_camera(delta)
	if training_mode:
		_update_training_marker()
	if match_finished or get_tree().paused:
		return
	if operation_active and not training_mode:
		autosave_timer += delta
		if autosave_timer >= 45.0:
			autosave_timer = 0.0
			_save_game(false)
	if active_touch_positions.size() == 1 and not multi_touch_active and touch_started_at_msec > 0 and not touch_moved:
		if Time.get_ticks_msec() - touch_started_at_msec >= 280:
			touch_long_press_ready = true
	scan_timer = maxf(0.0, scan_timer - delta)
	scan_cooldown = maxf(0.0, scan_cooldown - delta)
	command_power_cooldown = maxf(0.0, command_power_cooldown - delta)
	ion_cascade_cooldown = maxf(0.0, ion_cascade_cooldown - delta)
	rapid_fabrication_timer = maxf(0.0, rapid_fabrication_timer - delta)
	signal_surge_timer = maxf(0.0, signal_surge_timer - delta)
	signal_surge_cooldown = maxf(0.0, signal_surge_cooldown - delta)
	fog_refresh_timer -= delta
	_update_camera_keyboard(delta)
	_update_camera_zoom(delta)
	_update_combat(delta)
	_update_projectiles(delta)
	_update_building_defense(delta)
	_update_units(delta)
	contact_shadow_tick += delta
	if contact_shadow_tick >= 0.075:
		contact_shadow_tick = 0.0
		_update_contact_shadow_batch()
	_update_resource_gathering(delta)
	_update_support_actions(delta)
	_update_construction(delta)
	_update_capture(delta)
	_update_economy(delta)
	_update_production(delta)
	if not training_mode:
		_update_rival_ai(delta)
	if fog_refresh_timer <= 0.0:
		fog_refresh_timer = 0.35
		_update_fog_of_war()
	if not training_mode:
		_update_match_state(delta)
	hud_tick += delta
	if hud_tick >= 0.18:
		hud_tick = 0.0
		_refresh_hud()


func _build_world() -> void:
	world_root = Node3D.new()
	world_root.name = "World"
	add_child(world_root)

	structure_root = Node3D.new()
	structure_root.name = "Structures"
	world_root.add_child(structure_root)

	unit_root = Node3D.new()
	unit_root.name = "Units"
	world_root.add_child(unit_root)
	_create_contact_shadow_batch()

	var environment_node := WorldEnvironment.new()
	environment_node.name = "WorldEnvironment"
	var environment := Environment.new()
	world_environment = environment
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.29, 0.43, 0.48)
	sky_material.sky_horizon_color = Color(0.72, 0.72, 0.64)
	sky_material.ground_bottom_color = Color(0.36, 0.37, 0.32)
	sky_material.ground_horizon_color = Color(0.56, 0.57, 0.49)
	sky_material.sky_curve = 0.24
	sky_material.ground_curve = 0.16
	var sky := Sky.new()
	sky.sky_material = sky_material
	environment.background_mode = Environment.BG_SKY
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.ambient_light_energy = 0.76
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.adjustment_enabled = true
	environment.adjustment_brightness = 1.035
	environment.adjustment_contrast = 1.025
	environment.adjustment_saturation = 1.075
	environment.fog_enabled = true
	environment.fog_mode = Environment.FOG_MODE_DEPTH
	environment.fog_light_color = Color(0.47, 0.52, 0.46)
	environment.fog_light_energy = 0.76
	environment.fog_depth_begin = 132.0
	environment.fog_depth_end = 410.0
	environment.fog_depth_curve = 1.22
	environment.fog_sky_affect = 0.66
	environment_node.environment = environment
	world_root.add_child(environment_node)

	var sun := DirectionalLight3D.new()
	sun.name = "WarmDaylightSun"
	sun.rotation = Vector3(deg_to_rad(-39.0), deg_to_rad(-32.0), 0.0)
	sun.light_color = Color(1.0, 0.92, 0.82)
	sun.light_energy = 1.28
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_max_distance = 150.0
	sun.directional_shadow_blend_splits = true
	sun.directional_shadow_fade_start = 0.78
	sun.shadow_bias = 0.075
	sun.shadow_normal_bias = 1.65
	sun.shadow_opacity = 0.88
	main_sun = sun
	world_root.add_child(sun)

	# Restrained cool fill preserves detail in shade without washing out sunlight.
	var fill := OmniLight3D.new()
	fill.position = Vector3(-9.0, 17.0, 5.0)
	fill.light_color = Color(0.48, 0.63, 0.69)
	fill.light_energy = 0.23
	fill.omni_range = 76.0
	world_root.add_child(fill)

	var backdrop := MeshInstance3D.new()
	backdrop.name = "WorldBackdrop"
	var backdrop_mesh := PlaneMesh.new()
	backdrop_mesh.size = Vector2(1500.0, 1500.0)
	backdrop.mesh = backdrop_mesh
	backdrop.position.y = -0.24
	backdrop_material = StandardMaterial3D.new()
	backdrop_material.albedo_color = Color(0.33, 0.36, 0.30)
	backdrop_material.roughness = 1.0
	backdrop.material_override = backdrop_material
	world_root.add_child(backdrop)

	var ground := MeshInstance3D.new()
	var ground_mesh := PlaneMesh.new()
	ground_mesh.size = Vector2(1400.0, 1400.0)
	# The surface shader is fragment-based; one plane avoids redundant tile-like tessellation.
	ground_mesh.subdivide_width = 1
	ground_mesh.subdivide_depth = 1
	ground.name = "TerrainGround"
	ground.mesh = ground_mesh
	var terrain_shader := load("res://shaders/industrial_terrain.gdshader") as Shader
	var terrain_material := ShaderMaterial.new()
	terrain_material.shader = terrain_shader
	terrain_material.set_shader_parameter("base_tone", Color(0.32, 0.35, 0.29))
	terrain_material.set_shader_parameter("mineral_tone", Color(0.46, 0.43, 0.34))
	terrain_material.set_shader_parameter("dark_tone", Color(0.22, 0.26, 0.22))
	terrain_material.set_shader_parameter("surface_scale", 3.66)
	terrain_surface_material = terrain_material
	ground.material_override = terrain_material
	world_root.add_child(ground)

	# Broad terrain plates and service tracks create readable depth without external assets.
	for i in range(7):
		var plate := MeshInstance3D.new()
		var plate_mesh := BoxMesh.new()
		plate_mesh.size = Vector3(8.0 + float(i % 3) * 2.0, 0.42, 3.0 + float(i % 2))
		plate.mesh = plate_mesh
		plate.material_override = _make_material(Color(0.30, 0.34, 0.31), 0.08, 0.9)
		plate.position = Vector3(-25.0 + float(i) * 8.0, -0.28, 18.0 if i % 2 == 0 else -19.0)
		world_root.add_child(plate)

	for i in range(9):
		var ridge := MeshInstance3D.new()
		var ridge_mesh := SphereMesh.new()
		ridge_mesh.radius = 1.0
		ridge_mesh.height = 1.0
		ridge.mesh = ridge_mesh
		ridge.material_override = _make_material(Color(0.18, 0.23, 0.22), 0.0, 1.0)
		ridge.scale = Vector3(3.0 + float(i % 3), 0.30, 2.0 + float(i % 2))
		ridge.position = Vector3(-31.0 + float(i) * 7.5, -0.32, -26.0 + float((i * 7) % 9))
		world_root.add_child(ridge)

	# A subtle central service track provides a visual line between both command sites.
	_add_box(world_root, Vector3(3.0, 0.035, 96.0), _make_material(Color(0.30, 0.32, 0.29), 0.0, 0.95), Vector3(0.0, 0.025, 0.0))
	for z in range(-44, 45, 8):
		_add_box(world_root, Vector3(0.16, 0.045, 2.0), _make_material(Color(0.55, 0.58, 0.50), 0.0, 0.8), Vector3(0.0, 0.06, float(z)))

	_create_scenic_landmarks()
	var terrain_detail := load("res://scripts/terrain_director.gd").new() as Node3D
	terrain_detail.name = "TerrainDetail"
	world_root.add_child(terrain_detail)
	terrain_detail.scale = Vector3.ONE * 1.10
	terrain_detail.call("generate")

	var world_art := load("res://scripts/world_art_upgrade.gd").new() as Node3D
	world_art.name = "WorldArtUpgrade"
	world_root.add_child(world_art)
	world_art.scale = Vector3.ONE * 1.12
	world_art.call("generate")

	camera = Camera3D.new()
	camera.name = "RTSCamera"
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = CAMERA_START_SIZE
	camera_zoom_target = CAMERA_START_SIZE
	camera.position = Vector3(0.0, 49.0, 40.0)
	world_root.add_child(camera)
	camera.look_at(Vector3.ZERO, Vector3.UP)
	camera.current = false
	menu_camera = Camera3D.new()
	menu_camera.name = "FrontlineMenuCamera"
	menu_camera.projection = Camera3D.PROJECTION_PERSPECTIVE
	menu_camera.fov = 48.0
	menu_camera.position = Vector3(0.0, 29.0, 38.0)
	world_root.add_child(menu_camera)
	menu_camera.look_at(Vector3(0.0, 1.5, 0.0), Vector3.UP)
	menu_camera.current = true

	rally_marker = Node3D.new()
	rally_marker.name = "PlayerRallyMarker"
	rally_marker.position = player_rally_point
	world_root.add_child(rally_marker)
	_add_torus(rally_marker, 1.45, 1.32, _make_material(PLAYER_COLOR, 0.18, 0.32, PLAYER_COLOR * 0.55), Vector3(0.0, 0.16, 0.0))
	_add_cylinder(rally_marker, 0.075, 2.6, _make_material(PLAYER_COLOR, 0.14, 0.28, PLAYER_COLOR * 0.75), Vector3(0.0, 1.45, 0.0), 0.025)
	var rally_label := Label3D.new()
	rally_label.text = "RALLY"
	rally_label.position = Vector3(0.0, 3.0, 0.0)
	rally_label.font_size = 28
	rally_label.pixel_size = 0.008
	rally_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	rally_label.modulate = PLAYER_COLOR
	rally_marker.add_child(rally_label)


func _create_contact_shadow_batch() -> void:
	var shadow_mesh := PlaneMesh.new()
	shadow_mesh.size = Vector2(2.0, 2.0)
	var shadow_shader := load("res://shaders/contact_shadow.gdshader") as Shader
	var shadow_material := ShaderMaterial.new()
	shadow_material.shader = shadow_shader
	shadow_material.set_shader_parameter("shadow_opacity", 0.20)
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = shadow_mesh
	multi.instance_count = CONTACT_SHADOW_CAPACITY
	multi.visible_instance_count = 0
	contact_shadow_batch = MultiMeshInstance3D.new()
	contact_shadow_batch.name = "ContactShadowBatch"
	contact_shadow_batch.multimesh = multi
	contact_shadow_batch.material_override = shadow_material
	contact_shadow_batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	contact_shadow_batch.position.y = 0.045
	world_root.add_child(contact_shadow_batch)


func _update_contact_shadow_batch() -> void:
	if not is_instance_valid(contact_shadow_batch) or contact_shadow_batch.multimesh == null:
		return
	var multi := contact_shadow_batch.multimesh
	var shadow_index := 0
	for building in structures:
		if shadow_index >= CONTACT_SHADOW_CAPACITY:
			break
		var node := building.get("node") as Node3D
		if not is_instance_valid(node) or not node.visible:
			continue
		var kind := String(building.get("kind", ""))
		var radius := 2.6
		if kind == "command":
			radius = 4.1
		elif kind in ["warehouse", "hangar", "trade_exchange"]:
			radius = 3.6
		var basis := Basis().scaled(Vector3(radius, 1.0, radius * 0.78))
		multi.set_instance_transform(shadow_index, Transform3D(basis, Vector3(node.position.x, 0.0, node.position.z)))
		shadow_index += 1
	for actor in units:
		if shadow_index >= CONTACT_SHADOW_CAPACITY:
			break
		if bool(actor.get("is_air", false)):
			continue
		var node := actor.get("node") as Node3D
		if not is_instance_valid(node) or not node.visible:
			continue
		var kind := String(actor.get("kind", ""))
		var radius := 1.18
		if kind in ["bulwark", "vanguard", "skyguard"]:
			radius = 1.85
		elif kind == "aegis":
			radius = 1.35
		var basis := Basis().scaled(Vector3(radius, 1.0, radius * 0.68))
		multi.set_instance_transform(shadow_index, Transform3D(basis, Vector3(node.position.x, 0.0, node.position.z)))
		shadow_index += 1
	multi.visible_instance_count = shadow_index


func _apply_faction_accent() -> void:
	if not is_instance_valid(world_root):
		return
	var pending: Array[Node] = [world_root]
	while not pending.is_empty():
		var current: Node = pending.pop_back()
		if current is MeshInstance3D:
			var mesh_node := current as MeshInstance3D
			var material := mesh_node.material_override as StandardMaterial3D
			if material != null and material.has_meta("frontline_faction_accent"):
				material.albedo_color = player_faction_color
				if material.emission_enabled:
					material.emission = player_faction_color * 0.34
		for child in current.get_children():
			pending.append(child)


func _apply_map_layout(map_id: String, move_starting_forces: bool = true) -> void:
	var catalog := load("res://scripts/frontline_map_catalog.gd").new() as RefCounted
	var layout: Dictionary = catalog.call("get_map", map_id)
	var site_positions: Array = layout.get("sites", [])
	var deposit_positions: Array = layout.get("deposits", [])
	var player_start: Vector3 = layout.get("player_start", Vector3(-82.0, 0.0, 0.0))
	var rival_start: Vector3 = layout.get("rival_start", Vector3(82.0, 0.0, 0.0))
	var theatre_scale := 1.22
	player_start *= theatre_scale
	rival_start *= theatre_scale
	for index in range(site_positions.size()):
		var site_position: Vector3 = site_positions[index]
		site_positions[index] = Vector3(site_position.x * theatre_scale, site_position.y, site_position.z * theatre_scale)
	for index in range(deposit_positions.size()):
		var deposit_position_scaled: Vector3 = deposit_positions[index]
		deposit_positions[index] = Vector3(deposit_position_scaled.x * theatre_scale, deposit_position_scaled.y, deposit_position_scaled.z * theatre_scale)


	if move_starting_forces:
		for building in structures:
			if not building.has("map_start_offset"):
				continue
			var building_node := building.get("node") as Node3D
			if not is_instance_valid(building_node):
				continue
			var team_start: Vector3 = player_start if int(building.get("team", -1)) == 1 else rival_start
			var building_offset: Vector3 = building.get("map_start_offset", Vector3.ZERO) * theatre_scale
			building_node.position = team_start + building_offset

		for actor in units:
			if not actor.has("map_start_offset"):
				continue
			var actor_node := actor.get("node") as Node3D
			if not is_instance_valid(actor_node):
				continue
			var team_start: Vector3 = player_start if int(actor.get("team", -1)) == 1 else rival_start
			var actor_offset: Vector3 = actor.get("map_start_offset", Vector3.ZERO) * theatre_scale
			actor_node.position = team_start + actor_offset
			actor["goal"] = actor_node.position
			actor["attack_move_goal"] = actor_node.position
			actor["navigation_path"] = []
			actor["navigation_index"] = 0
			actor["navigation_target"] = Vector3(INF, 0.0, INF)
			actor["navigation_revision"] = -1

		player_rally_point = player_start + Vector3(17.0, 0.0, -10.5) * theatre_scale
		if is_instance_valid(rally_marker):
			rally_marker.position = player_rally_point

	for index in range(mini(sites.size(), site_positions.size())):
		var site_node := sites[index].get("node") as Node3D
		if is_instance_valid(site_node):
			site_node.position = site_positions[index]

	for index in range(mini(resource_deposits.size(), deposit_positions.size())):
		var deposit_position: Vector3 = deposit_positions[index]
		resource_deposits[index] = deposit_position
		if index < deposit_stock.size():
			var stock_node := deposit_stock[index].get("node") as Node3D
			if is_instance_valid(stock_node):
				stock_node.position = deposit_position

	for building in structures:
		if String(building.get("kind", "")) != "extractor":
			continue
		var deposit_index := int(building.get("deposit_index", -1))
		if deposit_index < 0 or deposit_index >= resource_deposits.size():
			continue
		var extractor_node := building.get("node") as Node3D
		if is_instance_valid(extractor_node):
			var side_offset := 3.0 if int(building.get("team", 0)) == 1 else -3.0
			extractor_node.position = resource_deposits[deposit_index] + Vector3(side_offset, 0.0, 0.0)


func _apply_map_visuals(map_id: String) -> void:
	selected_map_id = map_id if ["relay_plateau", "frostline", "redstone", "greenbelt", "harbor_district"].has(map_id) else "relay_plateau"
	if is_instance_valid(map_visuals):
		map_visuals.queue_free()
	var visuals_script = load("res://scripts/frontline_map_visuals.gd")
	map_visuals = visuals_script.new() as Node3D
	map_visuals.name = "MapVisuals_" + selected_map_id
	world_root.add_child(map_visuals)
	map_visuals.call("generate", selected_map_id)
	var base_tone := Color(0.32, 0.35, 0.29)
	var mineral_tone := Color(0.46, 0.43, 0.34)
	var dark_tone := Color(0.22, 0.26, 0.22)
	var sky_top := Color(0.29, 0.43, 0.48)
	var sky_horizon := Color(0.72, 0.72, 0.64)
	var ground_bottom := Color(0.36, 0.37, 0.32)
	var ground_horizon := Color(0.56, 0.57, 0.49)
	var fog_color := Color(0.47, 0.52, 0.46)
	var backdrop_color := Color(0.30, 0.34, 0.29)
	if selected_map_id == "frostline":
		base_tone = Color(0.35, 0.43, 0.46)
		mineral_tone = Color(0.53, 0.61, 0.63)
		dark_tone = Color(0.18, 0.26, 0.31)
		sky_top = Color(0.035, 0.12, 0.22)
		sky_horizon = Color(0.30, 0.46, 0.56)
		ground_bottom = Color(0.14, 0.21, 0.26)
		ground_horizon = Color(0.24, 0.34, 0.40)
		fog_color = Color(0.30, 0.44, 0.56)
		backdrop_color = Color(0.15, 0.22, 0.29)
	elif selected_map_id == "redstone":
		base_tone = Color(0.35, 0.20, 0.14)
		mineral_tone = Color(0.48, 0.30, 0.20)
		dark_tone = Color(0.21, 0.11, 0.09)
		sky_top = Color(0.12, 0.07, 0.06)
		sky_horizon = Color(0.50, 0.28, 0.17)
		ground_bottom = Color(0.15, 0.08, 0.07)
		ground_horizon = Color(0.32, 0.18, 0.12)
		fog_color = Color(0.44, 0.29, 0.22)
		backdrop_color = Color(0.28, 0.15, 0.11)
	elif selected_map_id == "greenbelt":
		base_tone = Color(0.15, 0.25, 0.17)
		mineral_tone = Color(0.30, 0.35, 0.20)
		dark_tone = Color(0.08, 0.16, 0.12)
		sky_top = Color(0.045, 0.14, 0.12)
		sky_horizon = Color(0.25, 0.43, 0.34)
		ground_bottom = Color(0.06, 0.13, 0.10)
		ground_horizon = Color(0.18, 0.31, 0.23)
		fog_color = Color(0.22, 0.36, 0.29)
		backdrop_color = Color(0.08, 0.20, 0.15)
	elif selected_map_id == "harbor_district":
		base_tone = Color(0.19, 0.27, 0.29)
		mineral_tone = Color(0.34, 0.39, 0.38)
		dark_tone = Color(0.075, 0.15, 0.18)
		sky_top = Color(0.025, 0.105, 0.17)
		sky_horizon = Color(0.25, 0.43, 0.48)
		ground_bottom = Color(0.06, 0.14, 0.17)
		ground_horizon = Color(0.19, 0.31, 0.34)
		fog_color = Color(0.19, 0.34, 0.40)
		backdrop_color = Color(0.06, 0.18, 0.22)
	if is_instance_valid(backdrop_material):
		backdrop_material.albedo_color = backdrop_color
	if is_instance_valid(terrain_surface_material):
		terrain_surface_material.set_shader_parameter("base_tone", base_tone)
		terrain_surface_material.set_shader_parameter("mineral_tone", mineral_tone)
		terrain_surface_material.set_shader_parameter("dark_tone", dark_tone)
	if is_instance_valid(world_environment) and world_environment.sky != null:
		var sky_material := world_environment.sky.sky_material as ProceduralSkyMaterial
		if is_instance_valid(sky_material):
			sky_material.sky_top_color = sky_top
			sky_material.sky_horizon_color = sky_horizon
			sky_material.ground_bottom_color = ground_bottom
			sky_material.ground_horizon_color = ground_horizon
		world_environment.fog_light_color = fog_color


func _create_scenic_landmarks() -> void:
	var decor := Node3D.new()
	decor.name = "IndustrialLandmarks"
	world_root.add_child(decor)
	var graphite := _make_material(Color(0.075, 0.105, 0.115), 0.62, 0.52)
	var concrete := _make_material(Color(0.31, 0.34, 0.32), 0.12, 0.94)
	var hazard := _make_material(Color(0.66, 0.48, 0.20), 0.28, 0.62, Color(0.20, 0.12, 0.025))
	var glass := _make_material(Color(0.12, 0.36, 0.40), 0.48, 0.22, Color(0.04, 0.24, 0.30))

	# Large perimeter pipe runs frame the combat space without blocking the relay lanes.
	for side in [-1.0, 1.0]:
		_add_box(decor, Vector3(0.72, 0.72, 24.0), graphite, Vector3(side * 30.0, 0.55, 0.0))
		for z in [-10.0, 0.0, 10.0]:
			_add_cylinder(decor, 0.62, 0.28, hazard, Vector3(side * 30.0, 0.55, z), 0.62).rotation.x = PI / 2.0
		for z in [-18.0, 18.0]:
			_add_box(decor, Vector3(2.0, 0.18, 0.7), hazard, Vector3(side * 30.0, 1.02, z))

	# Two skeletal relay gantries create a stronger skyline at the map edge.
	for side in [-1.0, 1.0]:
		var gantry := Node3D.new()
		gantry.position = Vector3(side * 27.5, 0.0, -23.0)
		decor.add_child(gantry)
		for x in [-2.1, 2.1]:
			_add_box(gantry, Vector3(0.42, 7.2, 0.42), graphite, Vector3(x, 3.6, 0.0))
			_add_box(gantry, Vector3(0.72, 0.32, 0.72), hazard, Vector3(x, 0.22, 0.0))
		_add_box(gantry, Vector3(4.9, 0.42, 0.55), graphite, Vector3(0.0, 6.85, 0.0))
		_add_box(gantry, Vector3(4.2, 0.22, 0.42), hazard, Vector3(0.0, 5.55, 0.0))
		for x in [-1.4, 0.0, 1.4]:
			_add_cylinder(gantry, 0.10, 1.6, glass, Vector3(x, 7.75, 0.0), 0.10)

	# A distant communications dish and an abandoned service convoy give the plateau scale.
	var dish := Node3D.new()
	dish.position = Vector3(0.0, 0.0, -29.0)
	decor.add_child(dish)
	_add_cylinder(dish, 1.25, 0.55, graphite, Vector3(0.0, 0.28, 0.0))
	_add_cylinder(dish, 0.18, 5.0, concrete, Vector3(0.0, 2.7, 0.0))
	_add_torus(dish, 2.55, 0.12, glass, Vector3(0.0, 5.25, 0.0))
	_add_box(dish, Vector3(0.22, 0.22, 4.8), graphite, Vector3(0.0, 5.25, 0.0))

	var wreck := Node3D.new()
	wreck.position = Vector3(0.0, 0.0, 27.5)
	wreck.rotation.y = 0.34
	decor.add_child(wreck)
	_add_box(wreck, Vector3(2.8, 0.55, 4.4), graphite, Vector3(0.0, 0.5, 0.0))
	_add_box(wreck, Vector3(1.8, 0.42, 2.2), concrete, Vector3(0.0, 0.95, -0.25))
	_add_cylinder(wreck, 0.42, 0.22, hazard, Vector3(-1.2, 0.22, 1.2)).rotation.z = PI / 2.0
	_add_cylinder(wreck, 0.42, 0.22, hazard, Vector3(1.2, 0.22, 1.2)).rotation.z = PI / 2.0

	# Small container stacks make the outer service yards feel inhabited.
	for i in range(4):
		var x := -27.0 if i < 2 else 27.0
		var z := 11.0 if i % 2 == 0 else 15.0
		var container := _add_box(decor, Vector3(3.2, 1.55, 2.0), concrete if i % 2 == 0 else graphite, Vector3(x, 0.78, z))
		container.rotation.y = 0.08 * float(i - 1)
		_add_box(decor, Vector3(2.65, 0.10, 0.08), hazard, Vector3(x, 1.12, z + 1.02))

func _make_material(color: Color, metallic: float = 0.0, roughness: float = 0.78, glow: Color = Color.BLACK) -> StandardMaterial3D:
	var key := "mat|%s|%.3f|%.3f|%s" % [color.to_html(true), metallic, roughness, glow.to_html(true)]
	if _material_cache.has(key):
		return _material_cache[key] as StandardMaterial3D
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = roughness
	if glow.r + glow.g + glow.b > 0.01:
		material.emission_enabled = true
		material.emission = glow
	_material_cache[key] = material
	return material


func _add_box(parent: Node3D, size: Vector3, material: Material, at: Vector3) -> MeshInstance3D:
	var key := "box|%.3f|%.3f|%.3f" % [size.x, size.y, size.z]
	var mesh := _mesh_cache.get(key) as BoxMesh
	if mesh == null:
		mesh = BoxMesh.new()
		mesh.size = size
		_mesh_cache[key] = mesh
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.material_override = material
	part.position = at
	parent.add_child(part)
	return part


func _add_cylinder(parent: Node3D, radius: float, height: float, material: Material, at: Vector3, top_radius: float = -1.0) -> MeshInstance3D:
	var resolved_top_radius := radius if top_radius < 0.0 else top_radius
	var key := "cyl|%.3f|%.3f|%.3f|20" % [radius, resolved_top_radius, height]
	var mesh := _mesh_cache.get(key) as CylinderMesh
	if mesh == null:
		mesh = CylinderMesh.new()
		mesh.bottom_radius = radius
		mesh.top_radius = resolved_top_radius
		mesh.height = height
		mesh.radial_segments = 20
		_mesh_cache[key] = mesh
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.material_override = material
	part.position = at
	parent.add_child(part)
	return part


func _add_torus(parent: Node3D, outer_radius: float, inner_radius: float, material: Material, at: Vector3) -> MeshInstance3D:
	var key := "torus|%.3f|%.3f|36|8" % [outer_radius, inner_radius]
	var mesh := _mesh_cache.get(key) as TorusMesh
	if mesh == null:
		mesh = TorusMesh.new()
		mesh.outer_radius = outer_radius
		mesh.inner_radius = inner_radius
		mesh.rings = 36
		mesh.ring_segments = 8
		_mesh_cache[key] = mesh
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.material_override = material
	part.position = at
	parent.add_child(part)
	return part


func _create_deposits() -> void:
	resource_deposits = [
		Vector3(-17.0, 0.0, -8.0),
		Vector3(17.0, 0.0, 8.0),
		Vector3(0.0, 0.0, -22.0),
		Vector3(-178.0, 0.0, 166.0),
		Vector3(180.0, 0.0, -164.0)
	]
	deposit_stock.clear()
	for i in range(resource_deposits.size()):
		var center: Vector3 = resource_deposits[i]
		var group := Node3D.new()
		group.position = center
		world_root.add_child(group)
		var pad := _add_cylinder(group, 2.35, 0.16, _make_material(Color(0.18, 0.25, 0.25), 0.18, 0.72), Vector3(0.0, 0.10, 0.0))
		pad.rotation.x = 0.0
		for j in range(7):
			var crystal := MeshInstance3D.new()
			var crystal_mesh := PrismMesh.new()
			crystal_mesh.size = Vector3(0.65 + float(j % 3) * 0.18, 0.9 + float(j % 2) * 0.5, 0.58)
			crystal.mesh = crystal_mesh
			crystal.material_override = _make_material(Color(0.36, 0.70, 0.72), 0.28, 0.32, Color(0.10, 0.32, 0.37))
			crystal.position = Vector3(cos(float(j) * 0.9) * (0.7 + float(j % 2) * 0.55), 0.65, sin(float(j) * 0.9) * (0.7 + float(j % 2) * 0.55))
			crystal.rotation.y = float(j) * 0.57
			group.add_child(crystal)
		var stock_label := Label3D.new()
		stock_label.text = "FIELD RESERVE  1,400"
		stock_label.position = Vector3(0.0, 2.55, 0.0)
		stock_label.font_size = 21
		stock_label.pixel_size = 0.009
		stock_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		stock_label.modulate = Color(0.58, 0.88, 0.84)
		group.add_child(stock_label)
		deposit_stock.append({"amount": 1400.0, "label": stock_label, "node": group})


func _create_sites() -> void:
	var site_positions: Array[Vector3] = [
		Vector3(-7.0, 0.0, -10.5),
		Vector3(0.0, 0.0, 0.0),
		Vector3(7.0, 0.0, 10.5)
	]
	var site_names: Array[String] = ["NORTH RELAY", "CENTRAL RELAY", "SOUTH RELAY"]
	for i in range(site_positions.size()):
		var point := Node3D.new()
		point.name = "RelaySite_%d" % i
		point.position = site_positions[i]
		world_root.add_child(point)

		_add_cylinder(point, 3.0, 0.12, _make_material(Color(0.16, 0.20, 0.21), 0.2, 0.82), Vector3(0.0, 0.10, 0.0))
		_add_torus(point, 2.7, 2.54, _make_material(NEUTRAL_COLOR, 0.22, 0.32, Color(0.16, 0.18, 0.16)), Vector3(0.0, 0.22, 0.0))
		_add_cylinder(point, 0.46, 1.7, _make_material(Color(0.34, 0.42, 0.43), 0.38, 0.42), Vector3(0.0, 1.0, 0.0), 0.28)
		_add_cylinder(point, 0.62, 0.13, _make_material(Color(0.17, 0.25, 0.26), 0.42, 0.42), Vector3(0.0, 1.85, 0.0))
		var beacon := MeshInstance3D.new()
		var beacon_mesh := SphereMesh.new()
		beacon_mesh.radius = 0.35
		beacon_mesh.height = 0.7
		beacon.mesh = beacon_mesh
		beacon.material_override = _make_material(Color(0.68, 0.78, 0.74), 0.16, 0.25, Color(0.16, 0.30, 0.26))
		beacon.position = Vector3(0.0, 2.25, 0.0)
		point.add_child(beacon)

		var label := Label3D.new()
		label.text = site_names[i]
		label.position = Vector3(0.0, 3.25, 0.0)
		label.font_size = 34
		label.pixel_size = 0.008
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.modulate = Color(0.88, 0.94, 0.91)
		point.add_child(label)

		sites.append({
			"name": site_names[i],
			"node": point,
			"owner": 0,
			"progress": 0.5,
			"ring": point.get_child(1),
			"beacon": beacon
		})


func _create_initial_bases() -> void:
	_create_structure(1, "command", Vector3(-24.0, 0.0, 0.0))
	_create_structure(1, "workshop", Vector3(-20.0, 0.0, 4.3))
	_create_structure(1, "generator", Vector3(-21.0, 0.0, -4.3))

	_create_structure(-1, "command", Vector3(24.0, 0.0, 0.0))
	_create_structure(-1, "workshop", Vector3(20.0, 0.0, -4.3))
	_create_structure(-1, "generator", Vector3(21.0, 0.0, 4.3))
	_create_structure(-1, "hangar", Vector3(18.0, 0.0, -10.0))
	_create_structure(1, "hangar", Vector3(-18.0, 0.0, 10.0))
	_create_structure(1, "bastion", Vector3(-15.2, 0.0, -2.8))
	_create_structure(-1, "bastion", Vector3(15.2, 0.0, 2.8))
	_create_structure(1, "extractor", Vector3(-17.0, 0.0, -11.0))
	structures[structures.size() - 1]["deposit_index"] = 0
	_create_structure(-1, "extractor", Vector3(17.0, 0.0, 11.0))
	structures[structures.size() - 1]["deposit_index"] = 1

	_create_unit(1, "surveyor", Vector3(-18.0, 0.0, 2.0))
	_create_unit(1, "surveyor", Vector3(-17.0, 0.0, 5.0))
	_create_unit(1, "engineer", Vector3(-25.0, 0.0, 6.0))
	_create_unit(1, "sentinel", Vector3(-22.5, 0.0, -4.5))
	_create_unit(1, "aegis", Vector3(-19.0, 0.0, -1.5))
	_create_unit(-1, "surveyor", Vector3(18.0, 0.0, -2.0))
	_create_unit(-1, "surveyor", Vector3(17.0, 0.0, -5.0))
	_create_unit(-1, "engineer", Vector3(25.0, 0.0, -6.0))
	_create_unit(-1, "sentinel", Vector3(22.5, 0.0, 4.5))
	_create_unit(-1, "aegis", Vector3(19.0, 0.0, 1.5))

	var default_player_start := Vector3(-24.0, 0.0, 0.0)
	var default_rival_start := Vector3(24.0, 0.0, 0.0)
	for building in structures:
		var building_node := building.get("node") as Node3D
		if not is_instance_valid(building_node):
			continue
		var original_base: Vector3 = default_player_start if int(building.get("team", -1)) == 1 else default_rival_start
		building["map_start_offset"] = building_node.position - original_base
	for actor in units:
		var actor_node := actor.get("node") as Node3D
		if not is_instance_valid(actor_node):
			continue
		var original_base: Vector3 = default_player_start if int(actor.get("team", -1)) == 1 else default_rival_start
		actor["map_start_offset"] = actor_node.position - original_base


func _create_structure(team: int, kind: String, at: Vector3) -> void:
	var node := Node3D.new()
	node.name = "%s_%s" % ["Player" if team == 1 else "Rival", kind]
	node.position = at
	structure_root.add_child(node)
	var visual_root := Node3D.new()
	visual_root.name = "StructureVisual"
	node.add_child(visual_root)

	var trim_color := PLAYER_COLOR if team == 1 else RIVAL_COLOR
	var hangar_slot_lights: Array[MeshInstance3D] = []
	var hangar_status_label: Label3D = null
	var income_beam: Node3D = null
	var dark := _make_material(Color(0.10, 0.14, 0.16), 0.52, 0.48)
	var hull := _make_material(Color(0.33, 0.39, 0.39), 0.42, 0.62)
	var trim := _make_material(trim_color.darkened(0.10), 0.24, 0.42, trim_color * 0.32)
	var glass := _make_material(Color(0.11, 0.29, 0.32), 0.52, 0.22, trim_color * 0.4)
	var hazard := _make_material(Color(0.66, 0.48, 0.20), 0.28, 0.62, Color(0.20, 0.12, 0.025))
	if team == 1:
		trim.set_meta("frontline_faction_accent", true)
		glass.set_meta("frontline_faction_accent", true)

	if kind == "command":
		_add_box(visual_root, Vector3(4.5, 1.5, 3.5), hull, Vector3(0.0, 0.95, 0.0))
		_add_box(visual_root, Vector3(3.1, 0.65, 2.5), dark, Vector3(0.0, 2.0, 0.0))
		_add_box(visual_root, Vector3(2.8, 0.12, 2.2), trim, Vector3(0.0, 2.38, 0.0))
		_add_box(visual_root, Vector3(0.35, 1.4, 0.35), dark, Vector3(1.35, 2.8, -0.7))
		_add_cylinder(visual_root, 0.16, 0.8, trim, Vector3(1.35, 3.85, -0.7), 0.08)
		_add_box(visual_root, Vector3(1.0, 0.42, 0.08), glass, Vector3(0.0, 1.15, 1.78))
	elif kind == "workshop":
		_add_box(visual_root, Vector3(4.1, 1.9, 3.4), hull, Vector3(0.0, 1.0, 0.0))
		_add_box(visual_root, Vector3(4.4, 0.25, 3.7), dark, Vector3(0.0, 2.06, 0.0))
		_add_box(visual_root, Vector3(1.7, 1.1, 0.12), trim, Vector3(0.0, 0.85, 1.74))
		_add_box(visual_root, Vector3(0.6, 0.7, 0.12), glass, Vector3(-1.2, 1.5, 1.76))
		_add_box(visual_root, Vector3(0.6, 0.7, 0.12), glass, Vector3(1.2, 1.5, 1.76))
	elif kind == "generator":
		_add_cylinder(visual_root, 1.35, 2.4, hull, Vector3(0.0, 1.25, 0.0), 1.10)
		_add_cylinder(visual_root, 1.48, 0.18, dark, Vector3(0.0, 2.35, 0.0))
		_add_torus(visual_root, 1.22, 1.12, trim, Vector3(0.0, 0.85, 0.0))
		_add_cylinder(visual_root, 0.28, 1.1, glass, Vector3(0.0, 2.9, 0.0), 0.18)
	elif kind == "extractor":
		_add_box(visual_root, Vector3(2.7, 0.8, 2.7), dark, Vector3(0.0, 0.45, 0.0))
		_add_cylinder(visual_root, 0.75, 1.8, hull, Vector3(0.0, 1.65, 0.0), 0.56)
		_add_torus(visual_root, 0.82, 0.68, trim, Vector3(0.0, 2.1, 0.0))
		_add_cylinder(visual_root, 0.22, 0.7, glass, Vector3(0.0, 2.8, 0.0), 0.10)
	elif kind == "trade_exchange":
		_add_box(visual_root, Vector3(5.2, 0.30, 4.2), dark, Vector3(0.0, 0.18, 0.0))
		_add_box(visual_root, Vector3(3.8, 1.45, 2.7), hull, Vector3(0.0, 1.02, 0.0))
		_add_box(visual_root, Vector3(4.0, 0.24, 2.9), trim, Vector3(0.0, 1.84, 0.0))
		_add_box(visual_root, Vector3(2.2, 0.95, 0.12), glass, Vector3(0.0, 1.20, 1.40))
		for side in [-1.0, 1.0]:
			_add_cylinder(visual_root, 0.62, 2.6, hull, Vector3(side * 2.0, 1.48, -0.8), 0.62)
			_add_cylinder(visual_root, 0.67, 0.16, dark, Vector3(side * 2.0, 2.82, -0.8))
			_add_torus(visual_root, 0.70, 0.08, hazard, Vector3(side * 2.0, 2.25, -0.8))
			_add_box(visual_root, Vector3(0.20, 0.18, 2.3), dark, Vector3(side * 2.65, 0.42, 0.2))
		_add_box(visual_root, Vector3(2.9, 0.16, 0.24), hazard, Vector3(0.0, 0.36, 2.1))
		_add_cylinder(visual_root, 0.20, 0.42, glass, Vector3(0.0, 2.35, 0.0))
	elif kind == "research_lab":
		_add_box(visual_root, Vector3(3.8, 1.15, 3.5), hull, Vector3(0.0, 0.72, 0.0))
		_add_box(visual_root, Vector3(2.4, 0.36, 2.2), dark, Vector3(0.0, 1.48, 0.0))
		_add_torus(visual_root, 1.05, 0.88, trim, Vector3(0.0, 2.0, 0.0))
		_add_cylinder(visual_root, 0.36, 1.05, glass, Vector3(0.0, 2.35, 0.0), 0.24)
		_add_box(visual_root, Vector3(2.6, 0.12, 0.16), trim, Vector3(0.0, 2.75, 0.0))
	elif kind == "warehouse":
		_add_box(visual_root, Vector3(6.6, 0.28, 5.2), dark, Vector3(0.0, 0.14, 0.0))
		_add_box(visual_root, Vector3(5.8, 2.7, 4.5), hull, Vector3(0.0, 1.48, 0.0))
		_add_box(visual_root, Vector3(6.0, 0.20, 4.8), dark, Vector3(0.0, 2.92, 0.0))
		for side in [-1.0, 1.0]:
			_add_box(visual_root, Vector3(0.16, 2.5, 0.16), trim, Vector3(side * 2.65, 1.4, 1.85))
			_add_box(visual_root, Vector3(0.16, 2.5, 0.16), trim, Vector3(side * 2.65, 1.4, -1.85))
		_add_box(visual_root, Vector3(3.9, 1.85, 0.14), glass, Vector3(0.0, 1.12, 2.34))
		_add_box(visual_root, Vector3(4.5, 0.16, 0.30), hazard, Vector3(0.0, 0.20, 2.70))
		for crate_index in range(3):
			var crate_x := -1.75 + float(crate_index) * 1.75
			_add_box(visual_root, Vector3(1.35, 0.58, 0.92), trim, Vector3(crate_x, 0.54, -3.1))
			_add_box(visual_root, Vector3(1.38, 0.08, 0.96), hazard, Vector3(crate_x, 0.86, -3.1))
		_add_cylinder(visual_root, 0.50, 2.7, glass, Vector3(-2.0, 1.42, -0.75), 0.50)
		_add_cylinder(visual_root, 0.50, 2.7, glass, Vector3(2.0, 1.42, -0.75), 0.50)
	elif kind == "hangar":
		_add_box(visual_root, Vector3(7.5, 0.22, 8.2), dark, Vector3(0.0, 0.16, 0.2))
		_add_box(visual_root, Vector3(5.8, 2.8, 4.5), hull, Vector3(0.0, 1.42, -1.10))
		_add_box(visual_root, Vector3(6.0, 0.30, 4.8), dark, Vector3(0.0, 2.96, -1.10))
		_add_box(visual_root, Vector3(5.1, 2.3, 0.16), trim, Vector3(0.0, 1.32, 1.14))
		_add_box(visual_root, Vector3(4.25, 1.9, 0.12), glass, Vector3(0.0, 1.30, 1.26))
		for x in [-2.75, 2.75]:
			_add_box(visual_root, Vector3(0.24, 3.0, 0.28), trim, Vector3(x, 1.55, 1.08))
		_add_box(visual_root, Vector3(6.8, 0.12, 1.15), hazard, Vector3(0.0, 0.13, 3.18))
		for slot_index in range(AIRCRAFT_CAPACITY):
			var slot_x := -2.35 + float(slot_index) * 1.57
			_add_box(visual_root, Vector3(1.38, 0.055, 2.85), _make_material(Color(0.09, 0.14, 0.16), 0.12, 0.8), Vector3(slot_x, 0.20, 4.85))
			_add_box(visual_root, Vector3(0.07, 0.035, 2.45), hazard, Vector3(slot_x - 0.48, 0.25, 4.85))
			_add_box(visual_root, Vector3(0.07, 0.035, 2.45), hazard, Vector3(slot_x + 0.48, 0.25, 4.85))
			var slot_material := glass.duplicate() as StandardMaterial3D
			slot_material.albedo_color = Color(0.16, 0.34, 0.39)
			slot_material.emission_enabled = true
			slot_material.emission = Color(0.10, 0.46, 0.52)
			var slot_light := _add_cylinder(visual_root, 0.13, 0.18, slot_material, Vector3(slot_x, 0.34, 3.45))
			slot_light.name = "AircraftBayLight_%d" % (slot_index + 1)
			hangar_slot_lights.append(slot_light)
			var bay_number := Label3D.new()
			bay_number.text = "BAY  %d" % (slot_index + 1)
			bay_number.position = Vector3(slot_x, 0.42, 5.85)
			bay_number.font_size = 18
			bay_number.pixel_size = 0.010
			bay_number.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			bay_number.modulate = Color(0.82, 0.88, 0.84)
			visual_root.add_child(bay_number)
		hangar_status_label = Label3D.new()
		hangar_status_label.name = "HangarCapacityLabel"
		hangar_status_label.text = "AIR WING  0 / 4"
		hangar_status_label.position = Vector3(0.0, 3.85, -3.50)
		hangar_status_label.font_size = 26
		hangar_status_label.pixel_size = 0.010
		hangar_status_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		hangar_status_label.modulate = Color(0.82, 0.91, 0.88)
		visual_root.add_child(hangar_status_label)
	elif kind == "bastion":
		_add_cylinder(visual_root, 1.55, 0.50, dark, Vector3(0.0, 0.28, 0.0))
		_add_cylinder(visual_root, 1.05, 1.55, hull, Vector3(0.0, 1.15, 0.0), 0.85)
		_add_torus(visual_root, 1.18, 1.08, trim, Vector3(0.0, 1.78, 0.0))
		_add_cylinder(visual_root, 0.48, 0.38, glass, Vector3(0.0, 2.02, 0.0))
		_add_box(visual_root, Vector3(0.25, 0.72, 0.25), trim, Vector3(0.0, 2.52, 0.0))
	else:
		_add_cylinder(visual_root, 0.65, 0.45, dark, Vector3(0.0, 0.32, 0.0))
		_add_cylinder(visual_root, 0.30, 2.7, hull, Vector3(0.0, 1.8, 0.0), 0.18)
		_add_torus(visual_root, 0.48, 0.39, trim, Vector3(0.0, 2.65, 0.0))
		_add_cylinder(visual_root, 0.42, 0.20, glass, Vector3(0.0, 3.22, 0.0))

	model_fidelity.call("dress_structure", visual_root, kind, hull, dark, trim, glass, hazard)
	_dress_structure_signature(visual_root, kind, hull, dark, trim, glass, hazard)
	if kind in ["extractor", "trade_exchange"]:
		income_beam = _create_income_beam(visual_root, kind, team)
	var art_scale := _structure_art_scale(kind)
	visual_root.scale = Vector3.ONE * art_scale

	var profile: Dictionary = STRUCTURE_RULES.get(kind, STRUCTURE_RULES["relay"])
	var health_height := (4.65 if kind == "command" else 3.75) * art_scale
	var health := _create_health_display(node, health_height, trim_color)
	structures.append({
		"node": node,
		"visual_root": visual_root,
		"visual_full_scale": visual_root.scale,
		"id": int(node.get_instance_id()),
		"team": team,
		"kind": kind,
		"facility_key": "%d_%s_%.2f_%.2f" % [team, kind, at.x, at.z],
		"aircraft_capacity": AIRCRAFT_CAPACITY if kind == "hangar" else 0,
		"hangar_slot_lights": hangar_slot_lights,
		"hangar_status_label": hangar_status_label,
		"income_beam": income_beam,
		"queue": [],
		"production_timer": 0.0,
		"hp": float(profile["hp"]),
		"max_hp": float(profile["hp"]),
		"vision": float(profile["vision"]),
		"health_root": health["root"],
		"health_fill": health["fill"],
		"health_show_timer": 0.0,
		"attack_timer": 0.70 if kind == "bastion" else 0.0,
		"deposit_index": -1,
		"construction_progress": 1.0,
		"construction_duration": 0.0,
		"construction_elapsed": 0.0,
		"construction_visual": null,
		"construction_label": null
	})


func _structure_art_scale(kind: String) -> float:
	match kind:
		"command":
			return 1.43
		"workshop":
			return 1.39
		"generator":
			return 1.34
		"extractor":
			return 1.39
		"research_lab":
			return 1.39
		"warehouse":
			return 1.36
		"hangar":
			return 1.45
		"bastion":
			return 1.37
		"trade_exchange":
			return 1.38
		_:
			return 1.40


func _dress_structure_signature(parent: Node3D, kind: String, _hull: Material, dark: Material, trim: Material, glass: Material, hazard: Material) -> void:
	var steel := _make_material(Color(0.19, 0.25, 0.27), 0.62, 0.46)
	var pale := _make_material(Color(0.52, 0.62, 0.60), 0.30, 0.55)
	match kind:
		"command":
			_add_box(parent, Vector3(2.7, 0.18, 0.42), dark, Vector3(0.0, 3.72, -0.75))
			_add_cylinder(parent, 0.10, 1.85, steel, Vector3(0.0, 4.72, -0.75))
			_add_torus(parent, 0.58, 0.075, trim, Vector3(0.0, 5.52, -0.75))
			for side in [-1.0, 1.0]:
				_add_box(parent, Vector3(0.82, 0.09, 0.15), pale, Vector3(side * 0.91, 4.20, -0.75))
			_add_cylinder(parent, 0.18, 0.22, glass, Vector3(0.0, 5.74, -0.75))
		"workshop":
			for side in [-1.0, 1.0]:
				_add_cylinder(parent, 0.34, 1.35, steel, Vector3(side * 1.42, 3.08, -0.85), 0.28)
				_add_torus(parent, 0.37, 0.06, hazard, Vector3(side * 1.42, 3.78, -0.85))
				_add_box(parent, Vector3(0.28, 0.10, 0.76), pale, Vector3(side * 1.42, 2.72, 0.84))
			_add_box(parent, Vector3(3.75, 0.14, 0.24), dark, Vector3(0.0, 2.32, -1.32))
		"generator":
			for side in [-1.0, 1.0]:
				_add_cylinder(parent, 0.43, 1.85, steel, Vector3(side * 1.02, 3.18, 0.0), 0.36)
				_add_torus(parent, 0.46, 0.06, trim, Vector3(side * 1.02, 4.10, 0.0))
				_add_cylinder(parent, 0.16, 0.28, glass, Vector3(side * 1.02, 4.20, 0.0))
			_add_box(parent, Vector3(2.4, 0.13, 0.18), hazard, Vector3(0.0, 2.95, 1.2))
		"extractor":
			for side in [-1.0, 1.0]:
				_add_box(parent, Vector3(0.46, 0.18, 2.35), steel, Vector3(side * 1.42, 1.08, 0.0))
				_add_cylinder(parent, 0.24, 1.15, glass, Vector3(side * 1.50, 1.75, 0.0), 0.18)
				_add_torus(parent, 0.29, 0.045, hazard, Vector3(side * 1.50, 2.31, 0.0))
		"research_lab":
			_add_cylinder(parent, 1.05, 0.18, steel, Vector3(0.0, 2.18, 0.0))
			_add_torus(parent, 0.98, 0.07, trim, Vector3(0.0, 2.35, 0.0))
			_add_cylinder(parent, 0.78, 0.85, glass, Vector3(0.0, 2.72, 0.0), 0.44)
			_add_torus(parent, 0.54, 0.06, pale, Vector3(0.0, 3.17, 0.0))
		"warehouse":
			for side in [-1.0, 1.0]:
				_add_cylinder(parent, 0.50, 2.0, steel, Vector3(side * 2.25, 3.30, -1.55), 0.46)
				_add_cylinder(parent, 0.48, 0.14, dark, Vector3(side * 2.25, 4.34, -1.55))
				_add_torus(parent, 0.52, 0.055, hazard, Vector3(side * 2.25, 3.85, -1.55))
		"hangar":
			_add_box(parent, Vector3(5.1, 0.16, 0.58), dark, Vector3(0.0, 2.94, -2.05))
			for side in [-1.0, 1.0]:
				_add_cylinder(parent, 0.12, 3.8, steel, Vector3(side * 2.62, 1.96, -1.65))
				_add_cylinder(parent, 0.22, 0.16, glass, Vector3(side * 2.62, 3.91, -1.65))
				_add_box(parent, Vector3(0.46, 0.11, 0.32), hazard, Vector3(side * 2.62, 0.30, 2.35))
		"bastion":
			_add_cylinder(parent, 0.12, 2.65, steel, Vector3(0.0, 3.28, -0.42))
			_add_torus(parent, 0.78, 0.08, trim, Vector3(0.0, 4.54, -0.42))
			_add_box(parent, Vector3(1.15, 0.12, 0.16), glass, Vector3(0.0, 4.44, -0.42))
		"trade_exchange":
			for side in [-1.0, 1.0]:
				_add_cylinder(parent, 0.12, 3.0, steel, Vector3(side * 2.4, 1.65, 0.2))
				_add_torus(parent, 0.25, 0.05, hazard, Vector3(side * 2.4, 3.12, 0.2))
				_add_box(parent, Vector3(0.18, 0.16, 2.0), pale, Vector3(side * 2.75, 0.42, 0.1))
			_add_box(parent, Vector3(2.9, 0.14, 0.18), trim, Vector3(0.0, 2.12, 1.35))
		_:
			for side in [-1.0, 1.0]:
				_add_cylinder(parent, 0.10, 4.2, steel, Vector3(side * 0.92, 2.48, 0.0))
				_add_torus(parent, 0.30, 0.045, trim, Vector3(side * 0.92, 4.60, 0.0))
			_add_box(parent, Vector3(2.45, 0.10, 0.18), pale, Vector3(0.0, 3.85, 0.0))

	# Shared foundation rails and status lamps add a little architectural structure
	# to every facility without adding collisions or another lighting pass.
	var foundation_width := 2.0
	if kind in ["command", "warehouse", "hangar", "trade_exchange"]:
		foundation_width = 2.65
	for side in [-1.0, 1.0]:
		var rail := _add_box(parent, Vector3(0.12, 0.28, 1.35), steel, Vector3(side * foundation_width, 0.26, 0.12))
		rail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var marker := _add_box(parent, Vector3(0.36, 0.08, 0.12), hazard, Vector3(side * foundation_width, 0.47, 0.86))
		marker.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var lamp := _add_cylinder(parent, 0.08, 0.18, glass, Vector3(side * foundation_width, 0.66, 0.86))
		lamp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _create_income_beam(parent: Node3D, kind: String, team: int) -> Node3D:
	var beam_root := Node3D.new()
	beam_root.name = "IncomeSignal"
	parent.add_child(beam_root)
	var beam_tint := Color(1.0, 0.70, 0.22) if team == 1 else Color(1.0, 0.52, 0.20)
	var beam_material := _make_material(Color(beam_tint.r, beam_tint.g, beam_tint.b, 0.22), 0.05, 0.18, beam_tint * 0.80)
	beam_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	beam_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if kind == "extractor":
		var core := _add_cylinder(beam_root, 0.18, 7.8, beam_material, Vector3(0.0, 5.4, 0.0))
		core.name = "AlloyIncomeBeam"
		core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for ring_index in range(3):
			var ring := _add_torus(beam_root, 0.72 - float(ring_index) * 0.10, 0.06, beam_material, Vector3(0.0, 2.0 + float(ring_index) * 1.4, 0.0))
			ring.name = "IncomePulseRing_%d" % ring_index
			ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	else:
		for side in [-1.0, 1.0]:
			var core := _add_cylinder(beam_root, 0.11, 5.2, beam_material, Vector3(side * 1.35, 3.5, 0.1))
			core.name = "CreditFlowBeam_%s" % ("L" if side < 0.0 else "R")
			core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var ring := _add_torus(beam_root, 0.48, 0.055, beam_material, Vector3(side * 1.35, 1.0, 0.1))
			ring.name = "CreditFlowRing_%s" % ("L" if side < 0.0 else "R")
	return beam_root


func _refresh_economy_visuals() -> void:
	var pulse_phase := float(Time.get_ticks_msec()) * 0.001
	for building in structures:
		var kind := String(building.get("kind", ""))
		var progress := float(building.get("construction_progress", 1.0))
		var beam := building.get("income_beam") as Node3D
		if is_instance_valid(beam):
			var active := progress >= 0.999
			if kind == "extractor":
				var deposit_index := int(building.get("deposit_index", -1))
				active = active and deposit_index >= 0 and deposit_index < deposit_stock.size() and float(deposit_stock[deposit_index].get("amount", 0.0)) > 0.0
			elif kind == "trade_exchange":
				active = active and credits_income_rate > 0.02
			beam.visible = active
			if active:
				beam.rotation.y = sin(pulse_phase * 0.7) * 0.08
			for child in beam.get_children():
				if child is MeshInstance3D and String(child.name).begins_with("IncomePulseRing_"):
					(child as Node3D).rotation.y = pulse_phase * 0.65
		if kind != "hangar":
			continue
		var facility_key := String(building.get("facility_key", ""))
		var active_aircraft := 0
		for actor in units:
			if int(actor.get("team", 0)) == int(building.get("team", 0)) and bool(actor.get("is_air", false)) and String(actor.get("home_hangar_key", "")) == facility_key:
				active_aircraft += 1
		var queued_aircraft := (building.get("queue", []) as Array).size()
		var capacity := int(building.get("aircraft_capacity", AIRCRAFT_CAPACITY))
		var occupied := mini(capacity, active_aircraft + queued_aircraft)
		var lights: Array = building.get("hangar_slot_lights", [])
		for slot_index in range(lights.size()):
			var light := lights[slot_index] as MeshInstance3D
			if not is_instance_valid(light):
				continue
			var material := light.material_override as StandardMaterial3D
			if material == null:
				continue
			if slot_index < active_aircraft:
				material.albedo_color = Color(0.28, 0.90, 0.70)
				material.emission = Color(0.12, 0.72, 0.52)
			elif slot_index < occupied:
				material.albedo_color = Color(1.0, 0.70, 0.28)
				material.emission = Color(0.88, 0.46, 0.12)
			else:
				material.albedo_color = Color(0.16, 0.34, 0.39)
				material.emission = Color(0.10, 0.30, 0.34)
		var status_label := building.get("hangar_status_label") as Label3D
		if is_instance_valid(status_label):
			status_label.text = ("الجناح الجوي  %d / %d" if FrontlineLocale.current_language == "ar" else "AIR WING  %d / %d") % [occupied, capacity]


func _create_cover_zones() -> void:
	cover_zones.clear()
	var positions: Array[Vector3] = [
		Vector3(-12.5, 0.0, 3.5),
		Vector3(3.5, 0.0, -15.5),
		Vector3(13.5, 0.0, 14.0),
		Vector3(-2.5, 0.0, 22.5)
	]
	for i in range(positions.size()):
		var marker := Node3D.new()
		marker.name = "TacticalCover_%d" % i
		marker.position = positions[i]
		world_root.add_child(marker)
		_add_cylinder(marker, 2.9, 0.08, _make_material(Color(0.19, 0.25, 0.24), 0.05, 1.0), Vector3(0.0, 0.07, 0.0))
		_add_torus(marker, 2.62, 2.51, _make_material(Color(0.49, 0.59, 0.51), 0.08, 0.88, Color(0.06, 0.10, 0.08)), Vector3(0.0, 0.15, 0.0))
		for j in range(3):
			var slab := _add_box(marker, Vector3(0.70, 0.62, 0.54), _make_material(Color(0.25, 0.31, 0.29), 0.0, 0.95), Vector3(-1.0 + float(j) * 1.0, 0.36, 0.1 if j % 2 == 0 else -0.65))
			slab.rotation.y = float(j) * 0.32
		var label := Label3D.new()
		label.text = "COVER"
		label.position = Vector3(0.0, 1.25, 0.0)
		label.font_size = 22
		label.pixel_size = 0.009
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.modulate = Color(0.72, 0.82, 0.75)
		marker.add_child(label)
		cover_zones.append({"position": positions[i], "radius": 3.25, "reduction": 0.14, "node": marker})

func _unit_rules(kind: String) -> Dictionary:
	return UNIT_RULES.get(kind, UNIT_RULES["surveyor"]).duplicate(true)


func _create_health_display(parent: Node3D, height: float, tint: Color) -> Dictionary:
	var root := Node3D.new()
	root.position = Vector3(0.0, height, 0.0)
	root.visible = false
	parent.add_child(root)

	var background := MeshInstance3D.new()
	var background_mesh := BoxMesh.new()
	background_mesh.size = Vector3(1.55, 0.11, 0.10)
	background.mesh = background_mesh
	background.material_override = _make_material(Color(0.025, 0.035, 0.04), 0.0, 0.9)
	root.add_child(background)

	var fill := MeshInstance3D.new()
	var fill_mesh := BoxMesh.new()
	fill_mesh.size = Vector3(1.45, 0.075, 0.12)
	fill.mesh = fill_mesh
	fill.material_override = _make_material(tint, 0.0, 0.75, tint * 0.30)
	fill.position = Vector3(0.0, 0.025, -0.015)
	root.add_child(fill)

	return {"root": root, "fill": fill}


func _update_health_display(actor: Dictionary) -> void:
	var root := actor.get("health_root") as Node3D
	var fill := actor.get("health_fill") as MeshInstance3D
	if not is_instance_valid(root) or not is_instance_valid(fill):
		return
	var maximum := maxf(1.0, float(actor.get("max_hp", 1.0)))
	var ratio := clampf(float(actor.get("hp", maximum)) / maximum, 0.0, 1.0)
	fill.scale.x = maxf(0.015, ratio)
	fill.position.x = -0.72 * (1.0 - ratio)
	root.visible = ratio < 0.995 or float(actor.get("health_show_timer", 0.0)) > 0.0 or bool(actor.get("selected", false))


func _create_unit(team: int, kind: String, at: Vector3, home_hangar_key: String = "") -> void:
	var profile := _unit_rules(kind)
	var node := Node3D.new()
	node.name = "%s_%s" % ["Player" if team == 1 else "Rival", kind]
	node.position = at
	unit_root.add_child(node)
	var visual_root := Node3D.new()
	visual_root.name = "UnitVisual"
	node.add_child(visual_root)

	var faction_color := player_faction_color if team == 1 else RIVAL_COLOR
	var hull := _make_material(Color(0.31, 0.39, 0.40), 0.38, 0.62)
	var dark := _make_material(Color(0.075, 0.10, 0.12), 0.54, 0.62)
	var accent := _make_material(faction_color, 0.28, 0.32, faction_color * 0.42)
	var sensor := _make_material(Color(0.50, 0.76, 0.75), 0.30, 0.22, faction_color * 0.48)
	if team == 1:
		accent.set_meta("frontline_faction_accent", true)

	var scale_factor := 1.0
	var turret_node: Node3D = null
	var cargo_visuals: Node3D = null
	if ["bulwark", "vanguard", "skyguard", "strider"].has(kind) or AIR_UNIT_KINDS.has(kind):
		turret_node = _build_vehicle_visual(visual_root, kind, hull, dark, accent, sensor)
	else:
		if kind == "engineer":
			scale_factor = 1.12
		elif kind == "sentinel":
			scale_factor = 1.14
		elif kind == "aegis":
			scale_factor = 1.08
		_add_box(visual_root, Vector3(1.65, 0.55, 2.1) * scale_factor, hull, Vector3(0.0, 0.62, 0.0))
		_add_box(visual_root, Vector3(1.82, 0.24, 2.22) * scale_factor, dark, Vector3(0.0, 0.36, 0.0))
		_add_box(visual_root, Vector3(1.55, 0.10, 1.6) * scale_factor, accent, Vector3(0.0, 0.92, -0.12))
		_add_box(visual_root, Vector3(0.82, 0.42, 0.82) * scale_factor, hull, Vector3(0.0, 1.05, -0.12))
		_add_cylinder(visual_root, 0.23 * scale_factor, 0.42, sensor, Vector3(0.0, 1.48, -0.12), 0.18 * scale_factor)
		for side in [-1.0, 1.0]:
			for axle in [-0.62, 0.62]:
				var wheel := _add_cylinder(visual_root, 0.38 * scale_factor, 0.22, dark, Vector3(side * 0.88 * scale_factor, 0.38, axle * scale_factor))
				wheel.rotation.z = PI / 2.0
		if kind == "engineer":
			_add_box(visual_root, Vector3(0.30, 0.72, 0.30), sensor, Vector3(0.0, 1.42, 0.68))
			_add_box(visual_root, Vector3(1.10, 0.12, 0.18), accent, Vector3(0.0, 0.95, 0.9))
		elif kind == "surveyor":
			cargo_visuals = Node3D.new()
			cargo_visuals.name = "CargoVisuals"
			cargo_visuals.visible = false
			visual_root.add_child(cargo_visuals)
			_add_box(cargo_visuals, Vector3(0.48, 0.38, 0.46), dark, Vector3(-0.55, 0.88, -0.78))
			_add_box(cargo_visuals, Vector3(0.48, 0.38, 0.46), dark, Vector3(0.55, 0.88, -0.78))
			_add_box(cargo_visuals, Vector3(0.42, 0.07, 0.40), accent, Vector3(-0.55, 1.10, -0.78))
			_add_box(cargo_visuals, Vector3(0.42, 0.07, 0.40), accent, Vector3(0.55, 1.10, -0.78))
		elif kind == "sentinel":
			_add_cylinder(visual_root, 0.58, 0.18, dark, Vector3(0.0, 1.40, -0.18))
			_add_cylinder(visual_root, 0.28, 0.65, accent, Vector3(0.0, 1.74, -0.18), 0.18)
			_add_box(visual_root, Vector3(1.25, 0.16, 0.24), sensor, Vector3(0.0, 1.58, 0.42))
		elif kind == "aegis":
			_add_torus(visual_root, 0.78, 0.10, sensor, Vector3(0.0, 1.52, 0.0))
			_add_cylinder(visual_root, 0.22, 0.90, accent, Vector3(0.0, 1.65, 0.0), 0.16)
			var orb := MeshInstance3D.new()
			var orb_mesh := SphereMesh.new()
			orb_mesh.radius = 0.34
			orb_mesh.height = 0.68
			orb.mesh = orb_mesh
			orb.material_override = _make_material(Color(0.45, 0.92, 0.88), 0.2, 0.2, faction_color * 0.75)
			orb.position = Vector3(0.0, 2.20, 0.0)
			visual_root.add_child(orb)
		else:
			_add_box(visual_root, Vector3(0.10, 0.12, 1.25), accent, Vector3(0.0, 0.45, -1.06))

	if model_fidelity != null and ["surveyor", "engineer", "sentinel", "aegis"].has(kind):
		model_fidelity.call("dress_support_rover", visual_root, kind, hull, dark, accent, sensor)
	elif kind == "ranger" and model_fidelity != null:
		for existing_part in visual_root.get_children():
			existing_part.visible = false
		model_fidelity.call("dress_infantry_squad", visual_root, hull, dark, accent, sensor)

	if visual_root.has_meta("road_wheels"):
		node.set_meta("road_wheels", visual_root.get_meta("road_wheels"))
	if visual_root.has_meta("rotors"):
		node.set_meta("rotors", visual_root.get_meta("rotors"))
	var unit_art_scale := 1.14
	match kind:
		"bulwark":
			unit_art_scale = 1.26
		"vanguard":
			unit_art_scale = 1.22
		"skyguard":
			unit_art_scale = 1.20
		"wraith":
			unit_art_scale = 1.15
		"falcon":
			unit_art_scale = 1.18
		"scout_drone":
			unit_art_scale = 1.02
		"viper_heli":
			unit_art_scale = 1.22
		"medevac_heli":
			unit_art_scale = 1.18
		"ranger":
			unit_art_scale = 1.08
		"strider":
			unit_art_scale = 1.12
		"aegis":
			unit_art_scale = 1.16
		"surveyor":
			unit_art_scale = 1.13
	visual_root.scale = Vector3.ONE * unit_art_scale

	if kind == "wraith":
		node.position.y = 7.4
		scale_factor = 1.55
	elif kind == "falcon":
		node.position.y = 8.3
		scale_factor = 1.38
	elif kind == "scout_drone":
		node.position.y = 5.7
		scale_factor = 0.92
	elif kind == "viper_heli":
		node.position.y = 6.8
		scale_factor = 1.28
	elif kind == "medevac_heli":
		node.position.y = 6.2
		scale_factor = 1.24
	elif kind == "strider":
		scale_factor = 1.12
	elif kind == "bulwark":
		scale_factor = 1.48
	elif kind == "vanguard":
		scale_factor = 1.30
	elif kind == "skyguard":
		scale_factor = 1.28

	var ring_material := _make_material(Color(0.10, 0.43, 1.0), 0.12, 0.30, Color(0.06, 0.28, 1.0))
	var selection_ring := _add_torus(node, 1.45 * scale_factor, 1.34 * scale_factor, ring_material, Vector3(0.0, 0.08, 0.0))
	selection_ring.visible = false
	var health := _create_health_display(node, 2.35 * scale_factor, faction_color)
	var rank_label := Label3D.new()
	rank_label.position = Vector3(0.0, 2.80 * scale_factor, 0.0)
	rank_label.font_size = 24
	rank_label.pixel_size = 0.008
	rank_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	rank_label.modulate = Color(0.92, 0.84, 0.55)
	rank_label.visible = false
	node.add_child(rank_label)

	var unit_max_hp := float(profile["hp"])
	var unit_vision := float(profile["vision"])
	if team == 1:
		unit_vision += doctrine_vision_bonus
	if team == 1 and bool(research_flags["armor"]):
		unit_max_hp *= 1.15
	if team == 1 and bool(research_flags["optics"]):
		unit_vision += 4.0
	var resolved_home_hangar_key := home_hangar_key
	if AIR_UNIT_KINDS.has(kind) and resolved_home_hangar_key.is_empty():
		var nearest_hangar_distance := INF
		for facility in structures:
			if int(facility.get("team", 0)) != team or String(facility.get("kind", "")) != "hangar":
				continue
			var facility_node := facility.get("node") as Node3D
			if not is_instance_valid(facility_node):
				continue
			var candidate_distance := facility_node.position.distance_to(at)
			if candidate_distance < nearest_hangar_distance:
				nearest_hangar_distance = candidate_distance
				resolved_home_hangar_key = String(facility.get("facility_key", ""))
	var actor := {
		"id": int(node.get_instance_id()),
		"node": node,
		"team": team,
		"kind": kind,
		"concealed": false,
		"support_target_id": 0,
		"is_air": AIR_UNIT_KINDS.has(kind),
		"flight_height": 7.4 if kind == "wraith" else (8.3 if kind == "falcon" else (5.7 if kind == "scout_drone" else (6.8 if kind == "viper_heli" else (6.2 if kind == "medevac_heli" else 0.0)))),
		"home_hangar_key": resolved_home_hangar_key,
		"turret_node": turret_node,
		"speed": float(profile["speed"]),
		"capture": float(profile["capture"]),
		"damage": float(profile["damage"]),
		"attack_range": float(profile["range"]),
		"attack_cooldown": float(profile["cooldown"]),
		"attack_timer": 0.35,
		"vision": unit_vision,
		"siege": float(profile["siege"]),
		"shield": float(profile["shield"]),
		"hp": unit_max_hp,
		"max_hp": unit_max_hp,
		"xp": 0.0,
		"rank": 0,
		"goal": at,
		"navigation_path": [],
		"navigation_index": 0,
		"navigation_target": Vector3(INF, 0.0, INF),
		"navigation_revision": -1,
		"repath_timer": 0.0,
		"ai_role": String(rival_tactics.call("role_for_unit", kind, float(profile["capture"]), float(profile["siege"]))) if is_instance_valid(rival_tactics) else ("capture" if float(profile["capture"]) > 0.2 else ("support" if kind == "aegis" else "escort")),
		"ai_objective_site": "",
		"target_unit_id": 0,
		"target_structure_id": 0,
		"target_scan_timer": float(node.get_instance_id() % 7) * 0.035,
		"separation_timer": float(node.get_instance_id() % 4) * 0.035,
		"separation_vector": Vector3.ZERO,
		"repair_target_id": 0,
		"order_mode": "move",
		"ring": selection_ring,
		"rank_label": rank_label,
		"health_root": health["root"],
		"health_fill": health["fill"],
		"health_show_timer": 0.0,
		"selected": false,
		"hold_position": false,
		"attack_move_enabled": false,
		"attack_move_goal": at,
		"gather_state": "idle",
		"gather_deposit_index": -1,
		"gather_timer": 0.0,
		"cargo_alloy": 0.0,
		"cargo_capacity": SUPPLY_CARGO_CAPACITY,
		"cargo_visuals": cargo_visuals,
		"dust_timer": 0.12
	}
	units.append(actor)
	_update_health_display(actor)


func _build_vehicle_visual(node: Node3D, kind: String, hull: Material, dark: Material, accent: Material, sensor: Material) -> Node3D:
	var detail_root := Node3D.new()
	detail_root.name = "VehicleSurfaceDetails"
	node.add_child(detail_root)

	if kind == "falcon":
		_add_box(node, Vector3(0.62, 0.48, 3.55), hull, Vector3(0.0, 0.0, 0.0))
		_add_box(node, Vector3(5.6, 0.16, 1.25), accent, Vector3(0.0, -0.02, 0.05))
		_add_box(node, Vector3(1.55, 0.13, 0.72), dark, Vector3(0.0, 0.08, -1.42))
		_add_box(node, Vector3(1.0, 0.18, 0.66), hull, Vector3(0.0, 0.24, 1.00))
		_add_box(node, Vector3(0.46, 0.32, 0.78), sensor, Vector3(0.0, 0.30, 0.58))
		for side in [-1.0, 1.0]:
			_add_cylinder(node, 0.26, 0.62, dark, Vector3(side * 1.52, -0.10, -0.72), 0.08)
			_add_box(detail_root, Vector3(0.20, 0.12, 0.86), sensor, Vector3(side * 1.52, 0.10, -0.72))
			_add_box(detail_root, Vector3(0.16, 0.12, 0.52), accent, Vector3(side * 2.45, 0.03, 0.24))
		for side in [-1.0, 1.0]:
			var beacon := _add_box(detail_root, Vector3(0.15, 0.12, 0.18), sensor, Vector3(side * 0.45, 0.31, 1.48))
			beacon.name = "NavigationBeacon_%s" % ("L" if side < 0.0 else "R")
		model_fidelity.call("dress_aircraft", detail_root, hull, dark, accent, sensor)
		return null

	if kind == "scout_drone":
		var rotor_parts: Array[MeshInstance3D] = []
		_add_box(node, Vector3(0.78, 0.34, 0.92), hull, Vector3(0.0, 0.0, 0.0))
		_add_box(node, Vector3(0.36, 0.20, 0.48), sensor, Vector3(0.0, 0.13, 0.30))
		var camera_lens := MeshInstance3D.new()
		var camera_lens_mesh := SphereMesh.new()
		camera_lens_mesh.radius = 0.19
		camera_lens_mesh.height = 0.38
		camera_lens.mesh = camera_lens_mesh
		camera_lens.material_override = accent
		camera_lens.position = Vector3(0.0, 0.22, 0.68)
		node.add_child(camera_lens)
		for rotor_x in [-1.0, 1.0]:
			for rotor_z in [-1.0, 1.0]:
				var arm := _add_box(node, Vector3(1.40, 0.10, 0.12), dark, Vector3(rotor_x * 0.62, 0.02, rotor_z * 0.62))
				arm.rotation.y = rotor_x * rotor_z * 0.45
				var rotor := _add_cylinder(node, 0.36, 0.08, accent, Vector3(rotor_x * 1.15, 0.18, rotor_z * 1.15))
				rotor_parts.append(rotor)
				_add_torus(detail_root, 0.38, 0.045, sensor, Vector3(rotor_x * 1.15, 0.18, rotor_z * 1.15))
		_add_box(detail_root, Vector3(0.24, 0.08, 0.30), dark, Vector3(0.0, -0.20, -0.34))
		var drone_mark := _add_box(detail_root, Vector3(0.42, 0.06, 0.18), accent, Vector3(0.0, 0.22, -0.12))
		drone_mark.name = "UnarmedReconMark"
		node.set_meta("rotors", rotor_parts)
		return null

	if kind in ["viper_heli", "medevac_heli"]:
		var rotor_parts: Array[Node3D] = []
		_add_box(node, Vector3(0.96, 0.78, 2.45), hull, Vector3(0.0, 0.05, 0.0))
		_add_box(node, Vector3(0.76, 0.44, 1.05), sensor, Vector3(0.0, 0.32, 0.82))
		_add_box(node, Vector3(0.54, 0.34, 0.60), dark, Vector3(0.0, 0.26, 1.48))
		_add_box(node, Vector3(0.24, 0.24, 2.65), hull, Vector3(0.0, 0.16, -2.05))
		_add_box(node, Vector3(0.56, 0.72, 0.18), accent, Vector3(0.0, 0.46, -3.32))
		_add_box(node, Vector3(1.18, 0.12, 0.34), dark, Vector3(0.0, 0.48, -3.20))
		for side in [-1.0, 1.0]:
			_add_box(node, Vector3(0.16, 0.58, 0.18), dark, Vector3(side * 0.77, -0.38, -0.62))
			_add_box(node, Vector3(0.14, 0.10, 2.90), accent, Vector3(side * 0.90, -0.66, -0.06))
			_add_box(detail_root, Vector3(0.08, 0.22, 0.62), sensor, Vector3(side * 0.50, 0.28, 1.00))
			_add_box(detail_root, Vector3(0.14, 0.08, 0.58), dark, Vector3(side * 0.58, -0.18, -1.02))
		if kind == "medevac_heli":
			_add_box(detail_root, Vector3(0.84, 0.10, 0.72), sensor, Vector3(0.0, 0.49, -0.60))
			_add_box(detail_root, Vector3(0.10, 0.08, 0.60), accent, Vector3(-0.02, 0.56, -0.60))
			_add_box(detail_root, Vector3(0.60, 0.08, 0.12), accent, Vector3(0.0, 0.56, -0.60))
			for side in [-1.0, 1.0]:
				_add_box(detail_root, Vector3(0.28, 0.38, 0.48), sensor, Vector3(side * 0.56, -0.02, -0.68))
		else:
			_add_box(detail_root, Vector3(0.68, 0.16, 0.48), dark, Vector3(0.0, 0.44, -0.60))
			_add_box(detail_root, Vector3(0.42, 0.08, 0.16), accent, Vector3(0.0, 0.54, -0.60))
		var main_rotor := Node3D.new()
		main_rotor.name = "HelicopterMainRotor"
		main_rotor.position = Vector3(0.0, 0.98, -0.08)
		node.add_child(main_rotor)
		_add_cylinder(main_rotor, 0.18, 0.20, dark, Vector3.ZERO)
		_add_box(main_rotor, Vector3(4.5, 0.055, 0.24), accent, Vector3.ZERO)
		_add_box(main_rotor, Vector3(0.24, 0.055, 4.5), dark, Vector3.ZERO)
		_add_box(main_rotor, Vector3(0.48, 0.12, 0.48), sensor, Vector3(0.0, 0.08, 0.0))
		rotor_parts.append(main_rotor)
		node.set_meta("rotors", rotor_parts)
		return null

	if kind == "wraith":
		var rotor_parts: Array[MeshInstance3D] = []
		_add_box(node, Vector3(0.82, 0.62, 3.6), hull, Vector3(0.0, 0.0, 0.0))
		_add_box(node, Vector3(0.52, 0.30, 1.45), sensor, Vector3(0.0, 0.28, 1.22))
		_add_box(node, Vector3(5.4, 0.18, 1.15), accent, Vector3(0.0, -0.04, 0.0))
		_add_box(node, Vector3(1.55, 0.16, 0.68), dark, Vector3(0.0, 0.1, -1.55))
		for side in [-1.0, 1.0]:
			var rotor := _add_cylinder(node, 0.38, 1.15, dark, Vector3(side * 1.8, 0.0, -0.35), 0.38)
			rotor.rotation.x = PI / 2.0
			rotor_parts.append(rotor)
			_add_box(node, Vector3(0.55, 0.48, 1.05), hull, Vector3(side * 1.8, 0.0, -0.25))
			_add_box(node, Vector3(0.16, 0.16, 0.75), sensor, Vector3(side * 1.8, 0.0, 0.18))
			# Surface panels distinguish the VTOL nacelles from the wing.
			_add_box(detail_root, Vector3(0.68, 0.12, 0.72), accent, Vector3(side * 1.8, 0.28, -0.28))
			_add_cylinder(detail_root, 0.24, 0.12, sensor, Vector3(side * 1.8, -0.02, -1.00)).rotation.x = PI / 2.0
			_add_box(detail_root, Vector3(0.18, 0.10, 0.82), dark, Vector3(side * 2.25, 0.04, 0.34))
		_add_box(node, Vector3(0.22, 0.75, 0.58), accent, Vector3(0.0, 0.35, -1.62))
		_add_box(node, Vector3(0.16, 0.22, 0.48), accent, Vector3(-0.8, -0.02, -1.78))
		_add_box(node, Vector3(0.16, 0.22, 0.48), accent, Vector3(0.8, -0.02, -1.78))
		_add_box(detail_root, Vector3(0.70, 0.08, 0.62), dark, Vector3(0.0, 0.10, 0.95))
		_add_box(detail_root, Vector3(0.24, 0.12, 0.95), sensor, Vector3(0.0, 0.23, 1.12))
		_add_box(detail_root, Vector3(0.48, 0.09, 0.62), dark, Vector3(0.0, 0.36, -0.72))
		_add_box(detail_root, Vector3(0.28, 0.07, 0.38), accent, Vector3(0.0, 0.43, -0.72))
		for side in [-1.0, 1.0]:
			var beacon := _add_box(detail_root, Vector3(0.18, 0.15, 0.20), sensor, Vector3(side * 0.38, 0.34, 1.62))
			beacon.name = "NavigationBeacon_%s" % ("L" if side < 0.0 else "R")
		model_fidelity.call("dress_aircraft", detail_root, hull, dark, accent, sensor)
		node.set_meta("rotors", rotor_parts)
		return null

	# Tracked vehicles use visible independent track belts, road wheels and a traversing turret.
	var road_wheels: Array[MeshInstance3D] = []
	var is_light_strider := kind == "strider"
	for side in [-1.0, 1.0]:
		var track := _add_box(node, Vector3(0.34 if is_light_strider else 0.42, 0.58 if is_light_strider else 0.76, 2.72 if is_light_strider else 3.15), dark, Vector3(side * (0.92 if is_light_strider else 1.05), 0.42 if is_light_strider else 0.48, 0.0))
		track.rotation.x = 0.0
		var wheel_count := 4 if is_light_strider else 5
		for wheel_index in range(wheel_count):
			var wheel_z := -0.90 + float(wheel_index) * 0.60 if is_light_strider else -1.18 + float(wheel_index) * 0.58
			var wheel := _add_cylinder(node, 0.25 if is_light_strider else 0.30, 0.16 if is_light_strider else 0.18, dark, Vector3(side * (1.12 if is_light_strider else 1.29), 0.42 if is_light_strider else 0.48, wheel_z))
			wheel.rotation.z = PI / 2.0
			road_wheels.append(wheel)
			_add_cylinder(node, 0.12, 0.20, accent, Vector3(side * 1.40, 0.48, -1.18 + float(wheel_index) * 0.58)).rotation.z = PI / 2.0
		_add_box(detail_root, Vector3(0.15, 0.18, 2.82), accent, Vector3(side * 1.38, 0.91, 0.0))
		_add_box(detail_root, Vector3(0.05, 0.10, 0.62), sensor, Vector3(side * 1.47, 0.78, -0.86))
		_add_box(detail_root, Vector3(0.05, 0.10, 0.62), sensor, Vector3(side * 1.47, 0.78, 0.86))
	node.set_meta("road_wheels", road_wheels)

	# Decorative tread shoes, side armour tiles and maintenance fasteners.
	# These are art-only meshes; movement, hitboxes and balance remain unchanged.
	var tread_material := _make_material(Color(0.13, 0.17, 0.18), 0.36, 0.82)
	var plate_material := _make_material(Color(0.22, 0.29, 0.30), 0.42, 0.72)
	var edge_material := _make_material(Color(0.09, 0.13, 0.15), 0.50, 0.68)
	for side in [-1.0, 1.0]:
		for pad_index in range(8):
			var pad_z := -1.34 + float(pad_index) * 0.38
			var tread_pad := _add_box(detail_root, Vector3(0.075, 0.13, 0.29), tread_material, Vector3(side * 1.275, 0.48, pad_z))
			tread_pad.name = "TreadPad_%s_%02d" % ["L" if side < 0.0 else "R", pad_index]
		for panel_index in range(3):
			var panel_z := -0.75 + float(panel_index) * 0.78
			var armour_panel := _add_box(detail_root, Vector3(0.14, 0.43, 0.68), plate_material, Vector3(side * 1.13, 0.98, panel_z))
			armour_panel.name = "ArmourTile_%s_%02d" % ["L" if side < 0.0 else "R", panel_index]
			var panel_seam := _add_box(detail_root, Vector3(0.035, 0.055, 0.56), edge_material, Vector3(side * 1.215, 1.10, panel_z))
			panel_seam.name = "ArmourSeam_%s_%02d" % ["L" if side < 0.0 else "R", panel_index]
			for bolt_side in [-1.0, 1.0]:
				var fastener := _add_cylinder(detail_root, 0.045, 0.045, sensor, Vector3(side * 1.225, 0.86, panel_z + bolt_side * 0.23))
				fastener.rotation.z = PI / 2.0
				fastener.name = "PanelFastener_%s_%02d" % ["L" if side < 0.0 else "R", panel_index]

	# Roof maintenance covers, cooling louvers and protected navigation lights.
	var service_hatch := _add_box(detail_root, Vector3(0.68, 0.10, 0.56), edge_material, Vector3(-0.58, 1.23, -0.46))
	service_hatch.name = "ServiceHatch"
	_add_box(detail_root, Vector3(0.48, 0.045, 0.34), plate_material, Vector3(-0.58, 1.30, -0.46))
	for vent_index in range(4):
		var vent := _add_box(detail_root, Vector3(0.48, 0.035, 0.075), edge_material, Vector3(0.62, 1.24, -1.46 + float(vent_index) * 0.15))
		vent.name = "CoolingLouver_%02d" % vent_index
	for side in [-1.0, 1.0]:
		var running_light := _add_box(detail_root, Vector3(0.22, 0.14, 0.15), sensor, Vector3(side * 0.76, 1.06, 1.78))
		running_light.name = "NavigationLight_%s" % ("L" if side < 0.0 else "R")
		var tow_point := _add_cylinder(detail_root, 0.09, 0.12, edge_material, Vector3(side * 0.90, 0.50, -1.82))
		tow_point.rotation.x = PI / 2.0

	_add_box(node, Vector3(1.78, 0.60, 2.85) if is_light_strider else Vector3(2.12, 0.72, 3.55), hull, Vector3(0.0, 0.68 if is_light_strider else 0.78, 0.0))
	_add_box(node, Vector3(1.72, 0.16, 0.92) if is_light_strider else Vector3(1.92, 0.18, 1.12), accent, Vector3(0.0, 1.00 if is_light_strider else 1.20, -0.90 if is_light_strider else -1.10))
	_add_box(node, Vector3(1.6, 0.22, 0.35), sensor, Vector3(0.0, 1.18, 1.62))
	var glacis := _add_box(detail_root, Vector3(1.78, 0.22, 0.58), accent, Vector3(0.0, 0.94, 1.56))
	glacis.rotation.x = -0.28
	_add_box(detail_root, Vector3(1.48, 0.10, 0.18), dark, Vector3(0.0, 1.04, 1.82))
	for side in [-1.0, 1.0]:
		_add_cylinder(detail_root, 0.12, 0.12, sensor, Vector3(side * 0.78, 0.92, 1.80)).rotation.x = PI / 2.0
		_add_box(detail_root, Vector3(0.34, 0.16, 0.72), dark, Vector3(side * 0.70, 1.22, -1.22))
		_add_box(detail_root, Vector3(0.12, 0.14, 0.58), accent, Vector3(side * 0.70, 1.32, -1.22))

	var turret := Node3D.new()
	turret.name = "WeaponTurret"
	turret.position = Vector3(0.0, 1.18 if is_light_strider else 1.30, -0.10)
	node.add_child(turret)
	_add_cylinder(turret, 0.60 if is_light_strider else 0.78, 0.28 if is_light_strider else 0.32, dark, Vector3(0.0, 0.05, 0.0))
	if kind == "strider":
		_add_box(turret, Vector3(0.92, 0.38, 1.05), accent, Vector3(0.0, 0.35, 0.0))
		_add_box(turret, Vector3(0.34, 0.14, 1.35), dark, Vector3(0.0, 0.48, 0.72))
		_add_cylinder(turret, 0.12, 0.18, sensor, Vector3(0.0, 0.64, -0.46))
	elif kind == "skyguard":
		_add_box(turret, Vector3(1.45, 0.52, 1.05), hull, Vector3(0.0, 0.40, 0.0))
		for side in [-1.0, 1.0]:
			_add_box(turret, Vector3(0.36, 0.34, 1.65), accent, Vector3(side * 0.62, 0.62, 0.10))
			_add_box(turret, Vector3(0.16, 0.16, 1.25), sensor, Vector3(side * 0.62, 0.65, 0.18))
		_add_cylinder(turret, 0.10, 0.85, sensor, Vector3(0.0, 0.90, -0.36), 0.04)
		var radar_mount := _add_cylinder(detail_root, 0.07, 0.72, dark, Vector3(0.0, 1.76, -0.65))
		radar_mount.rotation.x = 0.12
		_add_box(detail_root, Vector3(1.08, 0.07, 0.12), sensor, Vector3(0.0, 2.12, -0.65))
		_add_box(detail_root, Vector3(0.22, 0.16, 0.22), accent, Vector3(0.0, 1.90, -0.65))
	else:
		var scale := 1.0 if kind == "vanguard" else 1.22
		_add_box(turret, Vector3(1.65, 0.64, 1.72) * scale, accent if kind == "vanguard" else hull, Vector3(0.0, 0.42, 0.0))
		_add_cylinder(turret, 0.27 * scale, 0.50, hull, Vector3(0.0, 0.72, 0.0))
		_add_box(turret, Vector3(0.25, 0.28, 2.15 * scale), dark, Vector3(0.0, 0.68, 1.42 * scale))
		_add_cylinder(turret, 0.16 * scale, 0.20, sensor, Vector3(0.0, 0.68, 2.48 * scale))
		for side in [-1.0, 1.0]:
			_add_box(turret, Vector3(0.28 * scale, 0.44 * scale, 0.78 * scale), dark, Vector3(side * 0.78 * scale, 0.40 * scale, -0.18))
			_add_box(turret, Vector3(0.12, 0.13, 0.35), sensor, Vector3(side * 0.82 * scale, 0.60 * scale, 0.42))
		_add_cylinder(turret, 0.14 * scale, 0.18, accent, Vector3(0.0, 0.88 * scale, -0.62 * scale))
		if kind == "bulwark":
			_add_box(turret, Vector3(1.9, 0.24, 0.42), dark, Vector3(0.0, 0.94, -0.62))
			for side in [-1.0, 1.0]:
				_add_box(turret, Vector3(0.26, 0.55, 0.38), accent, Vector3(side * 0.76, 0.82, -0.45))
				_add_box(detail_root, Vector3(0.22, 0.46, 1.05), accent, Vector3(side * 1.20, 1.02, -0.08))
		elif kind == "vanguard":
			_add_box(turret, Vector3(1.30, 0.12, 0.36), sensor, Vector3(0.0, 1.03, -0.58))
	model_fidelity.call("dress_tracked_vehicle", detail_root, kind, hull, dark, accent, sensor)
	model_fidelity.call("dress_tracked_turret", turret, kind, hull, dark, accent, sensor)
	return turret


func _spawn_hit_flash(at: Vector3, tint: Color) -> void:
	var flash := MeshInstance3D.new()
	var flash_mesh := SphereMesh.new()
	flash_mesh.radius = 0.30
	flash_mesh.height = 0.60
	flash.mesh = flash_mesh
	flash.material_override = _make_material(tint, 0.05, 0.22, tint * 0.9)
	flash.position = at + Vector3(0.0, 1.0, 0.0)
	world_root.add_child(flash)
	get_tree().create_timer(0.14).timeout.connect(flash.queue_free)


func _award_unit_xp(actor: Dictionary, amount: float) -> void:
	actor["xp"] = float(actor.get("xp", 0.0)) + amount
	var previous_rank := int(actor.get("rank", 0))
	var thresholds := [0.0, 80.0, 210.0, 390.0]
	var rank := previous_rank
	while rank < 3 and float(actor["xp"]) >= float(thresholds[rank + 1]):
		rank += 1
	actor["rank"] = rank
	if rank != previous_rank:
		var label := actor["rank_label"] as Label3D
		label.text = "I" if rank == 1 else ("II" if rank == 2 else "III")
		label.visible = true
		hud_status.text = FrontlineLocale.text_for("status.unit_rank") % [_unit_display_name(String(actor["kind"])), rank]
		_refresh_hud()


func _unit_damage_multiplier(attacker_kind: String, target_kind: String, target_is_structure: bool = false) -> float:
	if attacker_kind in ["scout_drone", "medevac_heli"]:
		return 0.0
	if attacker_kind == "viper_heli" and target_is_structure:
		return 0.0
	if target_is_structure:
		if attacker_kind in ["skyguard", "falcon"]:
			return 0.0
		if attacker_kind == "bulwark":
			return 2.15
		if attacker_kind == "vanguard":
			return 1.30
		if attacker_kind == "wraith":
			return 0.48
		return 0.55 if attacker_kind == "sentinel" else 0.12
	if attacker_kind == "skyguard":
		return 1.85 if AIR_UNIT_KINDS.has(target_kind) else 0.0
	if attacker_kind == "falcon":
		return 1.45 if AIR_UNIT_KINDS.has(target_kind) else 0.0
	if AIR_UNIT_KINDS.has(target_kind) and attacker_kind != "wraith":
		return 0.0
	if attacker_kind == "viper_heli" and target_kind in ["bulwark", "vanguard", "strider"]:
		return 1.22
	if attacker_kind == "sentinel" and (target_kind == "surveyor" or target_kind == "engineer"):
		return 1.28
	if attacker_kind == "sentinel" and target_kind == "bulwark":
		return 0.78
	if attacker_kind == "bulwark" and target_kind == "aegis":
		return 0.82
	if attacker_kind == "vanguard" and target_kind == "bulwark":
		return 1.18
	return 1.0


func _can_target_unit(attacker: Dictionary, target: Dictionary) -> bool:
	var attacker_kind := String(attacker.get("kind", ""))
	var target_is_air := bool(target.get("is_air", AIR_UNIT_KINDS.has(String(target.get("kind", "")))))
	if attacker_kind in ["skyguard", "falcon"]:
		return target_is_air
	if attacker_kind == "medevac_heli":
		return false
	if attacker_kind == "viper_heli":
		return not target_is_air
	if target_is_air:
		return attacker_kind == "wraith"
	return true


func _damage_reduction_at(target_node: Node3D, target_team: int) -> float:
	var reduction := 0.0
	for ally in units:
		if int(ally["team"]) != target_team or String(ally["kind"]) != "aegis":
			continue
		var ally_node := ally["node"] as Node3D
		if not is_instance_valid(ally_node):
			continue
		var distance := Vector2(ally_node.position.x - target_node.position.x, ally_node.position.z - target_node.position.z).length()
		if distance <= 7.5:
			reduction = maxf(reduction, float(ally["shield"]))
	for zone in cover_zones:
		var cover_position: Vector3 = zone["position"]
		var cover_distance := Vector2(cover_position.x - target_node.position.x, cover_position.z - target_node.position.z).length()
		if cover_distance <= float(zone["radius"]):
			reduction += float(zone["reduction"])
	return clampf(reduction, 0.0, 0.42)

func _find_unit_by_id(unit_id: int) -> Dictionary:
	if unit_id <= 0:
		return {}
	for actor in units:
		var node := actor.get("node") as Node3D
		if is_instance_valid(node) and int(node.get_instance_id()) == unit_id:
			return actor
	return {}


func _find_structure_by_id(structure_id: int) -> Dictionary:
	if structure_id <= 0:
		return {}
	for building in structures:
		var node := building.get("node") as Node3D
		if is_instance_valid(node) and int(node.get_instance_id()) == structure_id:
			return building
	return {}


func _unit_visible_to_team(actor: Dictionary, viewer_team: int) -> bool:
	var actor_team := int(actor.get("team", 0))
	if actor_team == viewer_team:
		return true
	var actor_node := actor.get("node") as Node3D
	if not is_instance_valid(actor_node):
		return false
	if not bool(actor.get("concealed", false)):
		return _team_can_see_position(viewer_team, actor_node.position)
	if viewer_team == 1 and scan_timer > 0.0:
		return true
	for detector in units:
		if int(detector.get("team", 0)) != viewer_team:
			continue
		var detector_node := detector.get("node") as Node3D
		if not is_instance_valid(detector_node):
			continue
		var detector_kind := String(detector.get("kind", ""))
		var unit_detection_radius := 6.0
		if detector_kind == "scout_drone":
			unit_detection_radius = 13.0
		elif detector_kind in ["surveyor", "falcon", "medevac_heli"]:
			unit_detection_radius = 9.0
		var distance := Vector2(detector_node.position.x - actor_node.position.x, detector_node.position.z - actor_node.position.z).length()
		if distance <= unit_detection_radius:
			return true
	for building in structures:
		if int(building.get("team", 0)) != viewer_team:
			continue
		var building_node := building.get("node") as Node3D
		if not is_instance_valid(building_node):
			continue
		var building_detection_radius := 5.0 if String(building.get("kind", "")) == "bastion" else 3.5
		if Vector2(building_node.position.x - actor_node.position.x, building_node.position.z - actor_node.position.z).length() <= building_detection_radius:
			return true
	return false


func _nearest_enemy_unit(actor: Dictionary, max_distance: float) -> Dictionary:
	var actor_node := actor.get("node") as Node3D
	if not is_instance_valid(actor_node):
		return {}
	var best: Dictionary = {}
	var best_distance := max_distance
	for candidate in units:
		if int(candidate["team"]) == int(actor["team"]):
			continue
		if not _can_target_unit(actor, candidate):
			continue
		var candidate_node := candidate.get("node") as Node3D
		if not is_instance_valid(candidate_node):
			continue
		if not _unit_visible_to_team(candidate, int(actor["team"])):
			continue
		var distance := Vector2(candidate_node.position.x - actor_node.position.x, candidate_node.position.z - actor_node.position.z).length()
		if distance < best_distance:
			best_distance = distance
			best = candidate
	return best


func _nearest_enemy_structure(actor: Dictionary, max_distance: float) -> Dictionary:
	var actor_node := actor.get("node") as Node3D
	if not is_instance_valid(actor_node):
		return {}
	var best: Dictionary = {}
	var best_distance := max_distance
	for building in structures:
		if int(building["team"]) == int(actor["team"]):
			continue
		var building_node := building.get("node") as Node3D
		if not is_instance_valid(building_node):
			continue
		if not _team_can_see_position(int(actor["team"]), building_node.position):
			continue
		var distance := Vector2(building_node.position.x - actor_node.position.x, building_node.position.z - actor_node.position.z).length()
		if distance < best_distance:
			best_distance = distance
			best = building
	return best


func _apply_unit_damage(target: Dictionary, raw_damage: float, attacker: Dictionary = {}) -> void:
	var target_node := target.get("node") as Node3D
	if not is_instance_valid(target_node):
		return
	var mitigation := _damage_reduction_at(target_node, int(target["team"]))
	var damage := maxf(1.0, raw_damage * (1.0 - mitigation))
	target["hp"] = maxf(0.0, float(target["hp"]) - damage)
	target["health_show_timer"] = 3.0
	_update_health_display(target)
	_spawn_hit_flash(target_node.position, PLAYER_COLOR if int(target["team"]) == -1 else RIVAL_COLOR)
	if float(target["hp"]) <= 0.0:
		_destroy_unit(target, attacker)


func _apply_structure_damage(target: Dictionary, raw_damage: float, attacker: Dictionary = {}) -> void:
	var target_node := target.get("node") as Node3D
	if not is_instance_valid(target_node):
		return
	target["hp"] = maxf(0.0, float(target["hp"]) - maxf(1.0, raw_damage))
	target["health_show_timer"] = 3.0
	_update_health_display(target)
	_spawn_hit_flash(target_node.position + Vector3(0.0, 1.7, 0.0), PLAYER_COLOR if int(target["team"]) == -1 else RIVAL_COLOR)
	if float(target["hp"]) <= 0.0:
		_destroy_structure(target, attacker)


func _destroy_unit(target: Dictionary, attacker: Dictionary = {}) -> void:
	var target_node := target.get("node") as Node3D
	if not is_instance_valid(target_node):
		return
	if int(target.get("team", 1)) == 1:
		player_units_lost += 1
	else:
		rival_units_lost += 1
	var target_id := int(target_node.get_instance_id())
	for i in range(selected_units.size() - 1, -1, -1):
		var selected_node := selected_units[i].get("node") as Node3D
		if not is_instance_valid(selected_node) or int(selected_node.get_instance_id()) == target_id:
			selected_units.remove_at(i)
	for group_key in ["1", "2", "3", "4"]:
		var group_members: Array = control_groups[group_key]
		for i in range(group_members.size() - 1, -1, -1):
			var member_node := group_members[i].get("node") as Node3D
			if not is_instance_valid(member_node) or int(member_node.get_instance_id()) == target_id:
				group_members.remove_at(i)
	for i in range(units.size() - 1, -1, -1):
		var node := units[i].get("node") as Node3D
		if is_instance_valid(node) and int(node.get_instance_id()) == target_id:
			units.remove_at(i)
			break
	for actor in units:
		if int(actor.get("target_unit_id", 0)) == target_id:
			actor["target_unit_id"] = 0
			if bool(actor.get("attack_move_enabled", false)):
				actor["order_mode"] = "attack_move"
				actor["goal"] = actor["attack_move_goal"]
			else:
				actor["order_mode"] = "hold" if bool(actor.get("hold_position", false)) else "move"
				if bool(actor.get("hold_position", false)):
					actor["goal"] = actor["node"].position
	if attacker.has("node"):
		_award_unit_xp(attacker, 60.0)
	if is_instance_valid(battle_fx):
		battle_fx.call("explosion", target_node.global_position, 1.12 if not bool(target.get("is_air", false)) else 0.88, bool(target.get("is_air", false)))
	target_node.queue_free()
	hud_status.text = FrontlineLocale.text_for("status.unit_disabled") % _unit_display_name(String(target.get("kind", "surveyor")))
	_refresh_hud()


func _destroy_structure(target: Dictionary, attacker: Dictionary = {}) -> void:
	var target_node := target.get("node") as Node3D
	if not is_instance_valid(target_node):
		return
	var target_id := int(target_node.get_instance_id())
	for i in range(structures.size() - 1, -1, -1):
		var node := structures[i].get("node") as Node3D
		if is_instance_valid(node) and int(node.get_instance_id()) == target_id:
			structures.remove_at(i)
			break
	for actor in units:
		if int(actor.get("target_structure_id", 0)) == target_id:
			actor["target_structure_id"] = 0
			if bool(actor.get("attack_move_enabled", false)):
				actor["order_mode"] = "attack_move"
				actor["goal"] = actor["attack_move_goal"]
			else:
				actor["order_mode"] = "hold" if bool(actor.get("hold_position", false)) else "move"
				if bool(actor.get("hold_position", false)):
					actor["goal"] = actor["node"].position
		if int(actor.get("repair_target_id", 0)) == target_id:
			actor["repair_target_id"] = 0
	if attacker.has("node"):
		_award_unit_xp(attacker, 90.0)
	if is_instance_valid(battle_fx):
		battle_fx.call("explosion", target_node.global_position, 1.75, false)
	_rebuild_navigation()
	target_node.queue_free()
	hud_status.text = FrontlineLocale.text_for("status.structure_disabled") % _structure_display_name(String(target.get("kind", "command")))
	_refresh_hud()


func _spawn_projectile(attacker: Dictionary, target: Dictionary, is_structure: bool, damage: float) -> void:
	var attacker_node := attacker.get("node") as Node3D
	var target_node := target.get("node") as Node3D
	if not is_instance_valid(attacker_node) or not is_instance_valid(target_node):
		return
	var attacker_kind := String(attacker.get("kind", "sentinel"))
	var tint := Color(0.42, 0.82, 1.0)
	var radius := 0.12
	var speed := 42.0
	if attacker_kind == "bulwark" or attacker_kind == "vanguard":
		tint = Color(1.0, 0.70, 0.30)
		radius = 0.22 if attacker_kind == "bulwark" else 0.17
		speed = 34.0
	elif attacker_kind in ["skyguard", "wraith", "falcon"]:
		tint = Color(1.0, 0.43, 0.22) if attacker_kind == "skyguard" else (Color(0.40, 0.92, 0.94) if attacker_kind == "falcon" else Color(0.35, 0.88, 1.0))
		radius = 0.22
		speed = 23.0 if attacker_kind == "wraith" else 27.0
	var mesh_node := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 10
	mesh.rings = 6
	mesh_node.mesh = mesh
	mesh_node.material_override = _make_material(tint, 0.18, 0.24, tint * 0.82)
	mesh_node.position = attacker_node.position + Vector3(0.0, 2.0 if bool(attacker.get("is_air", false)) else 1.25, 0.0)
	world_root.add_child(mesh_node)
	projectiles.append({
		"node": mesh_node,
		"target_id": int(target_node.get_instance_id()),
		"is_structure": is_structure,
		"damage": damage,
		"attacker_id": int(attacker_node.get_instance_id()),
		"speed": speed
	})
	_animate_vehicle_recoil(attacker)
	if is_instance_valid(battle_fx):
		battle_fx.call("play_weapon", attacker_node.global_position + Vector3(0.0, 1.2 if not bool(attacker.get("is_air", false)) else 0.0, 0.0), attacker_kind)


func _update_projectiles(delta: float) -> void:
	for i in range(projectiles.size() - 1, -1, -1):
		var shot: Dictionary = projectiles[i]
		var projectile_node := shot.get("node") as Node3D
		if not is_instance_valid(projectile_node):
			projectiles.remove_at(i)
			continue
		var target: Dictionary = _find_structure_by_id(int(shot["target_id"])) if bool(shot["is_structure"]) else _find_unit_by_id(int(shot["target_id"]))
		if target.is_empty() or float(target.get("hp", 0.0)) <= 0.0:
			projectile_node.queue_free()
			projectiles.remove_at(i)
			continue
		var target_node := target.get("node") as Node3D
		if not is_instance_valid(target_node):
			projectile_node.queue_free()
			projectiles.remove_at(i)
			continue
		var target_height := 1.55 if bool(shot["is_structure"]) else (1.25 if not bool(target.get("is_air", false)) else 0.0)
		var destination := target_node.position + Vector3(0.0, target_height, 0.0)
		var direction := destination - projectile_node.position
		var distance := direction.length()
		var travel := float(shot["speed"]) * delta
		if distance <= maxf(0.28, travel):
			var attacker := _find_unit_by_id(int(shot["attacker_id"]))
			if is_instance_valid(battle_fx):
				battle_fx.call("impact", destination, float(shot["damage"]) >= 22.0)
			if bool(shot["is_structure"]):
				_apply_structure_damage(target, float(shot["damage"]), attacker)
			else:
				_apply_unit_damage(target, float(shot["damage"]), attacker)
			projectile_node.queue_free()
			projectiles.remove_at(i)
		elif distance > 0.001:
			projectile_node.position += direction.normalized() * travel


func _aim_vehicle_weapon(actor: Dictionary, target_position: Vector3, delta: float) -> void:
	var turret := actor.get("turret_node") as Node3D
	var actor_node := actor.get("node") as Node3D
	if not is_instance_valid(turret) or not is_instance_valid(actor_node):
		return
	var direction := target_position - actor_node.global_position
	var desired_yaw := atan2(direction.x, direction.z) - actor_node.rotation.y
	turret.rotation.y = lerp_angle(turret.rotation.y, desired_yaw, minf(1.0, delta * 8.0))


func _animate_vehicle_recoil(actor: Dictionary) -> void:
	var turret := actor.get("turret_node") as Node3D
	if not is_instance_valid(turret):
		return
	if turret.has_meta("recoil_tween"):
		var previous: Variant = turret.get_meta("recoil_tween")
		if previous is Tween and (previous as Tween).is_running():
			(previous as Tween).kill()
	var base_z := float(turret.get_meta("recoil_base_z")) if turret.has_meta("recoil_base_z") else turret.position.z
	turret.set_meta("recoil_base_z", base_z)
	var tween := turret.create_tween()
	tween.tween_property(turret, "position:z", base_z - 0.14, 0.045)
	tween.tween_property(turret, "position:z", base_z, 0.13)
	turret.set_meta("recoil_tween", tween)


func _update_combat(delta: float) -> void:
	for i in range(units.size() - 1, -1, -1):
		var actor: Dictionary = units[i]
		var actor_node := actor.get("node") as Node3D
		if not is_instance_valid(actor_node):
			continue
		actor["health_show_timer"] = maxf(0.0, float(actor.get("health_show_timer", 0.0)) - delta)
		_update_health_display(actor)
		if float(actor.get("damage", 0.0)) <= 0.0:
			continue

		var target_unit := _find_unit_by_id(int(actor.get("target_unit_id", 0)))
		if target_unit.is_empty() or int(target_unit.get("team", int(actor["team"])) ) == int(actor["team"]) or float(target_unit.get("hp", 0.0)) <= 0.0:
			actor["target_unit_id"] = 0
			target_unit = {}

		var target_building := _find_structure_by_id(int(actor.get("target_structure_id", 0)))
		if target_building.is_empty() or int(target_building.get("team", int(actor["team"]))) == int(actor["team"]) or float(target_building.get("hp", 0.0)) <= 0.0:
			actor["target_structure_id"] = 0
			target_building = {}

		if target_unit.is_empty() and target_building.is_empty() and String(actor.get("order_mode", "move")) != "stop":
			var scan_timer := maxf(0.0, float(actor.get("target_scan_timer", 0.0)) - delta)
			if scan_timer <= 0.0:
				# Spread enemy searches over time instead of scanning the field every frame.
				actor["target_scan_timer"] = 0.24 + float(actor_node.get_instance_id() % 5) * 0.035
				var seek_range := float(actor["attack_range"]) + 2.0 if bool(actor.get("hold_position", false)) else maxf(float(actor["attack_range"]) + 2.0, float(actor["vision"]))
				var acquired := _nearest_enemy_unit(actor, seek_range)
				if not acquired.is_empty():
					target_unit = acquired
					var acquired_node := acquired["node"] as Node3D
					actor["target_unit_id"] = int(acquired_node.get_instance_id())
					actor["target_structure_id"] = 0
					actor["order_mode"] = "attack"
				elif float(actor.get("siege", 0.0)) >= 1.5:
					var building := _nearest_enemy_structure(actor, float(actor["vision"]) + 1.0)
					if not building.is_empty():
						target_building = building
						var building_node := building["node"] as Node3D
						actor["target_structure_id"] = int(building_node.get_instance_id())
						actor["order_mode"] = "attack"
			else:
				actor["target_scan_timer"] = scan_timer

		if not target_unit.is_empty():
			var target_node := target_unit["node"] as Node3D
			if not is_instance_valid(target_node):
				actor["target_unit_id"] = 0
				continue
			var distance := Vector2(target_node.position.x - actor_node.position.x, target_node.position.z - actor_node.position.z).length()
			if distance > float(actor["attack_range"]):
				if bool(actor.get("hold_position", false)):
					actor["target_unit_id"] = 0
					actor["goal"] = actor_node.position
					continue
				actor["goal"] = target_node.position
			else:
				actor["goal"] = actor_node.position
				_aim_vehicle_weapon(actor, target_node.position + Vector3(0.0, 1.0, 0.0), delta)
				actor["attack_timer"] = float(actor["attack_timer"]) - delta
				if float(actor["attack_timer"]) <= 0.0:
					var rank_bonus := 1.0 + float(actor.get("rank", 0)) * 0.12
					if int(actor["team"]) == 1 and signal_surge_timer > 0.0:
						rank_bonus *= 1.12
					var multiplier := _unit_damage_multiplier(String(actor["kind"]), String(target_unit["kind"]))
					if multiplier > 0.0:
						_spawn_projectile(actor, target_unit, false, float(actor["damage"]) * rank_bonus * multiplier)
					actor["attack_timer"] = float(actor["attack_cooldown"])
			continue

		if not target_building.is_empty():
			var building_node := target_building["node"] as Node3D
			if not is_instance_valid(building_node):
				actor["target_structure_id"] = 0
				continue
			var distance_to_building := Vector2(building_node.position.x - actor_node.position.x, building_node.position.z - actor_node.position.z).length()
			if distance_to_building > float(actor["attack_range"]):
				if bool(actor.get("hold_position", false)):
					actor["target_structure_id"] = 0
					actor["goal"] = actor_node.position
					continue
				actor["goal"] = building_node.position
			else:
				actor["goal"] = actor_node.position
				_aim_vehicle_weapon(actor, building_node.position + Vector3(0.0, 1.6, 0.0), delta)
				actor["attack_timer"] = float(actor["attack_timer"]) - delta
				if float(actor["attack_timer"]) <= 0.0:
					var rank_bonus := 1.0 + float(actor.get("rank", 0)) * 0.12
					if int(actor["team"]) == 1 and signal_surge_timer > 0.0:
						rank_bonus *= 1.12
					var multiplier := _unit_damage_multiplier(String(actor["kind"]), String(target_building["kind"]), true)
					if multiplier > 0.0:
						_spawn_projectile(actor, target_building, true, float(actor["damage"]) * rank_bonus * multiplier)
					actor["attack_timer"] = float(actor["attack_cooldown"])


func _update_building_defense(delta: float) -> void:
	for building in structures:
		if String(building["kind"]) != "bastion":
			continue
		building["attack_timer"] = float(building["attack_timer"]) - delta
		if float(building["attack_timer"]) > 0.0:
			continue
		var building_node := building["node"] as Node3D
		if not is_instance_valid(building_node):
			continue
		var best: Dictionary = {}
		var best_distance := 10.5
		for actor in units:
			if int(actor["team"]) == int(building["team"]) or bool(actor.get("is_air", false)):
				continue
			var actor_node := actor["node"] as Node3D
			if not is_instance_valid(actor_node):
				continue
			if not _team_can_see_position(int(building["team"]), actor_node.position):
				continue
			var distance := Vector2(actor_node.position.x - building_node.position.x, actor_node.position.z - building_node.position.z).length()
			if distance < best_distance:
				best_distance = distance
				best = actor
		if not best.is_empty():
			_apply_unit_damage(best, 13.0, {})
			building["attack_timer"] = 1.65
		else:
			building["attack_timer"] = 0.35


func _update_support_actions(delta: float) -> void:
	for actor in units:
		if String(actor["kind"]) != "engineer" or int(actor.get("repair_target_id", 0)) <= 0:
			continue
		var actor_node := actor["node"] as Node3D
		if not is_instance_valid(actor_node):
			continue
		var building := _find_structure_by_id(int(actor["repair_target_id"]))
		if building.is_empty() or int(building["team"]) != int(actor["team"]):
			actor["repair_target_id"] = 0
			continue
		var building_node := building["node"] as Node3D
		if not is_instance_valid(building_node) or float(building["hp"]) >= float(building["max_hp"]):
			actor["repair_target_id"] = 0
			continue
		var distance := Vector2(building_node.position.x - actor_node.position.x, building_node.position.z - actor_node.position.z).length()
		if distance > 3.8:
			actor["goal"] = building_node.position + Vector3(2.6, 0.0, 0.0)
		else:
			actor["goal"] = actor_node.position
			var available := float(resources["energy"]) if int(actor["team"]) == 1 else enemy_resources
			if available >= 1.0:
				building["hp"] = minf(float(building["max_hp"]), float(building["hp"]) + 21.0 * delta)
				building["health_show_timer"] = 1.2
				if int(actor["team"]) == 1:
					resources["energy"] = maxf(0.0, float(resources["energy"]) - 1.1 * delta)
				else:
					enemy_resources = maxf(0.0, enemy_resources - 1.1 * delta)
				_update_health_display(building)

	for medic in units:
		if String(medic.get("kind", "")) != "medevac_heli":
			continue
		var medic_node := medic.get("node") as Node3D
		if not is_instance_valid(medic_node):
			continue
		var best_patient: Dictionary = {}
		var best_distance := 15.0
		for ally in units:
			if ally == medic or int(ally.get("team", 0)) != int(medic.get("team", 0)):
				continue
			var ally_node := ally.get("node") as Node3D
			if not is_instance_valid(ally_node):
				continue
			var missing_health := float(ally.get("max_hp", 0.0)) - float(ally.get("hp", 0.0))
			if missing_health < 2.0:
				continue
			var distance := Vector2(ally_node.position.x - medic_node.position.x, ally_node.position.z - medic_node.position.z).length()
			if distance < best_distance:
				best_distance = distance
				best_patient = ally
		if best_patient.is_empty():
			medic["support_target_id"] = 0
			continue
		var patient_node := best_patient.get("node") as Node3D
		if not is_instance_valid(patient_node):
			continue
		medic["support_target_id"] = int(best_patient.get("id", 0))
		if best_distance > 2.8:
			medic["goal"] = patient_node.position + Vector3(2.1, 0.0, 0.0)
			medic["order_mode"] = "support"
		else:
			medic["goal"] = medic_node.position
			best_patient["hp"] = minf(float(best_patient.get("max_hp", 0.0)), float(best_patient.get("hp", 0.0)) + 15.0 * delta)
			best_patient["health_show_timer"] = 1.0
			_update_health_display(best_patient)


func _player_can_see_position(point: Vector3) -> bool:
	if scan_timer > 0.0:
		return true
	for actor in units:
		if int(actor["team"]) != 1:
			continue
		var node := actor["node"] as Node3D
		if not is_instance_valid(node):
			continue
		var distance := Vector2(node.position.x - point.x, node.position.z - point.z).length()
		if distance <= float(actor["vision"]):
			return true
	for building in structures:
		if int(building["team"]) != 1:
			continue
		var node := building["node"] as Node3D
		if not is_instance_valid(node):
			continue
		var distance := Vector2(node.position.x - point.x, node.position.z - point.z).length()
		if distance <= float(building["vision"]):
			return true
	for site in sites:
		if int(site["owner"]) == 1:
			var node := site["node"] as Node3D
			if Vector2(node.position.x - point.x, node.position.z - point.z).length() <= 11.0:
				return true
	return false


func _team_can_see_position(team: int, point: Vector3) -> bool:
	if team == 1:
		return _player_can_see_position(point)
	for actor in units:
		if int(actor["team"]) != team:
			continue
		var node := actor["node"] as Node3D
		if not is_instance_valid(node):
			continue
		if Vector2(node.position.x - point.x, node.position.z - point.z).length() <= float(actor["vision"]):
			return true
	for building in structures:
		if int(building["team"]) != team:
			continue
		var node := building["node"] as Node3D
		if not is_instance_valid(node):
			continue
		if Vector2(node.position.x - point.x, node.position.z - point.z).length() <= float(building["vision"]):
			return true
	for site in sites:
		if int(site["owner"]) == team:
			var node := site["node"] as Node3D
			if Vector2(node.position.x - point.x, node.position.z - point.z).length() <= 11.0:
				return true
	return false



func _create_fog_shroud() -> void:
	if is_instance_valid(fog_shroud_instance):
		return
	fog_explored_tiles.clear()
	fog_explored_tiles.resize(FOG_GRID_COUNT * FOG_GRID_COUNT)
	fog_mask_image = Image.create(FOG_GRID_COUNT, FOG_GRID_COUNT, false, Image.FORMAT_R8)
	fog_mask_image.fill(Color(0.72, 0.0, 0.0, 1.0))
	fog_mask_texture = ImageTexture.create_from_image(fog_mask_image)
	fog_unknown_material = ShaderMaterial.new()
	fog_unknown_material.shader = load("res://shaders/soft_fog_of_war.gdshader") as Shader
	fog_unknown_material.set_shader_parameter("fog_mask", fog_mask_texture)
	var fog_mesh := PlaneMesh.new()
	fog_mesh.size = Vector2(MAP_LIMIT * 2.0, MAP_LIMIT * 2.0)
	fog_shroud_instance = MeshInstance3D.new()
	fog_shroud_instance.name = "SoftFogOfWar"
	fog_shroud_instance.mesh = fog_mesh
	fog_shroud_instance.material_override = fog_unknown_material
	fog_shroud_instance.position = Vector3(0.0, 0.105, 0.0)
	fog_shroud_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	world_root.add_child(fog_shroud_instance)
	for index in range(fog_explored_tiles.size()):
		fog_explored_tiles[index] = false


func _reset_fog_exploration() -> void:
	for index in range(fog_explored_tiles.size()):
		fog_explored_tiles[index] = false
	if is_instance_valid(fog_mask_image) and is_instance_valid(fog_mask_texture):
		fog_mask_image.fill(Color(0.72, 0.0, 0.0, 1.0))
		fog_mask_texture.update(fog_mask_image)


func _fog_cell_index_for(point: Vector3) -> int:
	var x := int(floor((point.x + MAP_LIMIT) / FOG_CELL_SIZE))
	var z := int(floor((point.z + MAP_LIMIT) / FOG_CELL_SIZE))
	if x < 0 or z < 0 or x >= FOG_GRID_COUNT or z >= FOG_GRID_COUNT:
		return -1
	return x * FOG_GRID_COUNT + z


func _has_been_explored(point: Vector3) -> bool:
	if scan_timer > 0.0 or fog_explored_tiles.is_empty():
		return _player_can_see_position(point)
	var index := _fog_cell_index_for(point)
	return index >= 0 and index < fog_explored_tiles.size() and (fog_explored_tiles[index] or _player_can_see_position(point))


func _prepare_frontier_survey() -> void:
	# Leave one Command Post, one Workshop, two Surveyors and one Engineer.
	# The player rebuilds power and extraction before scaling the base.
	var kept_command := false
	var kept_workshop := false
	for index in range(structures.size() - 1, -1, -1):
		var building: Dictionary = structures[index]
		if int(building.get("team", 0)) != 1:
			continue
		var kind := String(building.get("kind", ""))
		if kind == "command" and not kept_command:
			kept_command = true
			continue
		if kind == "workshop" and not kept_workshop:
			kept_workshop = true
			continue
		var building_node := building.get("node") as Node3D
		if is_instance_valid(building_node):
			building_node.queue_free()
		structures.remove_at(index)
	var kept_surveyors := 0
	var kept_engineer := false
	for index in range(units.size() - 1, -1, -1):
		var actor: Dictionary = units[index]
		if int(actor.get("team", 0)) != 1:
			continue
		var kind := String(actor.get("kind", ""))
		if kind == "surveyor" and kept_surveyors < 2:
			kept_surveyors += 1
			continue
		if kind == "engineer" and not kept_engineer:
			kept_engineer = true
			continue
		var actor_node := actor.get("node") as Node3D
		if is_instance_valid(actor_node):
			actor_node.queue_free()
		units.remove_at(index)
	resources["alloy"] = 260.0
	resources["energy"] = 130.0
	_clear_selection()


func _prepare_training_scenario() -> void:
	# Keep one Command Hub for each team so the match's world assumptions remain valid.
	var kept_player_command := false
	var kept_rival_command := false
	for index in range(structures.size() - 1, -1, -1):
		var building: Dictionary = structures[index]
		var team := int(building.get("team", 0))
		var kind := String(building.get("kind", ""))
		var keep_building := false
		if team == 1 and kind == "command" and not kept_player_command:
			kept_player_command = true
			keep_building = true
		elif team == -1 and kind == "command" and not kept_rival_command:
			kept_rival_command = true
			keep_building = true
		if keep_building:
			continue
		var building_node := building.get("node") as Node3D
		if is_instance_valid(building_node):
			building_node.queue_free()
		structures.remove_at(index)

	var kept_engineer := false
	for index in range(units.size() - 1, -1, -1):
		var actor: Dictionary = units[index]
		var keep_actor := (
			int(actor.get("team", 0)) == 1
			and String(actor.get("kind", "")) == "engineer"
			and not kept_engineer
		)
		if keep_actor:
			kept_engineer = true
			continue
		var actor_node := actor.get("node") as Node3D
		if is_instance_valid(actor_node):
			actor_node.queue_free()
		units.remove_at(index)

	resources["alloy"] = 900.0
	resources["energy"] = 560.0
	enemy_resources = 0.0
	mission_opening_seconds = 999999.0
	match_time_limit = 999999.0
	player_hold = 0.0
	rival_hold = 0.0
	_clear_selection()
	_rebuild_navigation()


func _find_training_actor(kind: String) -> Dictionary:
	for actor in units:
		if int(actor.get("team", 0)) == 1 and String(actor.get("kind", "")) == kind:
			return actor
	return {}


func _find_training_structure(building_id: int) -> Dictionary:
	for building in structures:
		if int(building.get("team", 0)) == 1 and int(building.get("id", -1)) == building_id:
			return building
	return {}


func _build_tutorial_overlay() -> void:
	tutorial_panel = PanelContainer.new()
	tutorial_panel.name = "InteractiveTrainingPanel"
	tutorial_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	tutorial_panel.offset_left = -320.0
	tutorial_panel.offset_right = 320.0
	tutorial_panel.offset_top = 160.0
	tutorial_panel.offset_bottom = 390.0
	tutorial_panel.z_index = 90
	tutorial_panel.visible = false
	tutorial_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	tutorial_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.025, 0.075, 0.075, 0.97), 16, Color(0.28, 0.76, 0.65, 0.92)))
	ui_root.add_child(tutorial_panel)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 7)
	tutorial_panel.add_child(content)

	tutorial_progress = _make_label("tutorial.progress", 12, Color(0.52, 0.83, 0.77))
	content.add_child(tutorial_progress)

	var speech_row := HBoxContainer.new()
	speech_row.name = "CommanderSpeechRow"
	speech_row.add_theme_constant_override("separation", 10)
	content.add_child(speech_row)
	var guide_portrait := TextureRect.new()
	guide_portrait.name = "TrainingCommanderPortrait"
	guide_portrait.texture = load("res://assets/branding/frontline_guide_character.jpg") as Texture2D
	guide_portrait.custom_minimum_size = Vector2(76.0, 82.0)
	guide_portrait.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	guide_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	guide_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	guide_portrait.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	guide_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	speech_row.add_child(guide_portrait)
	var speech_panel := PanelContainer.new()
	speech_panel.name = "CommanderSpeechBubble"
	speech_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	speech_panel.add_theme_stylebox_override("panel", _panel_style(UI_PAPER_LIGHT, 10, UI_BORDER))
	speech_row.add_child(speech_panel)
	var speech_content := VBoxContainer.new()
	speech_content.add_theme_constant_override("separation", 2)
	speech_panel.add_child(speech_content)
	var speaker_label := _make_label("tutorial.speaker", 11, UI_GOLD)
	speaker_label.name = "TrainingCommanderName"
	speech_content.add_child(speaker_label)
	tutorial_title = Label.new()
	tutorial_title.name = "TrainingStepTitle"
	tutorial_title.add_theme_font_size_override("font_size", 17)
	tutorial_title.add_theme_color_override("font_color", UI_INK)
	tutorial_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	speech_content.add_child(tutorial_title)
	tutorial_body = Label.new()
	tutorial_body.name = "TrainingStepBody"
	tutorial_body.add_theme_font_size_override("font_size", 14)
	tutorial_body.add_theme_color_override("font_color", UI_INK)
	tutorial_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tutorial_body.custom_minimum_size = Vector2(0.0, 54.0)
	speech_content.add_child(tutorial_body)

	tutorial_hint = _make_label("tutorial.auto_advance_hint", 14, Color(0.86, 0.78, 0.55))
	tutorial_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tutorial_hint.custom_minimum_size = Vector2(0.0, 26.0)
	content.add_child(tutorial_hint)

	tutorial_arrow = Label.new()
	tutorial_arrow.name = "TrainingDirectionArrow"
	tutorial_arrow.text = "▼"
	tutorial_arrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tutorial_arrow.add_theme_font_size_override("font_size", 22)
	tutorial_arrow.add_theme_color_override("font_color", PLAYER_COLOR)
	content.add_child(tutorial_arrow)
	var arrow_tween := create_tween().set_loops()
	arrow_tween.tween_property(tutorial_arrow, "modulate:a", 0.38, 0.55)
	arrow_tween.tween_property(tutorial_arrow, "modulate:a", 1.0, 0.55)

	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 8)
	content.add_child(buttons)
	tutorial_skip_button = Button.new()
	tutorial_skip_button.text = FrontlineLocale.text_for("tutorial.skip")
	tutorial_skip_button.set_meta("frontline_translation_key", "tutorial.skip")
	tutorial_skip_button.custom_minimum_size = Vector2(150.0, 42.0)
	tutorial_skip_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tutorial_skip_button.pressed.connect(_leave_training_to_operations)
	buttons.add_child(tutorial_skip_button)

	tutorial_next_button = Button.new()
	tutorial_next_button.text = FrontlineLocale.text_for("tutorial.begin")
	tutorial_next_button.set_meta("frontline_translation_key", "tutorial.begin")
	tutorial_next_button.custom_minimum_size = Vector2(170.0, 42.0)
	tutorial_next_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tutorial_next_button.pressed.connect(_on_tutorial_next_pressed)
	buttons.add_child(tutorial_next_button)


func _on_tutorial_next_pressed() -> void:
	if not training_mode:
		return
	if training_step == 0:
		_set_tutorial_step(1)
	elif training_step == 19:
		_set_tutorial_step(20)
	elif training_step >= 22:
		_leave_training_to_operations()


func _set_tutorial_step(step: int) -> void:
	if not training_mode or not is_instance_valid(tutorial_panel):
		return
	training_step = clampi(step, 0, TUTORIAL_STEP_TITLE_KEYS.size() - 1)
	tutorial_panel.visible = true
	tutorial_progress.text = (
		FrontlineLocale.text_for("tutorial.complete_progress")
		if training_step >= 22
		else (FrontlineLocale.text_for("tutorial.progress") % [mini(training_step + 1, 22), 22])
	)
	tutorial_title.text = FrontlineLocale.text_for(String(TUTORIAL_STEP_TITLE_KEYS[training_step]))
	tutorial_body.text = FrontlineLocale.text_for(String(TUTORIAL_STEP_BODY_KEYS[training_step]))
	FrontlineAudio.play_ui_confirm()
	var is_complete := training_step >= 22
	tutorial_next_button.visible = training_step == 0 or training_step == 19 or is_complete
	tutorial_next_button.text = FrontlineLocale.text_for("tutorial.continue" if training_step >= 19 else "tutorial.begin")
	tutorial_skip_button.visible = not is_complete
	tutorial_arrow.visible = [2, 5, 8, 12].has(training_step)
	_highlight_tutorial_action("")
	_clear_training_target()

	match training_step:
		1:
			var engineer := _find_training_actor("engineer")
			_set_training_target(engineer.get("node") as Node3D)
		2:
			_highlight_tutorial_action("action.generator")
		5:
			_highlight_tutorial_action("action.extractor")
		8:
			_highlight_tutorial_action("action.workshop")
		11:
			var workshop := _find_training_structure(training_workshop_id)
			_set_training_target(workshop.get("node") as Node3D)
		12:
			_highlight_tutorial_action("action.surveyor")
		14:
			for actor in units:
				if int(actor.get("id", -1)) == training_target_unit_id:
					_set_training_target(actor.get("node") as Node3D)
					break
		16:
			_highlight_tutorial_action("action.gather")
		17:
			for deposit in deposit_stock:
				if float(deposit.get("amount", 0.0)) > 0.0:
					_set_training_target(deposit.get("node") as Node3D)
					break
		18:
			var surveyor := _find_training_actor("surveyor")
			_set_training_target(surveyor.get("node") as Node3D)
		20:
			training_target_site_name = ""
			for site in sites:
				if int(site.get("owner", 0)) == 0:
					training_target_site_name = String(site.get("name", ""))
					_set_training_target(site.get("node") as Node3D)
					break
		21:
			for site in sites:
				if String(site.get("name", "")) == training_target_site_name:
					_set_training_target(site.get("node") as Node3D)
					break


func _highlight_tutorial_action(action_key: String) -> void:
	if not is_instance_valid(command_tabs):
		return
	for page in command_tabs.get_children():
		for node in page.find_children("*", "Button", true, false):
			var button := node as Button
			if button.has_meta("frontline_normal_style"):
				button.add_theme_stylebox_override("normal", button.get_meta("frontline_normal_style"))
	if action_key.is_empty():
		return
	var current_page := command_tabs.get_child(command_tabs.current_tab)
	for node in current_page.find_children("*", "Button", true, false):
		var button := node as Button
		if String(button.get_meta("frontline_translation_key", "")) == action_key:
			button.add_theme_stylebox_override("normal", _panel_style(Color(0.10, 0.30, 0.24, 1.0), 10, PLAYER_COLOR))
			button.add_theme_stylebox_override("focus", _panel_style(Color(0.10, 0.30, 0.24, 1.0), 10, PLAYER_COLOR))
			return


func _set_training_target(target: Node3D) -> void:
	_clear_training_target()
	if not is_instance_valid(target) or not is_instance_valid(world_root):
		return
	tutorial_target_node = target
	tutorial_marker = Node3D.new()
	tutorial_marker.name = "TrainingWorldMarker"
	world_root.add_child(tutorial_marker)
	var marker_material := _make_material(Color(0.17, 0.90, 0.69), 0.16, 0.32, Color(0.12, 0.76, 0.58))
	_add_torus(tutorial_marker, 2.0, 1.72, marker_material, Vector3(0.0, 0.16, 0.0))
	var arrow := Label3D.new()
	arrow.text = "▼"
	arrow.position = Vector3(0.0, 5.2, 0.0)
	arrow.font_size = 34
	arrow.pixel_size = 0.012
	arrow.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	arrow.modulate = Color(0.40, 1.0, 0.79)
	tutorial_marker.add_child(arrow)
	_update_training_marker()


func _update_training_marker() -> void:
	if is_instance_valid(tutorial_marker) and is_instance_valid(tutorial_target_node):
		tutorial_marker.global_position = tutorial_target_node.global_position


func _clear_training_target() -> void:
	tutorial_target_node = null
	if is_instance_valid(tutorial_marker):
		tutorial_marker.queue_free()
	tutorial_marker = null


func _on_training_structure_completed(building: Dictionary) -> void:
	if not training_mode:
		return
	var kind := String(building.get("kind", ""))
	if training_step == 4 and kind == "generator":
		_set_tutorial_step(5)
	elif training_step == 7 and kind == "extractor":
		_set_tutorial_step(8)
	elif training_step == 10 and kind == "workshop":
		training_workshop_id = int(building.get("id", -1))
		_set_tutorial_step(11)


func _leave_training_to_operations() -> void:
	if not training_mode:
		return
	training_mode = false
	training_step = -1
	training_workshop_id = -1
	training_target_unit_id = -1
	training_target_site_name = ""
	_clear_training_target()
	if is_instance_valid(tutorial_panel):
		tutorial_panel.visible = false
	operation_active = false
	match_finished = false
	_set_paused(false)
	if is_instance_valid(camera):
		camera.current = false
	if is_instance_valid(menu_camera):
		menu_camera.current = true
	if is_instance_valid(start_screen):
		start_screen.visible = true
	if is_instance_valid(menu_overlay):
		menu_overlay.queue_free()
		menu_overlay = null
	_build_main_menu()
	if is_instance_valid(menu_overlay):
		menu_overlay.visible = false
	FrontlineAudio.play_menu_music()


func _update_fog_of_war() -> void:
	if is_instance_valid(fog_mask_image) and is_instance_valid(fog_mask_texture):
		for x in range(FOG_GRID_COUNT):
			for z in range(FOG_GRID_COUNT):
				var index := x * FOG_GRID_COUNT + z
				var center := Vector3(-MAP_LIMIT + (float(x) + 0.5) * FOG_CELL_SIZE, 0.0, -MAP_LIMIT + (float(z) + 0.5) * FOG_CELL_SIZE)
				var alpha := 0.16
				if _player_can_see_position(center):
					fog_explored_tiles[index] = true
					alpha = 0.0
				elif fog_explored_tiles[index]:
					alpha = 0.045
				fog_mask_image.set_pixel(x, z, Color(alpha, 0.0, 0.0, 1.0))
		fog_mask_texture.update(fog_mask_image)
	for actor in units:
		if int(actor["team"]) == 1:
			continue
		var node := actor["node"] as Node3D
		if is_instance_valid(node):
			node.visible = _unit_visible_to_team(actor, 1)
	for building in structures:
		if int(building["team"]) == 1:
			continue
		var node := building["node"] as Node3D
		if is_instance_valid(node):
			node.visible = _player_can_see_position(node.position)
	for site in sites:
		var site_node := site.get("node") as Node3D
		if is_instance_valid(site_node):
			site_node.visible = true
	for deposit in deposit_stock:
		var deposit_node := deposit.get("node") as Node3D
		if is_instance_valid(deposit_node):
			deposit_node.visible = _has_been_explored(deposit_node.position)



func _perform_research(upgrade: String) -> void:
	if match_finished:
		return
	var has_lab := false
	for building in structures:
		if int(building["team"]) == 1 and String(building["kind"]) == "research_lab":
			has_lab = true
			break
	if not has_lab:
		hud_status.text = FrontlineLocale.text_for("status.research_lab_required")
		return
	if not research_flags.has(upgrade) or bool(research_flags[upgrade]):
		hud_status.text = FrontlineLocale.text_for("status.doctrine_invalid")
		return
	var costs := {
		"armor": [150.0, 100.0],
		"optics": [105.0, 145.0],
		"logistics": [180.0, 85.0]
	}
	var cost: Array = costs[upgrade]
	if float(resources["alloy"]) < float(cost[0]) or float(resources["energy"]) < float(cost[1]):
		hud_status.text = FrontlineLocale.text_for("status.doctrine_funds")
		return
	resources["alloy"] = float(resources["alloy"]) - float(cost[0])
	resources["energy"] = float(resources["energy"]) - float(cost[1])
	research_flags[upgrade] = true
	if upgrade == "armor":
		for actor in units:
			if int(actor["team"]) != 1:
				continue
			var old_max := float(actor["max_hp"])
			var new_max := old_max * 1.15
			actor["max_hp"] = new_max
			actor["hp"] = minf(new_max, float(actor["hp"]) + old_max * 0.15)
			actor["health_show_timer"] = 1.5
			_update_health_display(actor)
	elif upgrade == "optics":
		for actor in units:
			if int(actor["team"]) == 1:
				actor["vision"] = float(actor["vision"]) + 4.0
	elif upgrade == "logistics":
		hud_status.text = FrontlineLocale.text_for("status.logistics_researched")
	hud_status.text = FrontlineLocale.text_for("status.doctrine_researched") % upgrade.to_upper()
	_refresh_hud()


func _activate_signal_surge() -> void:
	if signal_surge_cooldown > 0.0:
		hud_status.text = FrontlineLocale.text_for("status.signal_cooldown") % ceili(signal_surge_cooldown)
		return
	var relays := 0
	for site in sites:
		if int(site["owner"]) == 1:
			relays += 1
	if relays < 1:
		hud_status.text = FrontlineLocale.text_for("status.relay_required")
		return
	if float(resources["energy"]) < 95.0:
		hud_status.text = FrontlineLocale.text_for("status.signal_energy")
		return
	resources["energy"] = float(resources["energy"]) - 95.0
	signal_surge_timer = 12.0
	signal_surge_cooldown = 60.0
	hud_status.text = FrontlineLocale.text_for("status.signal_active")
	_refresh_hud()


func _issue_hold_order() -> void:
	if selected_units.is_empty():
		hud_status.text = FrontlineLocale.text_for("status.hold_select")
		return
	for actor in selected_units:
		actor["target_unit_id"] = 0
		actor["target_structure_id"] = 0
		actor["repair_target_id"] = 0
		actor["gather_state"] = "idle"
		actor["gather_deposit_index"] = -1
		actor["attack_move_enabled"] = false
		actor["hold_position"] = true
		actor["attack_move_goal"] = actor["node"].position
		actor["order_mode"] = "hold"
		actor["goal"] = actor["node"].position
	hud_status.text = FrontlineLocale.text_for("status.hold_set")
	_refresh_hud()


func _toggle_conceal_order() -> void:
	var rangers: Array[Dictionary] = []
	for actor in selected_units:
		if String(actor.get("kind", "")) == "ranger" and int(actor.get("team", 0)) == 1:
			rangers.append(actor)
	if rangers.is_empty():
		hud_status.text = FrontlineLocale.text_for("status.conceal_select")
		return
	var turn_on := false
	for actor in rangers:
		if not bool(actor.get("concealed", false)):
			turn_on = true
			break
	for actor in rangers:
		var node := actor.get("node") as Node3D
		if not is_instance_valid(node):
			continue
		actor["concealed"] = turn_on
		actor["target_unit_id"] = 0
		actor["target_structure_id"] = 0
		actor["repair_target_id"] = 0
		actor["gather_state"] = "idle"
		actor["gather_deposit_index"] = -1
		actor["attack_move_enabled"] = false
		actor["hold_position"] = turn_on
		actor["order_mode"] = "conceal" if turn_on else "hold"
		actor["goal"] = node.position
	if turn_on:
		hud_status.text = FrontlineLocale.text_for("status.concealed_on") % rangers.size()
	else:
		hud_status.text = FrontlineLocale.text_for("status.concealed_off") % rangers.size()
	_update_fog_of_war()
	_refresh_hud()


func _issue_stop_order() -> void:
	if selected_units.is_empty():
		return
	for actor in selected_units:
		actor["target_unit_id"] = 0
		actor["target_structure_id"] = 0
		actor["repair_target_id"] = 0
		actor["attack_move_enabled"] = false
		actor["hold_position"] = true
		actor["order_mode"] = "stop"
		actor["goal"] = actor["node"].position
	hud_status.text = FrontlineLocale.text_for("status.stopped")
	_refresh_hud()


func _toggle_mobile_selection_mode() -> void:
	mobile_selection_mode = not mobile_selection_mode
	if mobile_selection_mode:
		attack_target_mode = false
		pending_mobile_group_save = false
		attack_move_mode = false
		rally_mode = false
		gather_target_mode = false
		hud_status.text = FrontlineLocale.text_for("status.mobile_select_enabled")
	else:
		hud_status.text = FrontlineLocale.text_for("status.mobile_camera_enabled")
	_refresh_mobile_control_ui()


func _set_mobile_camera_mode() -> void:
	mobile_selection_mode = false
	attack_target_mode = false
	pending_mobile_group_save = false
	attack_move_mode = false
	rally_mode = false
	gather_target_mode = false
	_refresh_mobile_control_ui()
	hud_status.text = FrontlineLocale.text_for("status.mobile_camera_enabled")


func _arm_attack_target_mode() -> void:
	if selected_units.is_empty():
		hud_status.text = FrontlineLocale.text_for("status.attack_move_select")
		return
	attack_target_mode = true
	mobile_selection_mode = false
	pending_mobile_group_save = false
	attack_move_mode = false
	rally_mode = false
	gather_target_mode = false
	placement_mode = ""
	_refresh_mobile_control_ui()
	hud_status.text = FrontlineLocale.text_for("status.mobile_attack_mode")


func _toggle_mobile_group_save() -> void:
	if selected_units.is_empty():
		pending_mobile_group_save = false
		_refresh_mobile_control_ui()
		hud_status.text = FrontlineLocale.text_for("status.mobile_group_empty")
		return
	pending_mobile_group_save = not pending_mobile_group_save
	_refresh_mobile_control_ui()
	if pending_mobile_group_save:
		hud_status.text = FrontlineLocale.text_for("status.mobile_group_choose") % selected_units.size()
	else:
		hud_status.text = FrontlineLocale.text_for("status.group_need_units") % "1"


func _on_mobile_group_slot(group_key: String) -> void:
	if not control_groups.has(group_key):
		return
	if pending_mobile_group_save:
		pending_mobile_group_save = false
		_assign_control_group(group_key)
	elif _mobile_control_group_live_count(group_key) == 0:
		hud_status.text = FrontlineLocale.text_for("status.mobile_group_slot_empty") % group_key
	else:
		_recall_control_group(group_key)
	_refresh_mobile_control_ui()


func _mobile_control_group_live_count(group_key: String) -> int:
	var count := 0
	for actor in control_groups.get(group_key, []):
		if not actor is Dictionary or not units.has(actor):
			continue
		var node := actor.get("node") as Node3D
		if is_instance_valid(node) and int(actor.get("team", -1)) == 1:
			count += 1
	return count


func _refresh_mobile_control_ui() -> void:
	if is_instance_valid(mobile_select_mode_button):
		mobile_select_mode_button.button_pressed = mobile_selection_mode
	if is_instance_valid(mobile_camera_mode_button):
		mobile_camera_mode_button.button_pressed = not mobile_selection_mode
	if is_instance_valid(mobile_attack_button):
		mobile_attack_button.button_pressed = attack_target_mode
	if is_instance_valid(mobile_group_save_button):
		mobile_group_save_button.button_pressed = pending_mobile_group_save
	for group_key in mobile_group_buttons:
		var group_button := mobile_group_buttons[group_key] as Button
		if not is_instance_valid(group_button):
			continue
		var live_count := _mobile_control_group_live_count(String(group_key))
		group_button.text = "%s · %d" % [String(group_key), live_count]
		group_button.tooltip_text = FrontlineLocale.text_for("mobile.group_slot_hint") % [String(group_key), live_count]


func _issue_attack_move_order() -> void:
	if selected_units.is_empty():
		hud_status.text = FrontlineLocale.text_for("status.attack_move_select")
		return
	attack_target_mode = false
	attack_move_mode = true
	placement_mode = ""
	rally_mode = false
	_refresh_mobile_control_ui()
	hud_status.text = FrontlineLocale.text_for("status.attack_move_mode")
	_refresh_hud()

func _activate_scan_pulse() -> void:
	if scan_cooldown > 0.0:
		hud_status.text = FrontlineLocale.text_for("status.radar_cooldown") % ceili(scan_cooldown)
		return
	var player_sites := 0
	for site in sites:
		if int(site["owner"]) == 1:
			player_sites += 1
	if player_sites < 1:
		hud_status.text = FrontlineLocale.text_for("status.radar_relay")
		return
	if float(resources["energy"]) < 75.0:
		hud_status.text = FrontlineLocale.text_for("status.radar_energy")
		return
	resources["energy"] = float(resources["energy"]) - 75.0
	scan_timer = 9.0
	scan_cooldown = 48.0
	_update_fog_of_war()
	hud_status.text = FrontlineLocale.text_for("status.radar_active")
	_refresh_hud()


func _cycle_formation() -> void:
	if formation_mode == "LINE":
		formation_mode = "COLUMN"
	elif formation_mode == "COLUMN":
		formation_mode = "WEDGE"
	else:
		formation_mode = "LINE"
	if is_instance_valid(formation_button):
		formation_button.text = FrontlineLocale.text_for("action.formation") + "  /  " + FrontlineLocale.text_for("formation." + formation_mode.to_lower())
	hud_status.text = FrontlineLocale.text_for("status.formation_set") % FrontlineLocale.text_for("formation." + formation_mode.to_lower())
	_refresh_hud()


func _issue_attack_order(target: Dictionary) -> void:
	if selected_units.is_empty():
		return
	var target_node := target.get("node") as Node3D
	if not is_instance_valid(target_node):
		return
	var assigned := 0
	for actor in selected_units:
		if float(actor.get("damage", 0.0)) <= 0.0 or not _can_target_unit(actor, target):
			continue
		actor["target_unit_id"] = int(target_node.get_instance_id())
		actor["target_structure_id"] = 0
		actor["repair_target_id"] = 0
		actor["concealed"] = false
		actor["gather_state"] = "idle"
		actor["gather_deposit_index"] = -1
		actor["hold_position"] = false
		actor["attack_move_enabled"] = false
		actor["order_mode"] = "attack"
		actor["goal"] = target_node.position
		assigned += 1
	if assigned > 0:
		_show_order_marker(target_node.position, "ATTACK", Color(0.96, 0.25, 0.18))
		hud_status.text = FrontlineLocale.text_for("status.attack_order") % assigned
	else:
		hud_status.text = FrontlineLocale.text_for("status.attack_no_target")
	_refresh_hud()


func _issue_structure_attack(target: Dictionary) -> void:
	if selected_units.is_empty():
		return
	var target_node := target.get("node") as Node3D
	if not is_instance_valid(target_node):
		return
	var assigned := 0
	for actor in selected_units:
		if float(actor.get("damage", 0.0)) <= 0.0 or String(actor.get("kind", "")) == "skyguard":
			continue
		actor["target_unit_id"] = 0
		actor["target_structure_id"] = int(target_node.get_instance_id())
		actor["repair_target_id"] = 0
		actor["concealed"] = false
		actor["hold_position"] = false
		actor["attack_move_enabled"] = false
		actor["order_mode"] = "attack"
		actor["goal"] = target_node.position
		assigned += 1
	if assigned > 0:
		_show_order_marker(target_node.position, "STRUCTURE", Color(0.96, 0.25, 0.18))
		hud_status.text = FrontlineLocale.text_for("status.structure_attack") % assigned
	else:
		hud_status.text = FrontlineLocale.text_for("status.combat_select")
	_refresh_hud()


func _issue_repair_order(target: Dictionary) -> void:
	if String(target.get("kind", "")) == "command":
		hud_status.text = FrontlineLocale.text_for("status.command_core_no_repair")
		_refresh_hud()
		return
	var target_node := target.get("node") as Node3D
	if not is_instance_valid(target_node):
		return
	var assigned := 0
	for actor in selected_units:
		if String(actor["kind"]) != "engineer":
			continue
		actor["repair_target_id"] = int(target_node.get_instance_id())
		actor["hold_position"] = false
		actor["attack_move_enabled"] = false
		actor["target_unit_id"] = 0
		actor["target_structure_id"] = 0
		actor["order_mode"] = "repair"
		actor["goal"] = target_node.position + Vector3(2.6, 0.0, 0.0)
		assigned += 1
	if assigned > 0:
		hud_status.text = FrontlineLocale.text_for("status.repair_order") % assigned
	else:
		hud_status.text = FrontlineLocale.text_for("status.repair_select")
	_refresh_hud()


func _award_capture_xp(site_position: Vector3, team: int) -> void:
	for actor in units:
		if int(actor["team"]) != team:
			continue
		var node := actor["node"] as Node3D
		if not is_instance_valid(node):
			continue
		var distance := Vector2(node.position.x - site_position.x, node.position.z - site_position.z).length()
		if distance <= SITE_RADIUS + 1.5:
			_award_unit_xp(actor, 22.0)


func _create_unit_dummy_anchor() -> void:
	pass


func _build_main_menu() -> void:
	menu_overlay = load("res://scripts/frontline_menu.gd").new() as Control
	menu_overlay.name = "FrontlineMainMenu"
	ui_root.add_child(menu_overlay)
	menu_overlay.connect("deploy_requested", _start_operation)
	menu_overlay.connect("training_requested", _open_training_from_start)
	menu_overlay.connect("sound_changed", _set_audio_enabled)
	menu_overlay.connect("ui_sound_requested", _play_ui_feedback)
	_set_audio_enabled(bool(menu_overlay.call("is_sound_enabled")))


func _start_operation(selected_mission: String = "relay_belt", selected_map: String = "relay_plateau", selected_doctrine: String = "atlas_logistics", selected_difficulty: String = "standard") -> void:
	if layout_edit_mode:
		_cancel_structure_layout_edit(false)
	training_mode = _training_launch_pending
	training_step = -1
	training_workshop_id = -1
	training_target_unit_id = -1
	training_target_site_name = ""
	command_context_override_page = -1
	operation_active = true
	autosave_timer = 0.0
	if is_instance_valid(menu_camera):
		menu_camera.current = false
	camera.current = true
	if is_instance_valid(menu_overlay):
		menu_overlay.queue_free()
		menu_overlay = null
	var profile: Dictionary = mission_director.call("get_mission", selected_mission)
	_apply_map_visuals(selected_map)
	_apply_map_layout(selected_map)
	active_command_profile = selected_doctrine if ["atlas_logistics", "northwatch_recon", "bastion_engineering"].has(selected_doctrine) else "atlas_logistics"
	active_ai_difficulty = selected_difficulty if ["easy", "standard", "advanced"].has(selected_difficulty) else "standard"
	doctrine_income_multiplier = 1.0
	doctrine_vision_bonus = 0.0
	doctrine_build_cost_multiplier = 1.0
	command_power_cooldown = 0.0
	ion_cascade_cooldown = 0.0
	rapid_fabrication_timer = 0.0
	match active_command_profile:
		"atlas_logistics":
			doctrine_income_multiplier = 1.12
			player_faction_color = Color(0.12, 0.76, 0.92)
		"northwatch_recon":
			doctrine_vision_bonus = 2.5
			player_faction_color = Color(0.30, 0.78, 0.48)
		"bastion_engineering":
			doctrine_build_cost_multiplier = 0.90
			player_faction_color = Color(0.94, 0.57, 0.25)
	_apply_faction_accent()
	for actor in units:
		if int(actor.get("team", -1)) == 1 and doctrine_vision_bonus > 0.0:
			actor["vision"] = float(actor.get("vision", 0.0)) + doctrine_vision_bonus
	match active_ai_difficulty:
		"easy":
			rival_income_multiplier = 0.78
			rival_ai_interval = 23.0
		"advanced":
			rival_income_multiplier = 1.18
			rival_ai_interval = 12.0
		_:
			rival_income_multiplier = 1.0
			rival_ai_interval = 17.0
	ai_production_tick = rival_ai_interval
	mission_key = selected_mission if ["relay_belt", "blackout_protocol", "supply_line", "frontier_hold", "frontier_survey"].has(selected_mission) else "relay_belt"
	mission_objective_mode = String(profile.get("objective", "network"))
	win_hold_seconds = float(profile.get("hold_seconds", WIN_HOLD_SECONDS))
	mission_opening_seconds = float(profile.get("opening_seconds", 300.0))
	match_time_limit = float(profile.get("time_limit", 420.0))
	match_elapsed = 0.0
	player_units_lost = 0
	rival_units_lost = 0
	player_hold = 0.0
	rival_hold = 0.0
	resources["alloy"] = float(profile.get("player_alloy", 620.0))
	resources["energy"] = float(profile.get("player_energy", 360.0))
	enemy_resources = float(profile.get("rival_resources", 420.0))
	credits = 1000.0 if not training_mode else 0.0
	market_stock = {"alloy": 1200.0, "energy": 1200.0}
	market_ledger.clear()
	market_quantity = 100
	layout_edit_mode = false
	layout_edit_building = {}
	if is_instance_valid(layout_preview):
		layout_preview.visible = false
	if is_instance_valid(layout_edit_panel):
		layout_edit_panel.visible = false
	gather_target_mode = false
	if mission_key == "frontier_survey":
		_prepare_frontier_survey()
	if training_mode:
		_prepare_training_scenario()
	if is_instance_valid(hud_hold):
		hud_hold.max_value = win_hold_seconds
	var player_bonus_index := 0
	for bonus_kind in profile.get("player_bonus_units", []):
		var player_spawn := Vector3(-16.5 - float(player_bonus_index % 2) * 2.0, 0.0, 7.5 + float(player_bonus_index / 2) * 2.0)
		_create_unit(1, String(bonus_kind), player_spawn)
		player_bonus_index += 1
	var rival_bonus_index := 0
	for bonus_kind in profile.get("rival_bonus_units", []):
		var rival_spawn := Vector3(16.5 + float(rival_bonus_index % 2) * 2.0, 0.0, -7.5 - float(rival_bonus_index / 2) * 2.0)
		_create_unit(-1, String(bonus_kind), rival_spawn)
		var new_unit: Dictionary = units[units.size() - 1]
		var objective := _choose_rival_objective(new_unit["node"].position, String(new_unit.get("ai_role", "escort")))
		if not objective.is_empty():
			_assign_rival_objective(new_unit, objective)
		rival_bonus_index += 1
	_create_fog_shroud()
	_reset_fog_exploration()
	_rebuild_navigation()
	_update_fog_of_war()
	_assign_nearby_starting_hauler()
	camera_zoom_target = CAMERA_START_SIZE
	camera.size = CAMERA_START_SIZE
	_center_camera_on_base()
	_set_paused(false)
	FrontlineAudio.play_field_ambience()
	hud_status.text = FrontlineLocale.text_for("status.operation_start")
	if training_mode:
		_set_tutorial_step(0)
	_refresh_hud()

func _set_audio_enabled(enabled: bool) -> void:
	FrontlineAudio.set_enabled(enabled)
	if is_instance_valid(battle_fx):
		battle_fx.call("set_audio_enabled", enabled)


func _play_ui_feedback() -> void:
	FrontlineAudio.play_ui_confirm()


func _build_economy_help_panel() -> void:
	economy_help_panel = PanelContainer.new()
	economy_help_panel.name = "EconomyHelpPanel"
	economy_help_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	economy_help_panel.offset_left = 14.0
	economy_help_panel.offset_right = 340.0
	economy_help_panel.offset_top = 90.0
	economy_help_panel.offset_bottom = 348.0
	economy_help_panel.z_index = 70
	economy_help_panel.visible = false
	economy_help_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	economy_help_panel.add_theme_stylebox_override("panel", _panel_style(UI_PAPER_LIGHT, 14, UI_BORDER))
	ui_root.add_child(economy_help_panel)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 6)
	economy_help_panel.add_child(content)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 8)
	content.add_child(header)
	var title := _make_label("economy.help.title", 17, UI_INK)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	var close := Button.new()
	close.name = "EconomyHelpClose"
	close.text = "×"
	close.custom_minimum_size = Vector2(38.0, 34.0)
	close.pressed.connect(_close_economy_help)
	header.add_child(close)
	content.add_child(_make_label("economy.help.intro", 12, UI_MUTED))
	var guide_scroll := ScrollContainer.new()
	guide_scroll.name = "EconomyHelpScroll"
	guide_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	guide_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	guide_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(guide_scroll)
	var guide_entries := VBoxContainer.new()
	guide_entries.add_theme_constant_override("separation", 6)
	guide_scroll.add_child(guide_entries)
	_add_economy_help_entry(guide_entries, "economy.help.alloy_title", "economy.help.alloy_body", Color(0.62, 0.43, 0.19))
	_add_economy_help_entry(guide_entries, "economy.help.energy_title", "economy.help.energy_body", Color(0.16, 0.43, 0.50))
	_add_economy_help_entry(guide_entries, "economy.help.relay_title", "economy.help.relay_body", Color(0.18, 0.49, 0.39))
	_add_economy_help_entry(guide_entries, "economy.help.credits_title", "economy.help.credits_body", UI_GOLD)
	_add_economy_help_entry(guide_entries, "economy.help.trade_title", "economy.help.trade_body", Color(0.42, 0.39, 0.62))


func _add_economy_help_entry(parent: VBoxContainer, title_key: String, body_key: String, accent: Color) -> void:
	var entry := VBoxContainer.new()
	entry.add_theme_constant_override("separation", 2)
	parent.add_child(entry)
	var heading := _make_label(title_key, 13, accent)
	entry.add_child(heading)
	var body := _make_label(body_key, 12, UI_INK)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	entry.add_child(body)


func _toggle_economy_help() -> void:
	if not is_instance_valid(economy_help_panel):
		return
	economy_help_panel.visible = not economy_help_panel.visible
	if economy_help_panel.visible:
		economy_help_panel.move_to_front()


func _close_economy_help() -> void:
	if is_instance_valid(economy_help_panel):
		economy_help_panel.visible = false


func _build_hud() -> void:
	var layer := CanvasLayer.new()
	layer.name = "HUD"
	add_child(layer)

	ui_root = Control.new()
	ui_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui_root.mouse_filter = Control.MOUSE_FILTER_PASS
	layer.add_child(ui_root)
	hud_structure_preview = SubViewport.new()
	hud_structure_preview.name = "SelectedStructurePreviewViewport"
	hud_structure_preview.size = Vector2i(512, 256)
	hud_structure_preview.render_target_update_mode = SubViewport.UPDATE_DISABLED
	hud_structure_preview.render_target_clear_mode = SubViewport.CLEAR_MODE_ALWAYS
	hud_structure_preview.transparent_bg = false
	ui_root.add_child(hud_structure_preview)
	hud_structure_preview_root = Node3D.new()
	hud_structure_preview_root.name = "SelectedStructurePreviewRoot"
	hud_structure_preview.add_child(hud_structure_preview_root)
	var preview_environment := Environment.new()
	preview_environment.background_mode = Environment.BG_COLOR
	preview_environment.background_color = UI_PAPER_LIGHT
	preview_environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	preview_environment.ambient_light_color = Color(0.70, 0.79, 0.76)
	preview_environment.ambient_light_energy = 0.82
	var preview_world_environment := WorldEnvironment.new()
	preview_world_environment.environment = preview_environment
	hud_structure_preview_root.add_child(preview_world_environment)
	hud_structure_preview_camera = Camera3D.new()
	hud_structure_preview_camera.name = "StructurePreviewCamera"
	hud_structure_preview_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	hud_structure_preview_camera.size = 9.0
	hud_structure_preview_camera.position = Vector3(7.5, 6.0, 8.5)
	hud_structure_preview_camera.current = true
	hud_structure_preview_root.add_child(hud_structure_preview_camera)
	hud_structure_preview_camera.look_at(Vector3(0.0, 1.4, 0.0), Vector3.UP)
	var preview_sun := DirectionalLight3D.new()
	preview_sun.rotation = Vector3(deg_to_rad(-48.0), deg_to_rad(-32.0), 0.0)
	preview_sun.light_color = Color(1.0, 0.92, 0.82)
	preview_sun.light_energy = 1.55
	preview_sun.shadow_enabled = true
	preview_sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	preview_sun.directional_shadow_max_distance = 24.0
	hud_structure_preview_root.add_child(preview_sun)
	var preview_fill := OmniLight3D.new()
	preview_fill.position = Vector3(-5.0, 4.2, 5.0)
	preview_fill.light_color = Color(0.55, 0.70, 0.82)
	preview_fill.light_energy = 0.34
	preview_fill.omni_range = 18.0
	hud_structure_preview_root.add_child(preview_fill)

	var top := PanelContainer.new()
	top.name = "ResourceRail"
	top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top.offset_left = 142.0
	top.offset_right = -142.0
	top.offset_top = 12.0
	top.offset_bottom = 64.0
	top.add_theme_stylebox_override("panel", _panel_style(UI_PAPER_LIGHT, 16, UI_BORDER))
	ui_root.add_child(top)

	var top_row := HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 16)
	top_row.alignment = BoxContainer.ALIGNMENT_CENTER
	top.add_child(top_row)

	hud_title = _make_label("hud.title", 16, UI_INK)
	hud_title.visible = false
	top_row.add_child(hud_title)
	hud_alloy = _make_label("hud.alloy", 16, UI_INK)
	top_row.add_child(hud_alloy)
	hud_energy = _make_label("hud.energy", 16, Color(0.10, 0.39, 0.48))
	top_row.add_child(hud_energy)
	hud_credits = _make_label("hud.credits", 16, UI_GOLD)
	top_row.add_child(hud_credits)
	hud_network = _make_label("hud.network", 13, UI_INK)
	hud_network.visible = false
	top_row.add_child(hud_network)
	hud_force = _make_label("hud.force", 13, UI_INK)
	hud_force.visible = false
	top_row.add_child(hud_force)
	hud_timer = _make_label("hud.time", 13, UI_INK)
	top_row.add_child(hud_timer)
	economy_help_button = Button.new()
	economy_help_button.name = "EconomyHelpButton"
	economy_help_button.text = FrontlineLocale.text_for("economy.help.button")
	economy_help_button.set_meta("frontline_translation_key", "economy.help.button")
	economy_help_button.custom_minimum_size = Vector2(38.0, 34.0)
	economy_help_button.tooltip_text = FrontlineLocale.text_for("economy.help.tooltip")
	economy_help_button.add_theme_font_size_override("font_size", 14)
	economy_help_button.pressed.connect(_toggle_economy_help)
	top_row.add_child(economy_help_button)
	_build_economy_help_panel()

	var objective_panel := PanelContainer.new()
	objective_panel.name = "ObjectiveBanner"
	objective_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	objective_panel.offset_left = -210.0
	objective_panel.offset_right = 210.0
	objective_panel.offset_top = 72.0
	objective_panel.offset_bottom = 124.0
	objective_panel.add_theme_stylebox_override("panel", _panel_style(UI_PAPER_LIGHT, 12, UI_BORDER))
	ui_root.add_child(objective_panel)

	var objective_column := VBoxContainer.new()
	objective_column.add_theme_constant_override("separation", 3)
	objective_panel.add_child(objective_column)

	hud_objective = _make_label("hud.objective", 15, UI_INK)
	hud_objective.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hud_objective.autowrap_mode = TextServer.AUTOWRAP_OFF
	hud_objective.add_theme_font_size_override("font_size", 14)
	objective_column.add_child(hud_objective)

	hud_production = _make_label("hud.production", 12, UI_MUTED)
	hud_production.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hud_production.add_theme_font_size_override("font_size", 10)
	hud_production.visible = false
	objective_column.add_child(hud_production)

	hud_hold = ProgressBar.new()
	hud_hold.min_value = 0.0
	hud_hold.max_value = win_hold_seconds
	hud_hold.value = 0.0
	hud_hold.show_percentage = false
	hud_hold.custom_minimum_size = Vector2(0.0, 4.0)
	var hold_background := StyleBoxFlat.new()
	hold_background.bg_color = UI_PAPER_INSET
	hold_background.corner_radius_top_left = 5
	hold_background.corner_radius_top_right = 5
	hold_background.corner_radius_bottom_left = 5
	hold_background.corner_radius_bottom_right = 5
	hud_hold.add_theme_stylebox_override("background", hold_background)
	hud_hold_fill = StyleBoxFlat.new()
	hud_hold_fill.bg_color = PLAYER_COLOR
	hud_hold_fill.corner_radius_top_left = 5
	hud_hold_fill.corner_radius_top_right = 5
	hud_hold_fill.corner_radius_bottom_left = 5
	hud_hold_fill.corner_radius_bottom_right = 5
	hud_hold.add_theme_stylebox_override("fill", hud_hold_fill)
	objective_column.add_child(hud_hold)


	var minimap_script = preload("res://scripts/minimap.gd")
	minimap = minimap_script.new() as Control
	minimap.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	minimap.offset_left = -160.0
	minimap.offset_right = -14.0
	minimap.offset_top = 92.0
	minimap.offset_bottom = 162.0
	minimap.custom_minimum_size = Vector2(146.0, 70.0)
	minimap.mouse_filter = Control.MOUSE_FILTER_STOP
	minimap.connect("location_requested", _on_minimap_location_requested)
	ui_root.add_child(minimap)

	var camera_row := HBoxContainer.new()
	camera_row.name = "CameraControls"
	camera_row.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	camera_row.offset_left = -160.0
	camera_row.offset_right = -14.0
	camera_row.offset_top = 164.0
	camera_row.offset_bottom = 204.0
	camera_row.add_theme_constant_override("separation", 6)
	ui_root.add_child(camera_row)
	_add_action_button(camera_row, "action.zoom_in", func(): _zoom_camera(-1.0))
	_add_action_button(camera_row, "action.zoom_out", func(): _zoom_camera(1.0))
	_add_action_button(camera_row, "action.center", _center_camera_on_selection)
	for camera_button in camera_row.get_children():
		var camera_action := camera_button as Button
		camera_action.custom_minimum_size = Vector2(0.0, 48.0)
		camera_action.add_theme_font_size_override("font_size", 13)

	var bottom := PanelContainer.new()
	bottom.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bottom.offset_left = 18.0
	bottom.offset_right = -18.0
	bottom.offset_top = -58.0
	bottom.offset_bottom = -10.0
	bottom.add_theme_stylebox_override("panel", _panel_style(UI_PAPER_LIGHT, 16, UI_BORDER))
	ui_root.add_child(bottom)

	var bottom_content := VBoxContainer.new()
	bottom_content.add_theme_constant_override("separation", 4)
	bottom.add_child(bottom_content)

	hud_selection = _make_label("hud.no_selection", 15, UI_INK)
	hud_selection.custom_minimum_size = Vector2(0.0, 20.0)
	bottom_content.add_child(hud_selection)

	command_tabs = TabContainer.new()
	command_tabs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	command_tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	bottom_content.add_child(command_tabs)

	var build_tab := _create_command_grid_tab("BASE", 3)
	_add_action_button(build_tab, "action.extractor", func(): _begin_placement("extractor"))
	_add_action_button(build_tab, "action.generator", func(): _begin_placement("generator"))
	_add_action_button(build_tab, "action.relay", func(): _begin_placement("relay"))
	_add_action_button(build_tab, "action.bastion", func(): _begin_placement("bastion"))
	_add_action_button(build_tab, "action.research_lab", func(): _begin_placement("research_lab"))
	_add_action_button(build_tab, "action.hangar", func(): _begin_placement("hangar"))
	_add_action_button(build_tab, "action.warehouse", func(): _begin_placement("warehouse"))
	_add_action_button(build_tab, "action.workshop", func(): _begin_placement("workshop"))
	_add_action_button(build_tab, "action.trade_exchange", func(): _begin_placement("trade_exchange"))

	var infantry_tab := _create_command_grid_tab("INFANTRY", 3)
	_add_action_button(infantry_tab, "action.surveyor", func(): _queue_unit("surveyor"))
	_add_action_button(infantry_tab, "action.gather", _begin_gather_target_mode)
	_add_action_button(infantry_tab, "action.engineer", func(): _queue_unit("engineer"))
	_add_action_button(infantry_tab, "action.sentinel", func(): _queue_unit("sentinel"))
	_add_action_button(infantry_tab, "action.ranger", func(): _queue_unit("ranger"))

	var vehicles_tab := _create_command_grid_tab("VEHICLES", 3)
	_add_action_button(vehicles_tab, "action.surveyor", func(): _queue_unit("surveyor"))
	_add_action_button(vehicles_tab, "action.bulwark", func(): _queue_unit("bulwark"))
	_add_action_button(vehicles_tab, "action.aegis", func(): _queue_unit("aegis"))
	_add_action_button(vehicles_tab, "action.vanguard", func(): _queue_unit("vanguard"))
	_add_action_button(vehicles_tab, "action.skyguard", func(): _queue_unit("skyguard"))
	_add_action_button(vehicles_tab, "action.strider", func(): _queue_unit("strider"))

	var air_tab := _create_command_grid_tab("AIR", 3)
	_add_action_button(air_tab, "action.wraith", func(): _queue_unit("wraith"))
	_add_action_button(air_tab, "action.falcon", func(): _queue_unit("falcon"))
	_add_action_button(air_tab, "action.scout_drone", func(): _queue_unit("scout_drone"))
	_add_action_button(air_tab, "action.viper_heli", func(): _queue_unit("viper_heli"))
	_add_action_button(air_tab, "action.medevac_heli", func(): _queue_unit("medevac_heli"))

	var command_tab := _create_command_grid_tab("COMMAND", 4)
	_add_action_button(command_tab, "action.rally", _begin_rally_order)
	_add_action_button(command_tab, "action.formation", _cycle_formation)
	formation_button = command_tab.get_child(1) as Button
	_add_action_button(command_tab, "action.hold", _issue_hold_order)
	_add_action_button(command_tab, "action.conceal", _toggle_conceal_order)
	_add_action_button(command_tab, "action.stop", _issue_stop_order)
	_add_action_button(command_tab, "group.save1", func(): _assign_control_group("1"))
	_add_action_button(command_tab, "group.load1", func(): _recall_control_group("1"))
	_add_action_button(command_tab, "group.save2", func(): _assign_control_group("2"))
	_add_action_button(command_tab, "group.load2", func(): _recall_control_group("2"))
	_add_action_button(command_tab, "group.save3", func(): _assign_control_group("3"))
	_add_action_button(command_tab, "group.load3", func(): _recall_control_group("3"))
	_add_action_button(command_tab, "group.save4", func(): _assign_control_group("4"))
	_add_action_button(command_tab, "group.load4", func(): _recall_control_group("4"))

	var upgrades_tab := _create_command_grid_tab("UPGRADES", 3)
	_add_action_button(upgrades_tab, "action.armor", func(): _perform_research("armor"))
	_add_action_button(upgrades_tab, "action.optics", func(): _perform_research("optics"))
	_add_action_button(upgrades_tab, "action.logistics", func(): _perform_research("logistics"))
	_add_action_button(upgrades_tab, "action.radar", _activate_scan_pulse)
	_add_action_button(upgrades_tab, "action.signal", _activate_signal_surge)

	operations_board = load("res://scripts/operations_board.gd").new() as ScrollContainer
	operations_board.name = "OPERATIONS"
	operations_board.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	operations_board.size_flags_vertical = Control.SIZE_EXPAND_FILL
	command_tabs.add_child(operations_board)

	general_board = ScrollContainer.new()
	general_board.name = "GENERAL"
	general_board.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	general_board.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	command_tabs.add_child(general_board)
	var general_content := VBoxContainer.new()
	general_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	general_content.add_theme_constant_override("separation", 5)
	general_board.add_child(general_content)
	general_rank_label = _make_label("general.rank", 16, UI_INK)
	general_content.add_child(general_rank_label)
	general_rank_progress = ProgressBar.new()
	general_rank_progress.name = "GeneralRankProgress"
	general_rank_progress.min_value = 0.0
	general_rank_progress.max_value = 3.0
	general_rank_progress.value = general_rank
	general_rank_progress.show_percentage = false
	general_rank_progress.custom_minimum_size = Vector2(0.0, 12.0)
	var rank_track := StyleBoxFlat.new()
	rank_track.bg_color = UI_PAPER_INSET
	rank_track.corner_radius_top_left = 5
	rank_track.corner_radius_top_right = 5
	rank_track.corner_radius_bottom_left = 5
	rank_track.corner_radius_bottom_right = 5
	general_rank_progress.add_theme_stylebox_override("background", rank_track)
	var rank_fill := StyleBoxFlat.new()
	rank_fill.bg_color = Color(0.16, 0.56, 0.45, 1.0)
	rank_fill.corner_radius_top_left = 5
	rank_fill.corner_radius_top_right = 5
	rank_fill.corner_radius_bottom_left = 5
	rank_fill.corner_radius_bottom_right = 5
	general_rank_progress.add_theme_stylebox_override("fill", rank_fill)
	general_content.add_child(general_rank_progress)
	general_doctrine_label = _make_label("general.active_doctrine", 13, UI_GOLD)
	general_content.add_child(general_doctrine_label)
	general_doctrine_description = _make_label("general.doctrine_description", 12, UI_INK)
	general_doctrine_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	general_content.add_child(general_doctrine_description)
	command_points_label = _make_label("general.points", 13, Color(0.12, 0.40, 0.43))
	general_content.add_child(command_points_label)
	general_passive_label = _make_label("general.passive", 12, UI_MUTED)
	general_content.add_child(general_passive_label)
	general_supply_info_label = _make_label("general.supply_info", 11, UI_MUTED)
	general_supply_info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	general_content.add_child(general_supply_info_label)
	_add_action_button(general_content, "action.general_promote", _promote_general)
	general_promote_button = general_content.get_child(general_content.get_child_count() - 1) as Button
	_add_action_button(general_content, "action.supply_convoy", _use_supply_convoy)
	supply_convoy_button = general_content.get_child(general_content.get_child_count() - 1) as Button
	_add_action_button(general_content, "action.command_power", _activate_command_power)
	general_power_button = general_content.get_child(general_content.get_child_count() - 1) as Button
	_add_action_button(general_content, "action.ion_cascade", _use_ion_cascade)
	_add_action_button(general_content, "language.english", func(): FrontlineLocale.set_language("en"))
	_add_action_button(general_content, "language.arabic", func(): FrontlineLocale.set_language("ar"))
	_build_market_board()


	hud_status = _make_label("", 12, UI_MUTED)
	hud_status.visible = false
	hud_status.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	hud_status.offset_left = -420.0
	hud_status.offset_right = 420.0
	hud_status.offset_top = -192.0
	hud_status.offset_bottom = -168.0
	hud_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ui_root.add_child(hud_status)

	end_panel = PanelContainer.new()
	end_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	end_panel.offset_left = -310.0
	end_panel.offset_right = 310.0
	end_panel.offset_top = -230.0
	end_panel.offset_bottom = 230.0
	end_panel.visible = false
	end_panel.add_theme_stylebox_override("panel", _panel_style(DARK_PANEL, 20, UI_BORDER))
	ui_root.add_child(end_panel)

	pause_button = Button.new()
	pause_button.text = "PAUSE"
	pause_button.custom_minimum_size = Vector2(112.0, 42.0)
	pause_button.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	pause_button.offset_left = 14.0
	pause_button.offset_right = 126.0
	pause_button.offset_top = 12.0
	pause_button.offset_bottom = 54.0
	pause_button.focus_mode = Control.FOCUS_ALL
	pause_button.add_theme_font_size_override("font_size", 13)
	pause_button.add_theme_color_override("font_color", UI_INK)
	pause_button.add_theme_stylebox_override("normal", _panel_style(UI_PAPER, 10, UI_BORDER))
	pause_button.add_theme_stylebox_override("hover", _panel_style(Color(0.88, 0.74, 0.47, 1.0), 10, UI_GOLD))
	pause_button.pressed.connect(_toggle_pause)
	ui_root.add_child(pause_button)

	selection_rect = Panel.new()
	selection_rect.name = "SelectionMarquee"
	selection_rect.visible = false
	selection_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	selection_rect.z_index = 80
	var marquee_style := StyleBoxFlat.new()
	marquee_style.bg_color = Color(0.08, 0.36, 0.94, 0.16)
	marquee_style.border_color = Color(0.20, 0.55, 1.0, 0.96)
	marquee_style.border_width_left = 2
	marquee_style.border_width_right = 2
	marquee_style.border_width_top = 2
	marquee_style.border_width_bottom = 2
	selection_rect.add_theme_stylebox_override("panel", marquee_style)
	ui_root.add_child(selection_rect)
	_rebuild_hud_command_deck()
	if not ui_root.resized.is_connected(_apply_hud_responsive_layout):
		ui_root.resized.connect(_apply_hud_responsive_layout)
	_apply_hud_responsive_layout()
	_build_layout_preview()
	_build_layout_editor_panel()
	_build_pause_overlay()
	_build_tutorial_overlay()
	_apply_localization()
	_refresh_command_context()


func _rebuild_hud_command_deck() -> void:
	var old_bottom := command_tabs.get_parent().get_parent() as PanelContainer
	var old_tabs_parent := command_tabs.get_parent()
	old_tabs_parent.remove_child(command_tabs)
	var old_selection_parent := hud_selection.get_parent()
	old_selection_parent.remove_child(hud_selection)
	var old_status_parent := hud_status.get_parent()
	old_status_parent.remove_child(hud_status)
	if is_instance_valid(old_bottom):
		old_bottom.queue_free()

	var deck_panel := PanelContainer.new()
	deck_panel.name = "CommandDeck"
	deck_panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	deck_panel.offset_left = 16.0
	deck_panel.offset_right = -16.0
	deck_panel.offset_top = -58.0
	deck_panel.offset_bottom = -10.0
	deck_panel.add_theme_stylebox_override("panel", _panel_style(UI_PAPER, 14, UI_BORDER))
	ui_root.add_child(deck_panel)
	var deck := HBoxContainer.new()
	deck.add_theme_constant_override("separation", 12)
	deck_panel.add_child(deck)

	var selection_panel := PanelContainer.new()
	selection_panel.name = "SelectionReadoutPanel"
	selection_panel.custom_minimum_size = Vector2(198.0, 0.0)
	selection_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	selection_panel.visible = false
	selection_panel.add_theme_stylebox_override("panel", _panel_style(UI_PAPER_LIGHT, 12, UI_BORDER))
	deck.add_child(selection_panel)
	var selection_scroll := ScrollContainer.new()
	selection_scroll.name = "SelectionReadoutScroll"
	selection_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	selection_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	selection_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	selection_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	selection_panel.add_child(selection_scroll)
	var selection_column := VBoxContainer.new()
	selection_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	selection_column.add_theme_constant_override("separation", 6)
	selection_scroll.add_child(selection_column)
	selection_column.add_child(_make_label("hud.selection_header", 15, Color(0.13, 0.43, 0.43)))
	hud_structure_image = TextureRect.new()
	hud_structure_image.name = "SelectedStructureImage"
	hud_structure_image.custom_minimum_size = Vector2(222.0, 92.0)
	hud_structure_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hud_structure_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	hud_structure_image.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	hud_structure_image.visible = false
	selection_column.add_child(hud_structure_image)
	hud_structure_description = _make_label("", 12, UI_MUTED)
	hud_structure_description.name = "SelectedStructureDescription"
	hud_structure_description.custom_minimum_size = Vector2(0.0, 34.0)
	hud_structure_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hud_structure_description.visible = false
	selection_column.add_child(hud_structure_description)
	dismantle_button = Button.new()
	dismantle_button.name = "DismantleStructureButton"
	dismantle_button.text = FrontlineLocale.text_for("action.dismantle")
	dismantle_button.set_meta("frontline_translation_key", "action.dismantle")
	dismantle_button.custom_minimum_size = Vector2(0.0, 42.0)
	dismantle_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dismantle_button.visible = false
	dismantle_button.pressed.connect(_dismantle_selected_structure)
	selection_column.add_child(dismantle_button)
	hud_selection.add_theme_font_size_override("font_size", 17)
	hud_selection.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	selection_column.add_child(hud_selection)
	hud_status.add_theme_font_size_override("font_size", 14)
	hud_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	selection_column.add_child(hud_status)

	mobile_control_mode_row = HBoxContainer.new()
	mobile_control_mode_row.name = "MobileControlModeRow"
	mobile_control_mode_row.add_theme_constant_override("separation", 4)
	selection_column.add_child(mobile_control_mode_row)
	_add_action_button(mobile_control_mode_row, "mobile.select", _toggle_mobile_selection_mode)
	mobile_select_mode_button = mobile_control_mode_row.get_child(0) as Button
	_add_action_button(mobile_control_mode_row, "mobile.camera", _set_mobile_camera_mode)
	mobile_camera_mode_button = mobile_control_mode_row.get_child(1) as Button
	_add_action_button(mobile_control_mode_row, "mobile.all", _select_all_player_units)
	mobile_all_button = mobile_control_mode_row.get_child(2) as Button
	for mode_button in mobile_control_mode_row.get_children():
		var button := mode_button as Button
		button.custom_minimum_size = Vector2(0.0, 44.0)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.add_theme_font_size_override("font_size", 10)
		button.toggle_mode = button == mobile_select_mode_button or button == mobile_camera_mode_button
	mobile_select_mode_button.tooltip_text = FrontlineLocale.text_for("mobile.select_hint")
	mobile_camera_mode_button.tooltip_text = FrontlineLocale.text_for("mobile.camera_hint")
	mobile_all_button.tooltip_text = FrontlineLocale.text_for("mobile.all_hint")

	mobile_group_header_row = HBoxContainer.new()
	mobile_group_header_row.name = "MobileGroupHeaderRow"
	mobile_group_header_row.add_theme_constant_override("separation", 4)
	selection_column.add_child(mobile_group_header_row)
	var mobile_group_title := _make_label("mobile.groups", 12, UI_MUTED)
	mobile_group_title.name = "MobileGroupHeaderLabel"
	mobile_group_header_row.add_child(mobile_group_title)
	mobile_group_save_button = Button.new()
	mobile_group_save_button.name = "MobileGroupSaveButton"
	mobile_group_save_button.text = FrontlineLocale.text_for("mobile.save_group")
	mobile_group_save_button.set_meta("frontline_translation_key", "mobile.save_group")
	mobile_group_save_button.custom_minimum_size = Vector2(68.0, 44.0)
	mobile_group_save_button.toggle_mode = true
	mobile_group_save_button.add_theme_font_size_override("font_size", 11)
	mobile_group_save_button.add_theme_color_override("font_color", UI_INK)
	mobile_group_save_button.add_theme_stylebox_override("normal", _panel_style(UI_PAPER_INSET, 7, UI_BORDER))
	mobile_group_save_button.add_theme_stylebox_override("hover", _panel_style(Color(0.88, 0.74, 0.47, 1.0), 7, UI_GOLD))
	mobile_group_save_button.add_theme_stylebox_override("pressed", _panel_style(Color(0.82, 0.67, 0.39, 1.0), 7, UI_GOLD))
	mobile_group_save_button.tooltip_text = FrontlineLocale.text_for("mobile.group_save_hint")
	mobile_group_save_button.pressed.connect(_toggle_mobile_group_save)
	mobile_group_header_row.add_child(mobile_group_save_button)

	mobile_group_slots_row = HBoxContainer.new()
	mobile_group_slots_row.name = "MobileGroupSlotsRow"
	mobile_group_slots_row.add_theme_constant_override("separation", 4)
	selection_column.add_child(mobile_group_slots_row)
	for group_key in ["1", "2", "3", "4"]:
		var group_button := Button.new()
		group_button.name = "MobileControlGroup%s" % group_key
		group_button.text = "%s · 0" % group_key
		group_button.set_meta("mobile_group_key", group_key)
		group_button.custom_minimum_size = Vector2(0.0, 44.0)
		group_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		group_button.add_theme_font_size_override("font_size", 12)
		group_button.add_theme_color_override("font_color", UI_INK)
		group_button.add_theme_stylebox_override("normal", _panel_style(UI_PAPER_INSET, 7, UI_BORDER))
		group_button.add_theme_stylebox_override("hover", _panel_style(Color(0.88, 0.74, 0.47, 1.0), 7, UI_GOLD))
		group_button.add_theme_stylebox_override("pressed", _panel_style(Color(0.82, 0.67, 0.39, 1.0), 7, UI_GOLD))
		group_button.pressed.connect(_on_mobile_group_slot.bind(group_key))
		mobile_group_buttons[group_key] = group_button
		mobile_group_slots_row.add_child(group_button)

	quick_command_grid = GridContainer.new()
	quick_command_grid.name = "QuickCommandGrid"
	quick_command_grid.columns = 3
	quick_command_grid.add_theme_constant_override("h_separation", 4)
	quick_command_grid.add_theme_constant_override("v_separation", 4)
	selection_column.add_child(quick_command_grid)
	_add_action_button(quick_command_grid, "quick.attack", _arm_attack_target_mode)
	mobile_attack_button = quick_command_grid.get_child(0) as Button
	mobile_attack_button.toggle_mode = true
	mobile_attack_button.tooltip_text = FrontlineLocale.text_for("mobile.attack_hint")
	_add_action_button(quick_command_grid, "quick.adv", _issue_attack_move_order)
	_add_action_button(quick_command_grid, "quick.stop", _issue_stop_order)
	_add_action_button(quick_command_grid, "quick.hold", _issue_hold_order)
	_add_action_button(quick_command_grid, "quick.base", _issue_return_to_base_order)
	_add_action_button(quick_command_grid, "quick.clear", _cancel_current_command)
	for quick_button in quick_command_grid.get_children():
		if quick_button is Button:
			quick_button.custom_minimum_size = Vector2(0.0, 48.0)
			quick_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			quick_button.add_theme_font_size_override("font_size", 14)

	var command_panel := PanelContainer.new()
	command_panel.name = "CommandActionsPanel"
	command_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	command_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	command_panel.add_theme_stylebox_override("panel", _panel_style(UI_PAPER_LIGHT, 12, UI_BORDER))
	deck.add_child(command_panel)
	var command_content := VBoxContainer.new()
	command_content.add_theme_constant_override("separation", 5)
	command_panel.add_child(command_content)

	var context_header := HBoxContainer.new()
	context_header.add_theme_constant_override("separation", 10)
	command_content.add_child(context_header)
	var context_copy := VBoxContainer.new()
	context_copy.name = "CommandContextCopy"
	context_copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	context_copy.add_theme_constant_override("separation", 1)
	context_header.add_child(context_copy)
	command_context_title = _make_label("context.empty_title", 15, Color(0.13, 0.43, 0.43))
	context_copy.add_child(command_context_title)
	command_context_hint = _make_label("context.empty_body", 11, UI_MUTED)
	command_context_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	command_context_hint.visible = false
	context_copy.add_child(command_context_hint)

	var context_shortcuts := HBoxContainer.new()
	context_shortcuts.add_theme_constant_override("separation", 4)
	context_header.add_child(context_shortcuts)
	market_shortcut = Button.new()
	market_shortcut.text = FrontlineLocale.text_for("context.market")
	market_shortcut.set_meta("frontline_translation_key", "context.market")
	market_shortcut.custom_minimum_size = Vector2(70.0, 38.0)
	market_shortcut.add_theme_font_size_override("font_size", 10)
	market_shortcut.pressed.connect(_show_management_page.bind(8))
	context_shortcuts.add_child(market_shortcut)
	layout_edit_shortcut = Button.new()
	layout_edit_shortcut.text = FrontlineLocale.text_for("layout.edit")
	layout_edit_shortcut.set_meta("frontline_translation_key", "layout.edit")
	layout_edit_shortcut.custom_minimum_size = Vector2(88.0, 38.0)
	layout_edit_shortcut.add_theme_font_size_override("font_size", 10)
	layout_edit_shortcut.pressed.connect(_begin_structure_layout_edit)
	context_shortcuts.add_child(layout_edit_shortcut)
	operations_shortcut = Button.new()
	operations_shortcut.text = FrontlineLocale.text_for("context.operations")
	operations_shortcut.set_meta("frontline_translation_key", "context.operations")
	operations_shortcut.custom_minimum_size = Vector2(92.0, 38.0)
	operations_shortcut.add_theme_font_size_override("font_size", 11)
	operations_shortcut.pressed.connect(_show_management_page.bind(6))
	context_shortcuts.add_child(operations_shortcut)
	general_shortcut = Button.new()
	general_shortcut.text = FrontlineLocale.text_for("context.general")
	general_shortcut.set_meta("frontline_translation_key", "context.general")
	general_shortcut.custom_minimum_size = Vector2(84.0, 38.0)
	general_shortcut.add_theme_font_size_override("font_size", 11)
	general_shortcut.pressed.connect(_show_management_page.bind(7))
	context_shortcuts.add_child(general_shortcut)
	for shortcut in context_shortcuts.get_children():
		var shortcut_button := shortcut as Button
		shortcut_button.add_theme_color_override("font_color", UI_INK)
		shortcut_button.add_theme_color_override("font_hover_color", UI_INK)
		shortcut_button.add_theme_stylebox_override("normal", _panel_style(UI_PAPER_INSET, 8, UI_BORDER))
		shortcut_button.add_theme_stylebox_override("hover", _panel_style(Color(0.88, 0.74, 0.47, 1.0), 8, UI_GOLD))
		shortcut_button.add_theme_stylebox_override("pressed", _panel_style(Color(0.82, 0.67, 0.39, 1.0), 8, UI_GOLD))

	command_context_empty = _make_label("context.empty_body", 14, UI_MUTED)
	command_context_empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	command_context_empty.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	command_context_empty.visible = false
	command_content.add_child(command_context_empty)
	command_tabs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	command_tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	command_tabs.add_theme_font_size_override("font_size", 14)
	command_tabs.add_theme_color_override("font_selected_color", UI_PAPER_LIGHT)
	command_tabs.add_theme_color_override("font_unselected_color", UI_INK)
	command_tabs.add_theme_color_override("font_hovered_color", UI_INK)
	command_tabs.add_theme_stylebox_override("tab_selected", _panel_style(Color(0.13, 0.31, 0.27, 1.0), 9, UI_GOLD))
	command_tabs.add_theme_stylebox_override("tab_unselected", _panel_style(UI_PAPER_INSET, 9, UI_BORDER))
	command_tabs.add_theme_stylebox_override("tab_hovered", _panel_style(Color(0.88, 0.74, 0.47, 1.0), 9, UI_GOLD))
	command_tabs.add_theme_constant_override("h_separation", 3)
	command_tabs.tabs_visible = false
	command_content.add_child(command_tabs)


func _build_pause_overlay() -> void:
	pause_overlay = Control.new()
	pause_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pause_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	pause_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	pause_overlay.visible = false
	ui_root.add_child(pause_overlay)

	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.13, 0.22, 0.20, 0.48)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	pause_overlay.add_child(shade)

	var panel := PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.offset_left = -238.0
	panel.offset_right = 238.0
	panel.offset_top = -205.0
	panel.offset_bottom = 205.0
	panel.add_theme_stylebox_override("panel", _panel_style(DARK_PANEL, 20, UI_BORDER))
	pause_overlay.add_child(panel)

	var column := VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 12)
	panel.add_child(column)

	var heading := _make_label("pause.title", 25, PLAYER_COLOR)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(heading)

	var instructions := _make_label("pause.section", 13, Color(0.75, 0.85, 0.82))
	instructions.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(instructions)

	var help := _make_label("pause.help", 12, LIGHT_TEXT)
	help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	help.custom_minimum_size = Vector2(420.0, 152.0)
	column.add_child(help)

	var save_row := HBoxContainer.new()
	save_row.alignment = BoxContainer.ALIGNMENT_CENTER
	save_row.add_theme_constant_override("separation", 10)
	column.add_child(save_row)

	var save_button := Button.new()
	save_button.text = FrontlineLocale.text_for("pause.save")
	save_button.set_meta("frontline_translation_key", "pause.save")
	save_button.custom_minimum_size = Vector2(150.0, 42.0)
	save_button.focus_mode = Control.FOCUS_NONE
	save_button.add_theme_font_size_override("font_size", 14)
	save_button.pressed.connect(_save_game)
	save_row.add_child(save_button)

	var load_button := Button.new()
	load_button.text = FrontlineLocale.text_for("pause.load")
	load_button.set_meta("frontline_translation_key", "pause.load")
	load_button.custom_minimum_size = Vector2(150.0, 42.0)
	load_button.focus_mode = Control.FOCUS_NONE
	load_button.add_theme_font_size_override("font_size", 12)
	load_button.pressed.connect(_load_game)
	save_row.add_child(load_button)

	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 10)
	column.add_child(buttons)

	var resume := Button.new()
	resume.text = FrontlineLocale.text_for("pause.resume")
	resume.set_meta("frontline_translation_key", "pause.resume")
	resume.custom_minimum_size = Vector2(190.0, 48.0)
	resume.focus_mode = Control.FOCUS_NONE
	resume.add_theme_font_size_override("font_size", 13)
	resume.pressed.connect(func(): _set_paused(false))
	buttons.add_child(resume)

	var restart := Button.new()
	restart.text = FrontlineLocale.text_for("pause.restart")
	restart.set_meta("frontline_translation_key", "pause.restart")
	restart.custom_minimum_size = Vector2(120.0, 48.0)
	restart.focus_mode = Control.FOCUS_NONE
	restart.add_theme_font_size_override("font_size", 13)
	restart.pressed.connect(_restart_match)
	buttons.add_child(restart)


	var return_button := Button.new()
	return_button.text = FrontlineLocale.text_for("pause.main_menu")
	return_button.set_meta("frontline_translation_key", "pause.main_menu")
	return_button.custom_minimum_size = Vector2(280.0, 48.0)
	return_button.add_theme_font_size_override("font_size", 15)
	return_button.pressed.connect(_restart_match)
	column.add_child(return_button)

	var quit_button := Button.new()
	quit_button.text = FrontlineLocale.text_for("pause.quit")
	quit_button.set_meta("frontline_translation_key", "pause.quit")
	quit_button.custom_minimum_size = Vector2(280.0, 48.0)
	quit_button.add_theme_font_size_override("font_size", 15)
	quit_button.pressed.connect(func(): get_tree().quit())
	column.add_child(quit_button)

func _toggle_pause() -> void:
	if match_finished:
		return
	if layout_edit_mode:
		_cancel_structure_layout_edit(false)
	_set_paused(not user_paused)


func _set_paused(value: bool) -> void:
	user_paused = value
	get_tree().paused = value
	if is_instance_valid(pause_overlay):
		pause_overlay.visible = value
	if is_instance_valid(pause_button):
		var pause_key := "hud.resume" if value else "hud.pause"
		pause_button.set_meta("frontline_translation_key", pause_key)
		pause_button.text = FrontlineLocale.text_for(pause_key)


func _restart_match() -> void:
	_set_paused(false)
	get_tree().reload_current_scene()


func _vec3_to_array(value: Vector3) -> Array:
	return [value.x, value.y, value.z]


func _vec3_from_array(value: Variant, fallback: Vector3 = Vector3.ZERO) -> Vector3:
	if value is Array and value.size() >= 3:
		return Vector3(float(value[0]), float(value[1]), float(value[2]))
	return fallback


func _save_game(show_toast: bool = true) -> void:
	if layout_edit_mode:
		_cancel_structure_layout_edit(false)
	if training_mode:
		hud_status.text = FrontlineLocale.text_for("tutorial.save_disabled")
		return
	var saved_units: Array[Dictionary] = []
	for actor in units:
		var node := actor["node"] as Node3D
		if not is_instance_valid(node):
			continue
		saved_units.append({
			"team": int(actor["team"]),
			"kind": String(actor["kind"]),
			"home_hangar_key": String(actor.get("home_hangar_key", "")),
			"ion_slow_timer": float(actor.get("ion_slow_timer", 0.0)),
			"concealed": bool(actor.get("concealed", false)),
			"position": _vec3_to_array(node.position),
			"goal": _vec3_to_array(actor["goal"]),
			"hp": float(actor["hp"]),
			"xp": float(actor.get("xp", 0.0)),
			"rank": int(actor.get("rank", 0)),
			"gather_state": String(actor.get("gather_state", "idle")),
			"gather_deposit_index": int(actor.get("gather_deposit_index", -1)),
			"gather_timer": float(actor.get("gather_timer", 0.0)),
			"cargo_alloy": float(actor.get("cargo_alloy", 0.0)),
			"has_map_start_offset": actor.has("map_start_offset"),
			"map_start_offset": _vec3_to_array(actor.get("map_start_offset", Vector3.ZERO))
		})

	var saved_structures: Array[Dictionary] = []
	for building in structures:
		var node := building["node"] as Node3D
		if not is_instance_valid(node):
			continue
		saved_structures.append({
			"team": int(building["team"]),
			"kind": String(building["kind"]),
			"facility_key": String(building.get("facility_key", "")),
			"position": _vec3_to_array(node.position),
			"rotation_y": node.rotation.y,
			"queue": building["queue"].duplicate(),
			"production_timer": float(building["production_timer"]),
			"ion_disabled_timer": float(building.get("ion_disabled_timer", 0.0)),
			"hp": float(building["hp"]),
			"deposit_index": int(building.get("deposit_index", -1)),
			"construction_progress": float(building.get("construction_progress", 1.0)),
			"construction_duration": float(building.get("construction_duration", 0.0)),
			"construction_elapsed": float(building.get("construction_elapsed", 0.0)),
			"has_map_start_offset": building.has("map_start_offset"),
			"map_start_offset": _vec3_to_array(building.get("map_start_offset", Vector3.ZERO))
		})

	var saved_sites: Array[Dictionary] = []
	for site in sites:
		saved_sites.append({"owner": int(site["owner"]), "progress": float(site["progress"])})

	var saved_deposits: Array[Dictionary] = []
	for deposit in deposit_stock:
		saved_deposits.append({"amount": float(deposit["amount"])})

	var saved_groups: Dictionary = {}
	for group_key in ["1", "2", "3", "4"]:
		var indices: Array[int] = []
		for actor in control_groups[group_key]:
			var index := units.find(actor)
			if index >= 0:
				indices.append(index)
		saved_groups[group_key] = indices

	var save_data := {
		"version": 13,
		"map_id": selected_map_id,
		"fog_explored": fog_explored_tiles.duplicate(),
		"resources": resources.duplicate(),
		"credits": credits,
		"market_stock": market_stock.duplicate(),
		"market_ledger": market_ledger.duplicate(true),
		"enemy_resources": enemy_resources,
		"player_rally_point": _vec3_to_array(player_rally_point),
		"player_hold": player_hold,
		"rival_hold": rival_hold,
		"mission_key": mission_key,
		"command_profile": active_command_profile,
		"difficulty": active_ai_difficulty,
		"pilot_name": pilot_name,
		"match_elapsed": match_elapsed,
		"player_units_lost": player_units_lost,
		"rival_units_lost": rival_units_lost,
		"camera_position": _vec3_to_array(camera.position),
		"camera_size": camera.size,
		"formation_mode": formation_mode,
		"research_flags": research_flags.duplicate(),
		"general_rank": general_rank,
		"command_points": command_points,
		"command_points_cap": command_points_cap,
		"command_power_cooldown": command_power_cooldown,
		"ion_cascade_cooldown": ion_cascade_cooldown,
		"rapid_fabrication_timer": rapid_fabrication_timer,
		"rewarded_relay_names": rewarded_relay_names.duplicate(),
		"control_groups": saved_groups,
		"units": saved_units,
		"structures": saved_structures,
		"sites": saved_sites,
		"deposits": saved_deposits
	}
	var file := FileAccess.open("user://frontline_save.json", FileAccess.WRITE)
	if file == null:
		hud_status.text = FrontlineLocale.text_for("status.save_failed") % error_string(FileAccess.get_open_error())
		return
	file.store_string(JSON.stringify(save_data))
	file.close()
	if show_toast:
		hud_status.text = FrontlineLocale.text_for("status.saved")
		_refresh_hud()



func _load_game() -> void:
	if training_mode:
		hud_status.text = FrontlineLocale.text_for("tutorial.save_disabled")
		return
	var save_path := "user://frontline_save.json"
	if not FileAccess.file_exists(save_path):
		hud_status.text = FrontlineLocale.text_for("status.no_save")
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(save_path))
	if not parsed is Dictionary:
		hud_status.text = FrontlineLocale.text_for("status.save_invalid")
		return
	var version := int(parsed.get("version", 0))
	if version < 1 or version > 13:
		hud_status.text = FrontlineLocale.text_for("status.save_unsupported")
		return
	var saved_map_id := String(parsed.get("map_id", selected_map_id))
	if ["relay_plateau", "frostline", "redstone", "greenbelt", "harbor_district"].has(saved_map_id):
		selected_map_id = saved_map_id

	_clear_selection()
	for shot in projectiles:
		var shot_node := shot.get("node") as Node3D
		if is_instance_valid(shot_node):
			shot_node.queue_free()
	projectiles.clear()
	var saved_research: Variant = parsed.get("research_flags", {})
	if saved_research is Dictionary:
		for key in ["armor", "optics", "logistics"]:
			research_flags[key] = bool(saved_research.get(key, false))
	for child in unit_root.get_children():
		child.queue_free()
	for child in structure_root.get_children():
		child.queue_free()
	units.clear()
	structures.clear()

	var saved_deposits: Variant = parsed.get("deposits", [])
	if saved_deposits is Array:
		for i in range(mini(deposit_stock.size(), saved_deposits.size())):
			if not saved_deposits[i] is Dictionary:
				continue
			deposit_stock[i]["amount"] = maxf(0.0, float(saved_deposits[i].get("amount", deposit_stock[i]["amount"])))
			var label := deposit_stock[i]["label"] as Label3D
			if is_instance_valid(label):
				label.text = "FIELD RESERVE  %d" % int(deposit_stock[i]["amount"])

	var saved_structures: Variant = parsed.get("structures", [])
	if saved_structures is Array:
		for entry in saved_structures:
			if not entry is Dictionary:
				continue
			_create_structure(
				int(entry.get("team", 1)),
				String(entry.get("kind", "generator")),
				_vec3_from_array(entry.get("position", []))
			)
			var created: Dictionary = structures[structures.size() - 1]
			var created_node := created.get("node") as Node3D
			if is_instance_valid(created_node):
				created_node.rotation.y = float(entry.get("rotation_y", 0.0))
			var saved_queue: Variant = entry.get("queue", [])
			created["queue"] = saved_queue.duplicate() if saved_queue is Array else []
			created["facility_key"] = String(entry.get("facility_key", created.get("facility_key", "")))
			created["production_timer"] = float(entry.get("production_timer", 0.0))
			created["ion_disabled_timer"] = maxf(0.0, float(entry.get("ion_disabled_timer", 0.0)))
			created["hp"] = clampf(float(entry.get("hp", created["max_hp"])), 0.0, float(created["max_hp"]))
			created["deposit_index"] = int(entry.get("deposit_index", -1))
			var saved_construction_progress := clampf(float(entry.get("construction_progress", 1.0)), 0.0, 1.0)
			if saved_construction_progress < 0.999:
				_begin_structure_construction(created, float(entry.get("construction_duration", 8.0)), saved_construction_progress)
			if bool(entry.get("has_map_start_offset", false)):
				created["map_start_offset"] = _vec3_from_array(entry.get("map_start_offset", []), Vector3.ZERO)
			created["health_show_timer"] = 1.0
			_update_health_display(created)

	var saved_units: Variant = parsed.get("units", [])
	if saved_units is Array:
		for entry in saved_units:
			if not entry is Dictionary:
				continue
			_create_unit(
				int(entry.get("team", 1)),
				String(entry.get("kind", "surveyor")),
				_vec3_from_array(entry.get("position", [])),
				String(entry.get("home_hangar_key", ""))
			)
			var created_unit: Dictionary = units[units.size() - 1]
			created_unit["goal"] = _vec3_from_array(entry.get("goal", []))
			created_unit["ion_slow_timer"] = maxf(0.0, float(entry.get("ion_slow_timer", 0.0)))
			created_unit["concealed"] = bool(entry.get("concealed", false))
			created_unit["hp"] = clampf(float(entry.get("hp", created_unit["max_hp"])), 0.0, float(created_unit["max_hp"]))
			created_unit["xp"] = maxf(0.0, float(entry.get("xp", 0.0)))
			created_unit["rank"] = clampi(int(entry.get("rank", 0)), 0, 3)
			var saved_gather_state := String(entry.get("gather_state", "idle"))
			created_unit["gather_state"] = saved_gather_state if ["idle", "outbound", "harvest", "return"].has(saved_gather_state) else "idle"
			created_unit["gather_deposit_index"] = int(entry.get("gather_deposit_index", -1))
			created_unit["gather_timer"] = maxf(0.0, float(entry.get("gather_timer", 0.0)))
			created_unit["cargo_alloy"] = clampf(float(entry.get("cargo_alloy", 0.0)), 0.0, float(created_unit.get("cargo_capacity", SUPPLY_CARGO_CAPACITY)))
			if bool(entry.get("has_map_start_offset", false)):
				created_unit["map_start_offset"] = _vec3_from_array(entry.get("map_start_offset", []), Vector3.ZERO)
			created_unit["health_show_timer"] = 1.0
			created_unit["target_unit_id"] = 0
			created_unit["target_structure_id"] = 0
			created_unit["repair_target_id"] = 0
			_update_health_display(created_unit)
			if int(created_unit["rank"]) > 0:
				var rank_label := created_unit["rank_label"] as Label3D
				rank_label.text = "I" if int(created_unit["rank"]) == 1 else ("II" if int(created_unit["rank"]) == 2 else "III")
				rank_label.visible = true

	control_groups = {"1": [], "2": [], "3": [], "4": []}
	var saved_groups: Variant = parsed.get("control_groups", {})
	if saved_groups is Dictionary:
		for group_key in ["1", "2", "3", "4"]:
			var indices: Variant = saved_groups.get(group_key, [])
			if not indices is Array:
				continue
			for index in indices:
				var unit_index := int(index)
				if unit_index >= 0 and unit_index < units.size():
					control_groups[group_key].append(units[unit_index])

	var saved_sites: Variant = parsed.get("sites", [])
	if saved_sites is Array:
		for i in range(mini(sites.size(), saved_sites.size())):
			if not saved_sites[i] is Dictionary:
				continue
			sites[i]["owner"] = int(saved_sites[i].get("owner", 0))
			sites[i]["progress"] = clampf(float(saved_sites[i].get("progress", 0.5)), 0.0, 1.0)
			_update_site_visual(sites[i])

	if parsed.has("map_id"):
		_apply_map_visuals(selected_map_id)
		_apply_map_layout(selected_map_id, false)

	general_rank = clampi(int(parsed.get("general_rank", 1)), 1, 3)
	command_points_cap = maxi(3, int(parsed.get("command_points_cap", 2 + general_rank)))
	command_points = clampi(int(parsed.get("command_points", 1)), 0, command_points_cap)
	command_power_cooldown = maxf(0.0, float(parsed.get("command_power_cooldown", 0.0)))
	ion_cascade_cooldown = maxf(0.0, float(parsed.get("ion_cascade_cooldown", 0.0)))
	rapid_fabrication_timer = maxf(0.0, float(parsed.get("rapid_fabrication_timer", 0.0)))
	rewarded_relay_names.clear()
	var saved_relay_rewards: Variant = parsed.get("rewarded_relay_names", [])
	if saved_relay_rewards is Array:
		for relay_name in saved_relay_rewards:
			if not rewarded_relay_names.has(String(relay_name)):
				rewarded_relay_names.append(String(relay_name))
	var saved_resources: Variant = parsed.get("resources", {})
	if saved_resources is Dictionary:
		resources["alloy"] = float(saved_resources.get("alloy", resources["alloy"]))
		resources["energy"] = float(saved_resources.get("energy", resources["energy"]))
	credits = clampf(float(parsed.get("credits", 1000.0)), 0.0, 9999999.0)
	var saved_market_stock: Variant = parsed.get("market_stock", {})
	if saved_market_stock is Dictionary:
		market_stock["alloy"] = clampf(float(saved_market_stock.get("alloy", market_stock["alloy"])), 0.0, 5000.0)
		market_stock["energy"] = clampf(float(saved_market_stock.get("energy", market_stock["energy"])), 0.0, 5000.0)
	market_ledger.clear()
	var saved_market_ledger: Variant = parsed.get("market_ledger", [])
	if saved_market_ledger is Array:
		for entry in saved_market_ledger.slice(maxi(0, saved_market_ledger.size() - 12)):
			if entry is Dictionary and ["alloy", "energy"].has(String(entry.get("resource", ""))) and ["buy", "sell"].has(String(entry.get("side", ""))):
				market_ledger.append(entry.duplicate(true))
	enemy_resources = float(parsed.get("enemy_resources", enemy_resources))
	player_rally_point = _vec3_from_array(parsed.get("player_rally_point", []), player_rally_point)
	rally_marker.position = player_rally_point
	player_hold = float(parsed.get("player_hold", 0.0))
	rival_hold = float(parsed.get("rival_hold", 0.0))
	mission_key = String(parsed.get("mission_key", "relay_belt"))
	active_command_profile = String(parsed.get("command_profile", active_command_profile))
	active_ai_difficulty = String(parsed.get("difficulty", active_ai_difficulty))
	var loaded_mission: Dictionary = mission_director.call("get_mission", mission_key)
	mission_objective_mode = String(loaded_mission.get("objective", "network"))
	win_hold_seconds = float(loaded_mission.get("hold_seconds", WIN_HOLD_SECONDS))
	mission_opening_seconds = float(loaded_mission.get("opening_seconds", 300.0))
	match_time_limit = float(loaded_mission.get("time_limit", 420.0))
	match_elapsed = clampf(float(parsed.get("match_elapsed", 0.0)), 0.0, match_time_limit)
	player_units_lost = maxi(0, int(parsed.get("player_units_lost", 0)))
	rival_units_lost = maxi(0, int(parsed.get("rival_units_lost", 0)))
	if is_instance_valid(hud_hold):
		hud_hold.max_value = win_hold_seconds
	formation_mode = String(parsed.get("formation_mode", "LINE"))
	if not ["LINE", "COLUMN", "WEDGE"].has(formation_mode):
		formation_mode = "LINE"
	camera.position = _vec3_from_array(parsed.get("camera_position", []), camera.position)
	camera.size = clampf(float(parsed.get("camera_size", camera.size)), CAMERA_MIN_SIZE, CAMERA_MAX_SIZE)
	camera_zoom_target = camera.size
	last_tapped_unit_id = 0
	_create_fog_shroud()
	var saved_fog: Variant = parsed.get("fog_explored", [])
	if saved_fog is Array:
		if saved_fog.size() == fog_explored_tiles.size():
			for fog_index in range(fog_explored_tiles.size()):
				fog_explored_tiles[fog_index] = bool(saved_fog[fog_index])
		elif saved_fog.size() == 256:
			# Migrate the former 16x16, 184-unit exploration grid into the expanded world.
			for old_x in range(16):
				for old_z in range(16):
					if not bool(saved_fog[old_x * 16 + old_z]):
						continue
					var old_center := Vector3(-92.0 + (float(old_x) + 0.5) * 11.5, 0.0, -92.0 + (float(old_z) + 0.5) * 11.5)
					var migrated_index := _fog_cell_index_for(old_center)
					if migrated_index >= 0:
						fog_explored_tiles[migrated_index] = true
	_rebuild_navigation()
	_update_fog_of_war()
	if is_instance_valid(formation_button):
		formation_button.text = FrontlineLocale.text_for("action.formation") + "  /  " + FrontlineLocale.text_for("formation." + formation_mode.to_lower())
	hud_status.text = FrontlineLocale.text_for("status.restored")
	_refresh_hud()
	autosave_timer = 0.0



func _panel_style(color: Color, radius: int, border: Color = Color(0.38, 0.62, 0.62, 0.70)) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.corner_radius_top_left = radius
	style.corner_radius_top_right = radius
	style.corner_radius_bottom_left = radius
	style.corner_radius_bottom_right = radius
	style.border_width_left = 1
	style.border_width_right = 1
	style.border_width_top = 1
	style.border_width_bottom = 1
	style.border_color = border
	style.shadow_color = Color(0.0, 0.012, 0.018, 0.38)
	style.shadow_size = 7
	style.shadow_offset = Vector2(0.0, 3.0)
	style.content_margin_left = 14.0
	style.content_margin_right = 14.0
	style.content_margin_top = 8.0
	style.content_margin_bottom = 8.0
	return style


func _make_label(text_value: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	font_size = maxi(font_size, 13)
	if text_value.find(".") >= 0:
		label.set_meta("frontline_translation_key", text_value)
		label.text = FrontlineLocale.text_for(text_value)
	else:
		label.text = text_value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	return label


func _create_command_grid_tab(tab_name: String, columns: int) -> GridContainer:
	var scroll := ScrollContainer.new()
	scroll.name = tab_name
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll.follow_focus = true
	command_tabs.add_child(scroll)
	var grid := GridContainer.new()
	grid.name = tab_name + "Commands"
	grid.columns = columns
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 5)
	scroll.add_child(grid)
	return grid


func _command_button_caption(title: String) -> String:
	var label := FrontlineLocale.text_for(title)
	var kind := title.get_slice(".", 1)
	var building_costs := {
		"extractor": [135, 45],
		"generator": [115, 85],
		"relay": [100, 125],
		"bastion": [230, 150],
		"research_lab": [210, 135],
		"hangar": [265, 170],
		"workshop": [210, 120],
		"trade_exchange": [260, 110]
	}
	if building_costs.has(kind):
		var cost: Array = building_costs[kind]
		return "%s\n$%d  •  ⚡%d" % [label, int(cost[0]), int(cost[1])]
	var unit_kinds := ["surveyor", "engineer", "ranger", "sentinel", "strider", "bulwark", "aegis", "vanguard", "skyguard", "wraith", "falcon", "scout_drone"]
	if unit_kinds.has(kind):
		var profile := _unit_rules(kind)
		return "%s\n$%d  •  ⚡%d" % [label, int(profile.get("alloy", 0)), int(profile.get("energy", 0))]
	return label



func _build_market_board() -> void:
	market_board = ScrollContainer.new()
	market_board.name = "MarketBoard"
	market_board.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	market_board.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	market_board.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	market_board.size_flags_vertical = Control.SIZE_EXPAND_FILL
	command_tabs.add_child(market_board)
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 7)
	market_board.add_child(content)
	content.add_child(_make_label("market.title", 18, UI_GOLD))
	var note := _make_label("market.offline_note", 12, UI_INK)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(note)
	market_balance_label = _make_label("market.balance", 15, UI_GOLD)
	content.add_child(market_balance_label)
	var amount_row := HBoxContainer.new()
	amount_row.add_theme_constant_override("separation", 8)
	content.add_child(amount_row)
	amount_row.add_child(_make_label("market.amount_label", 13, UI_INK))
	var decrease := Button.new()
	decrease.name = "MarketQuantityDecrease"
	decrease.text = "− 50"
	decrease.custom_minimum_size = Vector2(76.0, 48.0)
	decrease.pressed.connect(_change_market_quantity.bind(-50))
	amount_row.add_child(decrease)
	market_quantity_label = _make_label("", 15, Color(0.95, 0.89, 0.72))
	market_quantity_label.custom_minimum_size = Vector2(92.0, 0.0)
	market_quantity_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	amount_row.add_child(market_quantity_label)
	var increase := Button.new()
	increase.name = "MarketQuantityIncrease"
	increase.text = "+ 50"
	increase.custom_minimum_size = Vector2(76.0, 48.0)
	increase.pressed.connect(_change_market_quantity.bind(50))
	amount_row.add_child(increase)
	content.add_child(_make_label("market.alloy_heading", 14, Color(0.12, 0.40, 0.43)))
	market_alloy_quote_label = _make_label("", 12, UI_INK)
	market_alloy_quote_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(market_alloy_quote_label)
	var alloy_actions := HBoxContainer.new()
	alloy_actions.add_theme_constant_override("separation", 6)
	content.add_child(alloy_actions)
	_add_market_button(alloy_actions, "market.buy_alloy", func(): _execute_market_transaction("alloy", market_quantity, true))
	_add_market_button(alloy_actions, "market.sell_alloy", func(): _execute_market_transaction("alloy", market_quantity, false))
	content.add_child(_make_label("market.energy_heading", 14, Color(0.12, 0.40, 0.43)))
	market_energy_quote_label = _make_label("", 12, UI_INK)
	market_energy_quote_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(market_energy_quote_label)
	var energy_actions := HBoxContainer.new()
	energy_actions.add_theme_constant_override("separation", 6)
	content.add_child(energy_actions)
	_add_market_button(energy_actions, "market.buy_energy", func(): _execute_market_transaction("energy", market_quantity, true))
	_add_market_button(energy_actions, "market.sell_energy", func(): _execute_market_transaction("energy", market_quantity, false))
	market_last_trade_label = _make_label("market.no_trades", 11, UI_MUTED)
	market_last_trade_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(market_last_trade_label)
	_refresh_market_board()


func _add_market_button(parent: Container, key: String, action: Callable) -> void:
	var button := Button.new()
	button.set_meta("frontline_translation_key", key)
	button.text = FrontlineLocale.text_for(key)
	button.custom_minimum_size = Vector2(0.0, 48.0)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.focus_mode = Control.FOCUS_ALL
	button.add_theme_font_size_override("font_size", 12)
	button.add_theme_color_override("font_color", LIGHT_TEXT)
	button.add_theme_stylebox_override("normal", _panel_style(Color(0.075, 0.16, 0.18, 0.98), 9))
	button.add_theme_stylebox_override("hover", _panel_style(Color(0.12, 0.29, 0.29, 1.0), 9))
	button.pressed.connect(action)
	parent.add_child(button)


func _change_market_quantity(delta: int) -> void:
	market_quantity = clampi(market_quantity + delta, 50, 500)
	_refresh_market_board()


func _market_unit_price(resource: String, buying: bool) -> float:
	if not ["alloy", "energy"].has(resource):
		return 0.0
	var stock := float(market_stock.get(resource, 0.0))
	var supply_factor := clampf(1.0 + (1200.0 - stock) / 4000.0, 0.75, 1.25)
	var base_price := 1.25
	if resource == "alloy":
		base_price = 1.25 if buying else 0.82
	else:
		base_price = 1.05 if buying else 0.70
	return base_price * supply_factor


func _market_quote(resource: String, quantity: int, buying: bool) -> int:
	if quantity <= 0 or not ["alloy", "energy"].has(resource):
		return 0
	var value := _market_unit_price(resource, buying) * float(quantity)
	return maxi(1, int(ceil(value))) if buying else maxi(0, int(floor(value)))


func _execute_market_transaction(resource: String, quantity: int, buying: bool) -> bool:
	if training_mode or not operation_active or match_finished:
		hud_status.text = FrontlineLocale.text_for("status.market_unavailable")
		return false
	if not ["alloy", "energy"].has(resource) or quantity < 50 or quantity > 500 or quantity % 50 != 0:
		hud_status.text = FrontlineLocale.text_for("status.market_invalid")
		return false
	var current_stock := float(market_stock.get(resource, 0.0))
	var total := _market_quote(resource, quantity, buying)
	if buying:
		if current_stock < float(quantity):
			hud_status.text = FrontlineLocale.text_for("status.market_stock_short")
			return false
		var free_capacity := _resource_storage_capacity(1) - float(resources.get(resource, 0.0))
		if free_capacity < float(quantity):
			hud_status.text = FrontlineLocale.text_for("status.market_storage_short")
			return false
		if credits < float(total):
			hud_status.text = FrontlineLocale.text_for("status.market_credit_short")
			return false
		credits -= float(total)
		resources[resource] = float(resources[resource]) + float(quantity)
		market_stock[resource] = current_stock - float(quantity)
	else:
		if float(resources.get(resource, 0.0)) < float(quantity):
			hud_status.text = FrontlineLocale.text_for("status.market_resource_short")
			return false
		if current_stock + float(quantity) > 5000.0:
			hud_status.text = FrontlineLocale.text_for("status.market_market_full")
			return false
		if credits + float(total) > 9999999.0:
			hud_status.text = FrontlineLocale.text_for("status.market_wallet_full")
			return false
		credits += float(total)
		resources[resource] = float(resources[resource]) - float(quantity)
		market_stock[resource] = current_stock + float(quantity)
	credits = clampf(credits, 0.0, 9999999.0)
	market_ledger.append({"resource": resource, "quantity": quantity, "side": "buy" if buying else "sell", "credits": total})
	while market_ledger.size() > 12:
		market_ledger.pop_front()
	var side_name := FrontlineLocale.text_for("market.bought" if buying else "market.sold")
	hud_status.text = FrontlineLocale.text_for("status.market_success") % [side_name, quantity, FrontlineLocale.text_for("hud." + resource), total]
	_save_game(false)
	_refresh_hud()
	return true


func _refresh_market_board() -> void:
	if not is_instance_valid(market_board):
		return
	if is_instance_valid(market_balance_label):
		market_balance_label.text = FrontlineLocale.text_for("market.balance") % int(credits)
	if is_instance_valid(market_quantity_label):
		market_quantity_label.text = FrontlineLocale.text_for("market.quantity") % market_quantity
	if is_instance_valid(market_alloy_quote_label):
		market_alloy_quote_label.text = FrontlineLocale.text_for("market.quote") % [int(market_stock.get("alloy", 0.0)), _market_quote("alloy", 100, true), _market_quote("alloy", 100, false)]
	if is_instance_valid(market_energy_quote_label):
		market_energy_quote_label.text = FrontlineLocale.text_for("market.quote") % [int(market_stock.get("energy", 0.0)), _market_quote("energy", 100, true), _market_quote("energy", 100, false)]
	if is_instance_valid(market_last_trade_label):
		if market_ledger.is_empty():
			market_last_trade_label.text = FrontlineLocale.text_for("market.no_trades")
		else:
			var last: Dictionary = market_ledger.back()
			var bought := String(last.get("side", "buy")) == "buy"
			market_last_trade_label.text = FrontlineLocale.text_for("market.last_trade") % [FrontlineLocale.text_for("market.bought" if bought else "market.sold"), int(last.get("quantity", 0)), FrontlineLocale.text_for("hud." + String(last.get("resource", "alloy"))), int(last.get("credits", 0))]


func _build_layout_preview() -> void:
	layout_preview = MeshInstance3D.new()
	layout_preview.name = "BaseLayoutPlacementPreview"
	var footprint := BoxMesh.new()
	footprint.size = Vector3(6.0, 0.08, 6.0)
	layout_preview.mesh = footprint
	layout_preview.position.y = 0.12
	layout_preview.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	layout_preview_material = StandardMaterial3D.new()
	layout_preview_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	layout_preview_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	layout_preview_material.albedo_color = Color(0.25, 0.82, 0.52, 0.38)
	layout_preview.material_override = layout_preview_material
	layout_preview.visible = false
	world_root.add_child(layout_preview)


func _build_layout_editor_panel() -> void:
	layout_edit_panel = PanelContainer.new()
	layout_edit_panel.name = "StructureLayoutEditor"
	layout_edit_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	layout_edit_panel.offset_left = -282.0
	layout_edit_panel.offset_right = 282.0
	layout_edit_panel.offset_top = 188.0
	layout_edit_panel.offset_bottom = 302.0
	layout_edit_panel.visible = false
	layout_edit_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	layout_edit_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.91, 0.88, 0.78, 0.97), 14))
	ui_root.add_child(layout_edit_panel)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 5)
	layout_edit_panel.add_child(content)
	layout_edit_status_label = _make_label("layout.instruction", 13, Color(0.12, 0.20, 0.18))
	layout_edit_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(layout_edit_status_label)
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 5)
	content.add_child(actions)
	layout_rotate_button = _make_layout_button(actions, "layout.rotate", _rotate_structure_layout)
	layout_confirm_button = _make_layout_button(actions, "layout.confirm", _confirm_structure_layout_edit)
	layout_cancel_button = _make_layout_button(actions, "layout.cancel", _cancel_structure_layout_edit)


func _make_layout_button(parent: Container, key: String, action: Callable) -> Button:
	var button := Button.new()
	button.set_meta("frontline_translation_key", key)
	button.text = FrontlineLocale.text_for(key)
	button.custom_minimum_size = Vector2(0.0, 48.0)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.focus_mode = Control.FOCUS_ALL
	button.add_theme_font_size_override("font_size", 12)
	button.add_theme_color_override("font_color", Color(0.97, 0.96, 0.89))
	button.add_theme_stylebox_override("normal", _panel_style(Color(0.10, 0.20, 0.19, 0.98), 9))
	button.add_theme_stylebox_override("hover", _panel_style(Color(0.16, 0.32, 0.28, 1.0), 9))
	button.pressed.connect(action)
	parent.add_child(button)
	return button


func _can_edit_selected_structure() -> bool:
	if training_mode or match_finished or selected_structure.is_empty():
		return false
	if int(selected_structure.get("team", -1)) != 1 or String(selected_structure.get("kind", "")) == "command":
		return false
	return float(selected_structure.get("construction_progress", 1.0)) >= 0.999


func _begin_structure_layout_edit() -> void:
	if not _can_edit_selected_structure():
		hud_status.text = FrontlineLocale.text_for("status.layout_locked")
		return
	var node := selected_structure.get("node") as Node3D
	if not is_instance_valid(node):
		return
	placement_mode = ""
	gather_target_mode = false
	rally_mode = false
	attack_move_mode = false
	layout_edit_building = selected_structure
	layout_edit_origin_position = node.position
	layout_edit_origin_rotation = node.rotation.y
	layout_edit_candidate_position = node.position
	layout_edit_candidate_rotation = node.rotation.y
	layout_edit_mode = true
	layout_edit_valid = true
	layout_preview.visible = true
	layout_edit_panel.visible = true
	_update_layout_preview()
	hud_status.text = FrontlineLocale.text_for("status.layout_active")
	_refresh_hud()


func _structure_layout_radius(kind: String) -> float:
	match kind:
		"command":
			return 5.6
		"workshop", "research_lab":
			return 3.5
		"warehouse":
			return 4.2
		"hangar":
			return 6.5
		"extractor":
			return 2.6
		"generator", "relay", "bastion":
			return 2.9
		_:
			return 3.2


func _snap_layout_position(point: Vector3) -> Vector3:
	return Vector3(round(point.x / 4.0) * 4.0, 0.0, round(point.z / 4.0) * 4.0)


func _is_structure_layout_valid(building: Dictionary, candidate: Vector3) -> bool:
	if building.is_empty() or not structures.has(building):
		return false
	var node := building.get("node") as Node3D
	if not is_instance_valid(node):
		return false
	var kind := String(building.get("kind", ""))
	if int(building.get("team", -1)) != 1 or kind == "command":
		return false
	var radius := _structure_layout_radius(kind)
	if absf(candidate.x) > MAP_LIMIT - radius or absf(candidate.z) > MAP_LIMIT - radius:
		return false
	var network_link := false
	for other in structures:
		if other == building:
			continue
		var other_node := other.get("node") as Node3D
		if not is_instance_valid(other_node):
			continue
		var distance := Vector2(other_node.position.x - candidate.x, other_node.position.z - candidate.z).length()
		if int(other.get("team", -1)) == 1 and distance <= 17.0:
			network_link = true
		var other_radius := _structure_layout_radius(String(other.get("kind", "")))
		var clearance := maxf(5.2, (radius + other_radius) * 0.72)
		if distance < clearance:
			return false
	if not network_link:
		return false
	if kind == "extractor":
		var deposit_index := int(building.get("deposit_index", -1))
		if deposit_index < 0 or deposit_index >= resource_deposits.size():
			return false
		var deposit := resource_deposits[deposit_index]
		if Vector2(deposit.x - candidate.x, deposit.z - candidate.z).length() > 5.2:
			return false
	return true


func _preview_structure_layout_at(point: Vector3) -> void:
	if not layout_edit_mode or layout_edit_building.is_empty():
		return
	var node := layout_edit_building.get("node") as Node3D
	if not is_instance_valid(node):
		_cancel_structure_layout_edit(false)
		return
	layout_edit_candidate_position = _snap_layout_position(point)
	node.position = layout_edit_candidate_position
	node.rotation.y = layout_edit_candidate_rotation
	layout_edit_valid = _is_structure_layout_valid(layout_edit_building, layout_edit_candidate_position)
	_update_layout_preview()
	if is_instance_valid(layout_edit_status_label):
		layout_edit_status_label.text = FrontlineLocale.text_for("layout.valid" if layout_edit_valid else "layout.invalid")
	_refresh_hud()


func _update_layout_preview() -> void:
	if not layout_edit_mode or layout_edit_building.is_empty() or not is_instance_valid(layout_preview):
		return
	var kind := String(layout_edit_building.get("kind", ""))
	var radius := _structure_layout_radius(kind)
	var footprint := layout_preview.mesh as BoxMesh
	if is_instance_valid(footprint):
		footprint.size = Vector3(radius * 2.0, 0.08, radius * 2.0)
	layout_preview.position = Vector3(layout_edit_candidate_position.x, 0.12, layout_edit_candidate_position.z)
	layout_preview.rotation.y = layout_edit_candidate_rotation
	layout_preview_material.albedo_color = Color(0.23, 0.78, 0.43, 0.40) if layout_edit_valid else Color(0.90, 0.23, 0.18, 0.40)


func _rotate_structure_layout() -> void:
	if not layout_edit_mode:
		return
	layout_edit_candidate_rotation = wrapf(layout_edit_candidate_rotation + PI * 0.5, 0.0, TAU)
	var node := layout_edit_building.get("node") as Node3D
	if is_instance_valid(node):
		node.rotation.y = layout_edit_candidate_rotation
	_update_layout_preview()
	if is_instance_valid(layout_edit_status_label):
		layout_edit_status_label.text = FrontlineLocale.text_for("layout.rotated")


func _confirm_structure_layout_edit() -> void:
	if not layout_edit_mode:
		return
	var node := layout_edit_building.get("node") as Node3D
	if not is_instance_valid(node):
		_cancel_structure_layout_edit(false)
		return
	layout_edit_valid = _is_structure_layout_valid(layout_edit_building, layout_edit_candidate_position)
	if not layout_edit_valid:
		hud_status.text = FrontlineLocale.text_for("status.layout_invalid")
		if is_instance_valid(layout_edit_status_label):
			layout_edit_status_label.text = FrontlineLocale.text_for("layout.invalid")
		return
	node.position = layout_edit_candidate_position
	node.rotation.y = layout_edit_candidate_rotation
	layout_edit_mode = false
	layout_edit_building = {}
	layout_preview.visible = false
	layout_edit_panel.visible = false
	_rebuild_navigation()
	hud_status.text = FrontlineLocale.text_for("status.layout_saved")
	_refresh_hud()
	_save_game(false)


func _cancel_structure_layout_edit(show_status: bool = true) -> void:
	if not layout_edit_mode:
		return
	var node := layout_edit_building.get("node") as Node3D
	if is_instance_valid(node):
		node.position = layout_edit_origin_position
		node.rotation.y = layout_edit_origin_rotation
	layout_edit_mode = false
	layout_edit_building = {}
	layout_preview.visible = false
	layout_edit_panel.visible = false
	if show_status and is_instance_valid(hud_status):
		hud_status.text = FrontlineLocale.text_for("status.layout_cancelled")
	_refresh_hud()


func _add_action_button(parent: Container, title: String, action: Callable) -> void:
	var button := Button.new()
	if title.find(".") >= 0:
		button.set_meta("frontline_translation_key", title)
		button.text = _command_button_caption(title)
	else:
		button.text = title
	button.custom_minimum_size = Vector2(0.0, 64.0)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.focus_mode = Control.FOCUS_ALL
	button.add_theme_font_size_override("font_size", 12)
	button.add_theme_color_override("font_color", Color(0.93, 0.97, 0.95))
	button.add_theme_color_override("font_hover_color", Color(1.0, 0.96, 0.83))
	button.add_theme_color_override("font_pressed_color", Color(1.0, 0.91, 0.68))
	var normal_style := _panel_style(Color(0.075, 0.16, 0.18, 0.98), 10)
	button.set_meta("frontline_normal_style", normal_style)
	button.add_theme_stylebox_override("normal", normal_style)
	button.add_theme_stylebox_override("hover", _panel_style(Color(0.12, 0.29, 0.29, 1.0), 10))
	button.add_theme_stylebox_override("pressed", _panel_style(Color(0.09, 0.30, 0.30, 1.0), 10))
	button.add_theme_stylebox_override("focus", _panel_style(Color(0.09, 0.24, 0.25, 1.0), 10, Color(0.92, 0.70, 0.39, 1.0)))
	button.add_theme_stylebox_override("disabled", _panel_style(Color(0.045, 0.075, 0.08, 0.90), 10, Color(0.22, 0.32, 0.32, 0.45)))
	button.pressed.connect(action)
	parent.add_child(button)




func _apply_hud_responsive_layout(viewport_size: Vector2 = Vector2.ZERO) -> void:
	if not is_instance_valid(ui_root):
		return
	var measured_size := viewport_size
	if measured_size.x <= 1.0 or measured_size.y <= 1.0:
		measured_size = get_viewport().get_visible_rect().size
	if measured_size.x <= 1.0 or measured_size.y <= 1.0:
		return

	var compact := measured_size.x < 1100.0 or measured_size.y < 820.0
	hud_compact_layout = compact
	var has_deck_context := not selected_units.is_empty() or not selected_structure.is_empty() or command_context_override_page >= 0 or layout_edit_mode or placement_mode != "" or rally_mode
	for mobile_row in [mobile_control_mode_row, mobile_group_header_row, mobile_group_slots_row]:
		if is_instance_valid(mobile_row):
			mobile_row.visible = compact
	var deck_panel := ui_root.get_node_or_null("CommandDeck") as PanelContainer
	var objective_panel := ui_root.get_node_or_null("ObjectiveBanner") as PanelContainer
	var camera_controls := ui_root.get_node_or_null("CameraControls") as HBoxContainer
	if not is_instance_valid(deck_panel):
		return

	if compact:
		deck_panel.offset_top = -166.0 if has_deck_context else -58.0
		deck_panel.offset_bottom = -10.0
		var mini_width := clampf(measured_size.x * 0.17, 120.0, 146.0)
		if is_instance_valid(minimap):
			minimap.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
			minimap.offset_left = -(mini_width + 14.0)
			minimap.offset_right = -14.0
			minimap.offset_top = 92.0
			minimap.offset_bottom = 162.0
			minimap.custom_minimum_size = Vector2(mini_width, 70.0)
		if is_instance_valid(camera_controls):
			camera_controls.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
			camera_controls.offset_left = -(mini_width + 14.0)
			camera_controls.offset_right = -14.0
			camera_controls.offset_top = 164.0
			camera_controls.offset_bottom = 212.0
			camera_controls.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			for child in camera_controls.get_children():
				if child is Button:
					(child as Button).custom_minimum_size = Vector2(0.0, 48.0)
		if is_instance_valid(objective_panel):
			var objective_half_width := minf(210.0, maxf(170.0, measured_size.x * 0.28))
			objective_panel.offset_left = -objective_half_width
			objective_panel.offset_right = objective_half_width
			objective_panel.offset_top = 72.0
			objective_panel.offset_bottom = 124.0
		for resource_label in [hud_alloy, hud_energy, hud_credits]:
			if is_instance_valid(resource_label):
				resource_label.add_theme_font_size_override("font_size", 15)
		if is_instance_valid(hud_timer):
			hud_timer.add_theme_font_size_override("font_size", 12)
		if is_instance_valid(hud_objective):
			hud_objective.add_theme_font_size_override("font_size", 14)
		if is_instance_valid(hud_production):
			hud_production.add_theme_font_size_override("font_size", 11)
		if is_instance_valid(hud_hold):
			hud_hold.custom_minimum_size = Vector2(0.0, 4.0)
		var selection_panel := ui_root.find_child("SelectionReadoutPanel", true, false) as PanelContainer
		if is_instance_valid(selection_panel):
			selection_panel.custom_minimum_size = Vector2(198.0, 0.0)
		if is_instance_valid(hud_structure_image):
			hud_structure_image.visible = false
		if is_instance_valid(hud_structure_description):
			hud_structure_description.visible = false
	else:
		deck_panel.offset_top = -206.0 if has_deck_context else -58.0
		deck_panel.offset_bottom = -12.0
		if is_instance_valid(minimap):
			minimap.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
			minimap.offset_left = -178.0
			minimap.offset_right = -18.0
			minimap.offset_top = 94.0
			minimap.offset_bottom = 184.0
			minimap.custom_minimum_size = Vector2(160.0, 90.0)
		if is_instance_valid(camera_controls):
			camera_controls.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
			camera_controls.offset_left = -178.0
			camera_controls.offset_right = -18.0
			camera_controls.offset_top = 188.0
			camera_controls.offset_bottom = 236.0
			camera_controls.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			for child in camera_controls.get_children():
				if child is Button:
					(child as Button).custom_minimum_size = Vector2(0.0, 48.0)
		if is_instance_valid(objective_panel):
			objective_panel.offset_left = -280.0
			objective_panel.offset_right = 280.0
			objective_panel.offset_top = 72.0
			objective_panel.offset_bottom = 124.0
		for resource_label in [hud_alloy, hud_energy, hud_credits]:
			if is_instance_valid(resource_label):
				resource_label.add_theme_font_size_override("font_size", 16)
		if is_instance_valid(hud_timer):
			hud_timer.add_theme_font_size_override("font_size", 13)
		if is_instance_valid(hud_objective):
			hud_objective.add_theme_font_size_override("font_size", 16)
		if is_instance_valid(hud_production):
			hud_production.add_theme_font_size_override("font_size", 14)
		if is_instance_valid(hud_hold):
			hud_hold.custom_minimum_size = Vector2(0.0, 4.0)
		var wide_selection_panel := ui_root.find_child("SelectionReadoutPanel", true, false) as PanelContainer
		if is_instance_valid(wide_selection_panel):
			wide_selection_panel.custom_minimum_size = Vector2(242.0, 0.0)
		if is_instance_valid(hud_structure_image):
			hud_structure_image.visible = not selected_structure.is_empty()
		if is_instance_valid(hud_structure_description):
			hud_structure_description.visible = not selected_structure.is_empty()


func _refresh_command_context() -> void:
	if not is_instance_valid(command_tabs) or not is_instance_valid(command_context_title):
		return
	var has_selection := not selected_units.is_empty() or not selected_structure.is_empty()
	var page_index := -1
	var title_key := "context.empty_title"
	var hint_key := "context.empty_body"
	var show_quick := false
	var surveyor_only := false

	if not selected_structure.is_empty():
		var kind := String(selected_structure.get("kind", ""))
		match kind:
			"command":
				page_index = 0
				title_key = "context.command"
				hint_key = "context.command_hint"
			"workshop":
				page_index = 2
				title_key = "context.workshop"
				hint_key = "context.workshop_hint"
			"hangar":
				page_index = 3
				title_key = "context.hangar"
				hint_key = "context.hangar_hint"
			"research_lab":
				page_index = 5
				title_key = "context.research"
				hint_key = "context.research_hint"
			"trade_exchange":
				page_index = 8
				title_key = "context.trade_exchange"
				hint_key = "context.trade_exchange_hint"
			_:
				title_key = "context.passive"
				hint_key = "context.passive_hint"
	elif not selected_units.is_empty():
		var kinds: Array[String] = []
		for actor in selected_units:
			var unit_kind := String(actor.get("kind", ""))
			if not kinds.has(unit_kind):
				kinds.append(unit_kind)
		if kinds.size() == 1 and kinds[0] == "engineer":
			page_index = 0
			title_key = "context.engineer"
			hint_key = "context.engineer_hint"
			show_quick = true
		elif kinds.size() == 1 and kinds[0] == "surveyor":
			page_index = 1
			title_key = "context.surveyor"
			hint_key = "context.surveyor_hint"
			show_quick = true
			surveyor_only = true
		else:
			page_index = 4
			title_key = "context.units"
			hint_key = "context.units_hint"
			show_quick = true
	elif command_context_override_page == 6:
		page_index = 6
		title_key = "context.operations"
		hint_key = "context.operations_hint"
	elif command_context_override_page == 7:
		page_index = 7
		title_key = "context.general"
		hint_key = "context.general_hint"
	elif command_context_override_page == 8:
		page_index = 8
		title_key = "context.market"
		hint_key = "context.market_hint"

	if page_index >= 0:
		command_tabs.current_tab = page_index
	command_tabs.visible = page_index >= 0
	command_context_title.text = FrontlineLocale.text_for(title_key)
	command_context_title.visible = has_selection or page_index >= 0
	command_context_title.tooltip_text = FrontlineLocale.text_for(hint_key)
	command_context_hint.text = ""
	command_context_hint.visible = false
	command_context_empty.visible = false
	var context_copy := ui_root.find_child("CommandContextCopy", true, false) as Control
	if is_instance_valid(context_copy):
		context_copy.visible = has_selection or page_index >= 0
	var selection_panel := ui_root.find_child("SelectionReadoutPanel", true, false) as Control
	if is_instance_valid(selection_panel):
		selection_panel.visible = has_selection
	var deck_panel := ui_root.get_node_or_null("CommandDeck") as PanelContainer
	if is_instance_valid(deck_panel):
		var expanded := has_selection or page_index >= 0 or layout_edit_mode or placement_mode != "" or rally_mode
		deck_panel.offset_top = (-166.0 if hud_compact_layout else -206.0) if expanded else -58.0
		deck_panel.offset_bottom = -10.0 if hud_compact_layout else -12.0
	if is_instance_valid(quick_command_grid):
		quick_command_grid.visible = show_quick
	if is_instance_valid(market_shortcut):
		market_shortcut.visible = not layout_edit_mode
	if is_instance_valid(layout_edit_shortcut):
		layout_edit_shortcut.visible = _can_edit_selected_structure() and not layout_edit_mode

	for page in command_tabs.get_children():
		for node in page.find_children("*", "Button", true, false):
			node.visible = true
	if page_index == 1 and surveyor_only:
		var surveyor_page := command_tabs.get_child(1)
		for node in surveyor_page.find_children("*", "Button", true, false):
			var button := node as Button
			button.visible = String(button.get_meta("frontline_translation_key", "")) == "action.gather"


func _show_management_page(page_index: int) -> void:
	if layout_edit_mode:
		_cancel_structure_layout_edit(false)
	_clear_selection()
	command_context_override_page = page_index
	_refresh_hud()


func _refresh_hud() -> void:
	if not is_instance_valid(hud_alloy):
		return
	_refresh_economy_visuals()
	var storage_capacity := int(_resource_storage_capacity(1))
	var net_sign := "+" if energy_income_rate >= 0.0 else "−"
	var net_rate_text := "%s%.1f/s" % [net_sign, absf(energy_income_rate)]
	var full_alloy_text := "%s  %d/%d  +%.1f/s" % [FrontlineLocale.text_for("hud.alloy"), int(resources["alloy"]), storage_capacity, alloy_income_rate]
	var full_energy_text := "%s  %d/%d  %s  %s %.1f/s" % [FrontlineLocale.text_for("hud.energy"), int(resources["energy"]), storage_capacity, net_rate_text, FrontlineLocale.text_for("hud.upkeep"), energy_upkeep_rate]
	var full_credits_text := "%s  %d  +%.1f/s" % [FrontlineLocale.text_for("hud.credits"), int(credits), credits_income_rate]
	hud_alloy.text = "%s  %d" % [FrontlineLocale.text_for("hud.alloy"), int(resources["alloy"])]
	hud_credits.text = "%s  %d" % [FrontlineLocale.text_for("hud.credits"), int(credits)]
	hud_energy.text = "%s  %d" % [FrontlineLocale.text_for("hud.energy"), int(resources["energy"])]
	hud_alloy.tooltip_text = full_alloy_text + "\n" + FrontlineLocale.text_for("economy.help.alloy_body")
	hud_energy.tooltip_text = full_energy_text + "\n" + FrontlineLocale.text_for("economy.help.energy_body")
	hud_credits.tooltip_text = full_credits_text + "\n" + FrontlineLocale.text_for("economy.help.credits_body")
	hud_network.tooltip_text = FrontlineLocale.text_for("economy.help.relay_body")
	var player_sites := 0
	var rival_sites := 0
	for site in sites:
		if int(site["owner"]) == 1:
			player_sites += 1
		elif int(site["owner"]) == -1:
			rival_sites += 1
	hud_network.text = FrontlineLocale.text_for("hud.network_status") % [player_sites, rival_sites]
	var friendly_force_count := 0
	for actor in units:
		if int(actor.get("team", -1)) == 1:
			friendly_force_count += 1
	if is_instance_valid(hud_force):
		hud_force.text = FrontlineLocale.text_for("hud.force") % friendly_force_count
	var remaining_time := maxi(0, ceili(match_time_limit - match_elapsed))
	if is_instance_valid(hud_timer):
		hud_timer.text = "%02d:%02d" % [int(remaining_time / 60), remaining_time % 60]
	if hud_compact_layout:
		hud_alloy.tooltip_text = full_alloy_text
		hud_energy.tooltip_text = full_energy_text
		hud_credits.tooltip_text = full_credits_text
		if is_instance_valid(hud_timer):
			hud_timer.text = "%02d:%02d" % [int(remaining_time / 60), remaining_time % 60]
	else:
		hud_title.text = FrontlineLocale.text_for("hud.title")
		hud_alloy.tooltip_text = full_alloy_text
		hud_energy.tooltip_text = full_energy_text
	if selected_units.is_empty() and selected_structure.is_empty():
		hud_selection.text = FrontlineLocale.text_for("hud.no_selection")
	elif not selected_units.is_empty():
		var types: Array[String] = []
		var total_hp := 0.0
		var total_max_hp := 0.0
		for actor in selected_units:
			var unit_type := _unit_display_name(String(actor["kind"]))
			if not types.has(unit_type):
				types.append(unit_type)
			total_hp += float(actor["hp"])
			total_max_hp += float(actor["max_hp"])
		var integrity := int(100.0 * total_hp / maxf(1.0, total_max_hp))
		hud_selection.text = "%d  ·  %s  ·  %d%%" % [selected_units.size(), ", ".join(types), integrity]
		
		var selected_cargo := 0.0
		var selected_capacity := 0.0
		var selected_haulers := 0
		for actor in selected_units:
			if String(actor.get("kind", "")) == "surveyor":
				selected_haulers += 1
				selected_cargo += float(actor.get("cargo_alloy", 0.0))
				selected_capacity += float(actor.get("cargo_capacity", SUPPLY_CARGO_CAPACITY))
		if selected_haulers > 0:
			hud_selection.text += "  /  " + (FrontlineLocale.text_for("hud.cargo") % [int(selected_cargo), int(selected_capacity)])
	else:
		var structure_kind := String(selected_structure.get("kind", ""))
		var structure_health := int(100.0 * float(selected_structure.get("hp", 0.0)) / maxf(1.0, float(selected_structure.get("max_hp", 1.0))))
		hud_selection.text = "%s  /  %s  /  %d%%" % [FrontlineLocale.text_for("hud.structure_selected"), _structure_display_name(structure_kind), structure_health]
	var has_structure_selection := not selected_structure.is_empty()
	if is_instance_valid(dismantle_button):
		var can_dismantle := has_structure_selection and int(selected_structure.get("team", 0)) == 1 and String(selected_structure.get("kind", "")) != "command" and not training_mode
		dismantle_button.visible = can_dismantle
		if can_dismantle:
			var selected_structure_id := int(selected_structure.get("id", -1))
			var dismantle_key := "action.dismantle_confirm" if dismantle_confirm_id == selected_structure_id else "action.dismantle"
			dismantle_button.text = FrontlineLocale.text_for(dismantle_key)
			dismantle_button.set_meta("frontline_translation_key", dismantle_key)
	if not has_structure_selection:
		dismantle_confirm_id = -1
	if is_instance_valid(hud_structure_image):
		hud_structure_image.visible = has_structure_selection and not hud_compact_layout
		hud_structure_description.visible = has_structure_selection and not hud_compact_layout
		if has_structure_selection:
			var selected_kind := String(selected_structure.get("kind", ""))
			_refresh_building_preview()
			hud_structure_image.texture = hud_structure_preview.get_texture()
			hud_structure_description.text = _structure_info_copy(selected_kind)
		else:
			hud_structure_image.texture = null
			hud_structure_description.text = ""
			_refresh_building_preview()
	_refresh_command_context()
	_refresh_market_board()
	_refresh_mobile_control_ui()
	if is_instance_valid(layout_edit_panel):
		layout_edit_panel.visible = layout_edit_mode
	if placement_mode != "":
		hud_status.text = FrontlineLocale.text_for("status.build_mode")
	elif layout_edit_mode:
		hud_status.text = FrontlineLocale.text_for("status.layout_active")
	elif rally_mode:
		hud_status.text = FrontlineLocale.text_for("status.rally_mode")
	elif match_finished:
		hud_status.text = FrontlineLocale.text_for("status.match_complete")
	elif attack_target_mode:
		hud_status.text = FrontlineLocale.text_for("status.mobile_attack_mode")
	elif pending_mobile_group_save:
		hud_status.text = FrontlineLocale.text_for("status.mobile_group_choose") % selected_units.size()
	elif mobile_selection_mode:
		hud_status.text = FrontlineLocale.text_for("status.mobile_select_enabled")
	elif not selected_structure.is_empty():
		hud_status.text = FrontlineLocale.text_for("status.structure_selected") % _structure_display_name(String(selected_structure.get("kind", "")))
	elif selected_units.size() > 0:
		hud_status.text = FrontlineLocale.text_for("status.selected_squad_hint")
	else:
		hud_status.text = ""
	if is_instance_valid(hud_status):
		hud_status.visible = placement_mode != "" or layout_edit_mode or rally_mode or attack_target_mode or pending_mobile_group_save or mobile_selection_mode
	if mission_objective_mode == "central":
		var central_owner := int(sites[1].get("owner", 0)) if sites.size() > 1 else 0
		if central_owner == 1:
			hud_objective.text = FrontlineLocale.text_for("hud.central_lead") % ceili(maxf(0.0, win_hold_seconds - player_hold))
			hud_hold.value = player_hold
			hud_hold_fill.bg_color = PLAYER_COLOR
		elif central_owner == -1:
			hud_objective.text = FrontlineLocale.text_for("hud.rival_central_lead") % ceili(maxf(0.0, win_hold_seconds - rival_hold))
			hud_hold.value = rival_hold
			hud_hold_fill.bg_color = RIVAL_COLOR
		else:
			hud_objective.text = FrontlineLocale.text_for("hud.objective.central")
			hud_hold.value = 0.0
			hud_hold_fill.bg_color = PLAYER_COLOR
	elif player_sites >= 2:
		hud_objective.text = FrontlineLocale.text_for("hud.network_lead") % ceili(maxf(0.0, win_hold_seconds - player_hold))
		hud_hold.value = player_hold
		hud_hold_fill.bg_color = PLAYER_COLOR
	elif rival_sites >= 2:
		hud_objective.text = FrontlineLocale.text_for("hud.rival_lead") % ceili(maxf(0.0, win_hold_seconds - rival_hold))
		hud_hold.value = rival_hold
		hud_hold_fill.bg_color = RIVAL_COLOR
	else:
		hud_objective.text = FrontlineLocale.text_for("hud.objective.network")
		hud_hold.value = 0.0
		hud_hold_fill.bg_color = PLAYER_COLOR
	var queue_summary := FrontlineLocale.text_for("hud.queue_empty")
	var active_supply_runs := 0
	var total_supply_cargo := 0.0
	var total_supply_capacity := 0.0
	for actor in units:
		if int(actor.get("team", 0)) == 1 and String(actor.get("kind", "")) == "surveyor":
			var cargo_capacity := float(actor.get("cargo_capacity", SUPPLY_CARGO_CAPACITY))
			total_supply_capacity += cargo_capacity
			total_supply_cargo += float(actor.get("cargo_alloy", 0.0))
			if String(actor.get("gather_state", "idle")) != "idle":
				active_supply_runs += 1
	for building in structures:
		if int(building["team"]) != 1:
			continue
		var building_kind := String(building["kind"])
		if building_kind != "workshop" and building_kind != "hangar":
			continue
		var queue: Array = building["queue"]
		if not queue.is_empty():
			var current_kind := String(queue[0])
			var build_duration := maxf(1.0, float(_unit_rules(current_kind).get("build", 1.0)))
			var remaining := maxf(0.0, float(building.get("production_timer", 0.0)))
			var progress_percent := int(clampf(1.0 - remaining / build_duration, 0.0, 1.0) * 100.0)
			queue_summary = FrontlineLocale.text_for("hud.queue_progress") % [
				_structure_display_name(building_kind), _unit_display_name(current_kind), progress_percent, ceili(remaining), queue.size()
			]
			break
	var supply_summary := FrontlineLocale.text_for("hud.supply_idle")
	if active_supply_runs > 0 or total_supply_cargo > 0.0:
		supply_summary = FrontlineLocale.text_for("hud.supply_active") % [active_supply_runs, int(total_supply_cargo), int(total_supply_capacity)]
	hud_production.text = queue_summary + "   /   " + supply_summary
	hud_production.visible = queue_summary != FrontlineLocale.text_for("hud.queue_empty") or active_supply_runs > 0 or total_supply_cargo > 0.0
	if is_instance_valid(formation_button):
		formation_button.text = FrontlineLocale.text_for("action.formation") + "  /  " + FrontlineLocale.text_for("formation." + formation_mode.to_lower())
	if is_instance_valid(operations_board):
		var visible_deposit := false
		for deposit in deposit_stock:
			var deposit_node := deposit.get("node") as Node3D
			if is_instance_valid(deposit_node) and _has_been_explored(deposit_node.position):
				visible_deposit = true
				break
		var operation_resources := resources.duplicate(true)
		operation_resources["capacity"] = _resource_storage_capacity(1)
		operation_resources["has_visible_deposit"] = visible_deposit
		operation_resources["active_supply_runs"] = active_supply_runs
		operation_resources["cargo_alloy"] = total_supply_cargo
		operations_board.call("update_state", units, structures, sites, operation_resources)
	_refresh_general_board()
	_update_minimap()



func _update_minimap() -> void:
	if not is_instance_valid(minimap):
		return
	var unit_points: Array = []
	var structure_points: Array = []
	var site_points: Array = []
	var deposit_points: Array = []
	for actor in units:
		var node := actor["node"] as Node3D
		if not is_instance_valid(node):
			continue
		if int(actor["team"]) == -1 and not node.visible:
			continue
		unit_points.append({"x": node.position.x, "z": node.position.z, "team": int(actor["team"]), "rank": int(actor.get("rank", 0))})
	for building in structures:
		var node := building["node"] as Node3D
		if not is_instance_valid(node):
			continue
		if int(building["team"]) == -1 and not node.visible:
			continue
		structure_points.append({"x": node.position.x, "z": node.position.z, "team": int(building["team"])})
	for site in sites:
		var node: Node3D = site["node"]
		site_points.append({"x": node.position.x, "z": node.position.z, "owner": int(site["owner"])})
	for deposit in deposit_stock:
		var node := deposit.get("node") as Node3D
		if is_instance_valid(node) and _has_been_explored(node.position):
			deposit_points.append({"x": node.position.x, "z": node.position.z})
	var viewport_size := get_viewport().get_visible_rect().size
	var camera_focus := _screen_to_ground(viewport_size * 0.5)
	var aspect := viewport_size.x / maxf(1.0, viewport_size.y)
	var half_extents := Vector2(camera.size * aspect * 0.52, camera.size * 0.62)
	minimap.call("set_world_state", unit_points, structure_points, site_points, Vector2(camera_focus.x, camera_focus.z), half_extents, fog_explored_tiles, deposit_points)



func _begin_placement(kind: String) -> void:
	if match_finished:
		return
	gather_target_mode = false
	rally_mode = false
	attack_move_mode = false
	placement_mode = kind
	if training_mode:
		if (training_step == 2 and kind == "generator") or (training_step == 5 and kind == "extractor") or (training_step == 8 and kind == "workshop"):
			_set_tutorial_step(training_step + 1)
	hud_status.text = FrontlineLocale.text_for("status.place_structure") % kind.to_upper()
	_refresh_hud()


func _begin_rally_order() -> void:
	if match_finished:
		return
	gather_target_mode = false
	placement_mode = ""
	attack_move_mode = false
	rally_mode = true
	hud_status.text = FrontlineLocale.text_for("status.rally_mode")
	_refresh_hud()


func _aircraft_count_for_hangar(hangar_key: String) -> int:
	if hangar_key.is_empty():
		return 0
	var count := 0
	for actor in units:
		if bool(actor.get("is_air", false)) and String(actor.get("home_hangar_key", "")) == hangar_key:
			count += 1
	return count


func _queue_unit(kind: String) -> void:
	if match_finished:
		return
	if ["sentinel", "bulwark", "aegis", "vanguard", "skyguard", "wraith", "strider", "falcon", "scout_drone", "viper_heli", "medevac_heli"].has(kind):
		var research_ready := false
		for building in structures:
			if int(building["team"]) == 1 and String(building["kind"]) == "research_lab":
				research_ready = true
				break
		if not research_ready:
			hud_status.text = FrontlineLocale.text_for("status.advanced_lab")
			return
	var profile := _unit_rules(kind)
	var cost_alloy := float(profile["alloy"])
	var cost_energy := float(profile["energy"])
	if float(resources["alloy"]) < cost_alloy or float(resources["energy"]) < cost_energy:
		hud_status.text = FrontlineLocale.text_for("status.production_funds")
		return
	var production_kind := "hangar" if AIR_UNIT_KINDS.has(kind) else "workshop"
	var workshop: Dictionary = {}
	# Selecting a factory directs the queue to that factory; otherwise use the least-loaded matching queue.
	if not selected_structure.is_empty() and int(selected_structure.get("team", 0)) == 1 and String(selected_structure.get("kind", "")) == production_kind:
		workshop = selected_structure
	if workshop.is_empty():
		var shortest_queue := 999999
		for building in structures:
			if int(building["team"]) != 1 or String(building["kind"]) != production_kind:
				continue
			var queued: Array = building.get("queue", [])
			var queue_load := queued.size()
			if float(building.get("production_timer", 0.0)) > 0.0:
				queue_load += 1
			if queue_load < shortest_queue:
				shortest_queue = queue_load
				workshop = building
	if workshop.is_empty():
		hud_status.text = FrontlineLocale.text_for("status.hangar_required") if AIR_UNIT_KINDS.has(kind) else FrontlineLocale.text_for("status.workshop_required")
		return
	if AIR_UNIT_KINDS.has(kind):
		var hangar_key := String(workshop.get("facility_key", ""))
		var parked_or_queued := _aircraft_count_for_hangar(hangar_key) + (workshop.get("queue", []) as Array).size()
		if parked_or_queued >= int(workshop.get("aircraft_capacity", AIRCRAFT_CAPACITY)):
			hud_status.text = FrontlineLocale.text_for("status.hangar_full") % int(workshop.get("aircraft_capacity", AIRCRAFT_CAPACITY))
			return
	resources["alloy"] = float(resources["alloy"]) - cost_alloy
	resources["energy"] = float(resources["energy"]) - cost_energy
	var queue: Array = workshop["queue"]
	queue.append(kind)
	if queue.size() == 1:
		workshop["production_timer"] = float(profile["build"])
	hud_status.text = FrontlineLocale.text_for("status.queue_added") % [_unit_display_name(kind), _structure_display_name(production_kind)]
	if training_mode and training_step == 12 and kind == "surveyor" and int(workshop.get("id", -1)) == training_workshop_id:
		_set_tutorial_step(13)
	_refresh_hud()

func _place_structure(at: Vector3) -> void:
	if placement_mode == "":
		return
	var kind := placement_mode
	var costs := {
		"extractor": [135.0, 45.0],
		"generator": [115.0, 85.0],
		"relay": [100.0, 125.0],
		"bastion": [230.0, 150.0],
		"research_lab": [210.0, 135.0],
		"hangar": [265.0, 170.0],
		"warehouse": [190.0, 95.0],
		"workshop": [210.0, 120.0],
		"trade_exchange": [260.0, 110.0]
	}
	var cost: Array = costs.get(kind, [9999.0, 9999.0])
	var alloy_cost := float(cost[0]) * doctrine_build_cost_multiplier
	var energy_cost := float(cost[1]) * doctrine_build_cost_multiplier
	if float(resources["alloy"]) < alloy_cost or float(resources["energy"]) < energy_cost:
		hud_status.text = FrontlineLocale.text_for("status.construction_funds")
		placement_mode = ""
		return

	var near_network := false
	for building in structures:
		if int(building["team"]) != 1:
			continue
		var node: Node3D = building["node"]
		if Vector2(node.position.x - at.x, node.position.z - at.z).length() < 17.0:
			near_network = true
			break
	if not near_network:
		hud_status.text = FrontlineLocale.text_for("status.construction_network")
		return

	for building in structures:
		var node: Node3D = building["node"]
		var minimum_spacing := 7.2 if kind == "hangar" or String(building.get("kind", "")) == "hangar" else 5.2
		if Vector2(node.position.x - at.x, node.position.z - at.z).length() < minimum_spacing:
			hud_status.text = FrontlineLocale.text_for("status.construction_occupied")
			return

	var deposit_index := -1
	if kind == "extractor":
		var nearest_distance := 5.2
		for i in range(resource_deposits.size()):
			var deposit: Vector3 = resource_deposits[i]
			var distance := Vector2(deposit.x - at.x, deposit.z - at.z).length()
			if distance < nearest_distance:
				nearest_distance = distance
				deposit_index = i
		if deposit_index < 0:
			hud_status.text = FrontlineLocale.text_for("status.extractor_deposit")
			return
		for building in structures:
			if int(building["team"]) == 1 and String(building["kind"]) == "extractor" and int(building.get("deposit_index", -1)) == deposit_index:
				hud_status.text = FrontlineLocale.text_for("status.extractor_duplicate")
				return
		if float(deposit_stock[deposit_index]["amount"]) <= 0.0:
			hud_status.text = FrontlineLocale.text_for("status.extractor_depleted")
			return

	resources["alloy"] = float(resources["alloy"]) - alloy_cost
	resources["energy"] = float(resources["energy"]) - energy_cost
	_create_structure(1, kind, Vector3(at.x, 0.0, at.z))
	_rebuild_navigation()
	if kind == "extractor":
		structures[structures.size() - 1]["deposit_index"] = deposit_index
	var build_duration := 8.0
	match kind:
		"generator", "extractor":
			build_duration = 9.0
		"workshop":
			build_duration = 12.0
		"warehouse":
			build_duration = 13.0
		"hangar", "research_lab":
			build_duration = 15.0
		"bastion":
			build_duration = 11.0
		"trade_exchange":
			build_duration = 14.0
	_begin_structure_construction(structures[structures.size() - 1], build_duration)
	FrontlineAudio.play_construction_started()
	placement_mode = ""
	if training_mode:
		if (training_step == 3 and kind == "generator") or (training_step == 6 and kind == "extractor") or (training_step == 9 and kind == "workshop"):
			_set_tutorial_step(training_step + 1)
	hud_status.text = FrontlineLocale.text_for("status.construction_site") % _structure_display_name(kind)
	_refresh_hud()

func _calculate_upkeep(team: int) -> float:
	var total := 0.0
	for actor in units:
		if int(actor.get("team", 0)) == team:
			var unit_rules := _unit_rules(String(actor.get("kind", "surveyor")))
			total += float(unit_rules.get("upkeep", 0.0))
	for building in structures:
		if int(building.get("team", 0)) == team and float(building.get("construction_progress", 1.0)) >= 0.999:
			total += float(STRUCTURE_UPKEEP.get(String(building.get("kind", "")), 0.0))
	return total


func _update_economy(delta: float) -> void:
	economy_tick += delta
	if economy_tick < 1.0:
		return
	var seconds := economy_tick
	economy_tick = 0.0
	economy_alert_cooldown = maxf(0.0, economy_alert_cooldown - seconds)
	var alloy_rate := 1.5
	var energy_rate := 2.0
	var rival_rate := 2.5

	for building in structures:
		if float(building.get("construction_progress", 1.0)) < 0.999:
			continue
		var team := int(building["team"])
		if String(building["kind"]) == "extractor":
			var index := int(building.get("deposit_index", -1))
			if index >= 0 and index < deposit_stock.size():
				var reserve := float(deposit_stock[index]["amount"])
				if reserve > 0.0:
					var extracted := minf(reserve, 5.0 * seconds)
					deposit_stock[index]["amount"] = reserve - extracted
					if team == 1:
						alloy_rate += 5.0 * (extracted / maxf(0.001, 5.0 * seconds))
					else:
						rival_rate += 4.5 * (extracted / maxf(0.001, 5.0 * seconds))
					var reserve_label := deposit_stock[index]["label"] as Label3D
					if is_instance_valid(reserve_label):
						reserve_label.text = "FIELD RESERVE  %d" % int(deposit_stock[index]["amount"])
		elif String(building["kind"]) == "generator":
			if team == 1:
				energy_rate += 4.8
			else:
				# The rival's unified field reserve receives a smaller generator credit.
				rival_rate += 1.6

	for site in sites:
		if int(site["owner"]) == 1:
			alloy_rate += 1.7
			energy_rate += 1.2
		elif int(site["owner"]) == -1:
			rival_rate += 1.8
	if bool(research_flags["logistics"]):
		alloy_rate += 1.3
		energy_rate += 0.8
	alloy_rate *= doctrine_income_multiplier
	energy_rate *= doctrine_income_multiplier
	rival_rate *= rival_income_multiplier

	energy_upkeep_rate = _calculate_upkeep(1)
	# The rival has one combined stock, so its maintenance debit is scaled to keep the two pools comparable.
	rival_upkeep_rate = _calculate_upkeep(-1) * 0.45
	alloy_income_rate = alloy_rate
	energy_income_rate = energy_rate - energy_upkeep_rate
	var storage_capacity := _resource_storage_capacity(1)
	resources["alloy"] = minf(storage_capacity, float(resources["alloy"]) + alloy_rate * seconds)
	resources["energy"] = clampf(float(resources["energy"]) + energy_income_rate * seconds, 0.0, storage_capacity)
	credits_income_rate = _process_trade_exchange(seconds) / maxf(0.001, seconds)
	enemy_resources = clampf(enemy_resources + (rival_rate - rival_upkeep_rate) * seconds, 0.0, 4500.0)
	if energy_income_rate < -0.5 and float(resources["energy"]) < 90.0 and economy_alert_cooldown <= 0.0:
		FrontlineAudio.play_objective_alert()
		economy_alert_cooldown = 32.0



func _process_trade_exchange(seconds: float) -> float:
	if training_mode or seconds <= 0.0:
		return 0.0
	var earned := 0.0
	for building in structures:
		if int(building.get("team", 0)) != 1 or String(building.get("kind", "")) != "trade_exchange":
			continue
		if float(building.get("construction_progress", 1.0)) < 0.999:
			continue
		var alloy_stock := float(resources.get("alloy", 0.0))
		var market_alloy_stock := float(market_stock.get("alloy", 0.0))
		var available_alloy := maxf(0.0, alloy_stock - 160.0)
		var market_room := maxf(0.0, 5000.0 - market_alloy_stock)
		var unit_price := _market_unit_price("alloy", false)
		var credit_room := maxf(0.0, 9999999.0 - credits)
		var credit_limited_alloy := credit_room / maxf(0.001, unit_price)
		var sold_amount := minf(1.25 * seconds, minf(available_alloy, minf(market_room, credit_limited_alloy)))
		if sold_amount <= 0.0:
			continue
		resources["alloy"] = alloy_stock - sold_amount
		market_stock["alloy"] = market_alloy_stock + sold_amount
		earned += sold_amount * unit_price
	credits = clampf(credits + earned, 0.0, 9999999.0)
	return earned


func _resource_storage_capacity(team: int) -> float:
	var capacity := 5000.0
	for building in structures:
		if int(building.get("team", 0)) != team or String(building.get("kind", "")) != "warehouse":
			continue
		if float(building.get("construction_progress", 1.0)) >= 0.999:
			capacity += 1600.0
	return capacity


func _begin_structure_construction(building: Dictionary, duration: float, progress: float = 0.0) -> void:
	var node := building.get("node") as Node3D
	if not is_instance_valid(node):
		return
	var safe_duration := maxf(1.0, duration)
	var safe_progress := clampf(progress, 0.0, 1.0)
	building["construction_duration"] = safe_duration
	building["construction_progress"] = safe_progress
	building["construction_elapsed"] = safe_duration * safe_progress
	var visual_root := building.get("visual_root") as Node3D
	if not is_instance_valid(visual_root):
		visual_root = node
	var full_visual_scale: Vector3 = building.get("visual_full_scale", visual_root.scale)
	building["visual_full_scale"] = full_visual_scale
	if safe_progress >= 0.999:
		visual_root.scale = full_visual_scale
		return
	visual_root.scale = Vector3(full_visual_scale.x, full_visual_scale.y * lerpf(0.12, 1.0, safe_progress), full_visual_scale.z)
	var site := Node3D.new()
	site.name = "ConstructionSite_%s" % String(building.get("kind", "facility"))
	site.position = node.position
	world_root.add_child(site)
	var marker_material := _make_material(Color(0.88, 0.60, 0.23), 0.12, 0.76, Color(0.18, 0.085, 0.018))
	_add_torus(site, 3.8, 3.62, marker_material, Vector3(0.0, 0.16, 0.0))
	var label := Label3D.new()
	label.text = "BUILDING  %d%%" % int(safe_progress * 100.0)
	label.position = Vector3(0.0, 7.2, 0.0)
	label.font_size = 24
	label.pixel_size = 0.008
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.modulate = Color(0.95, 0.77, 0.44)
	site.add_child(label)
	building["construction_visual"] = site
	building["construction_label"] = label


func _update_construction(delta: float) -> void:
	for building in structures:
		var progress := float(building.get("construction_progress", 1.0))
		if progress >= 0.999:
			continue
		var node := building.get("node") as Node3D
		if not is_instance_valid(node):
			continue
		var build_rate := 1.0
		if int(building.get("team", 0)) == 1:
			var has_engineer := false
			var has_surveyor := false
			for actor in units:
				if int(actor.get("team", 0)) != 1:
					continue
				var builder_kind := String(actor.get("kind", ""))
				if builder_kind != "engineer" and builder_kind != "surveyor":
					continue
				var builder_node := actor.get("node") as Node3D
				if not is_instance_valid(builder_node) or builder_node.position.distance_to(node.position) > 11.0:
					continue
				if builder_kind == "engineer":
					has_engineer = true
				else:
					has_surveyor = true
			if has_engineer:
				build_rate += 0.65
			if has_surveyor:
				build_rate += 0.20
			if rapid_fabrication_timer > 0.0:
				build_rate = minf(3.0, build_rate * 1.6)
		var duration := maxf(1.0, float(building.get("construction_duration", 8.0)))
		var elapsed := minf(duration, float(building.get("construction_elapsed", 0.0)) + delta * build_rate)
		var next_progress := clampf(elapsed / duration, 0.0, 1.0)
		building["construction_elapsed"] = elapsed
		building["construction_progress"] = next_progress
		var visual_root := building.get("visual_root") as Node3D
		if not is_instance_valid(visual_root):
			visual_root = node
		var full_visual_scale: Vector3 = building.get("visual_full_scale", visual_root.scale)
		visual_root.scale = Vector3(full_visual_scale.x, full_visual_scale.y * lerpf(0.12, 1.0, next_progress), full_visual_scale.z)
		var label := building.get("construction_label") as Label3D
		if is_instance_valid(label):
			label.text = "BUILDING  %d%%" % int(next_progress * 100.0)
		if next_progress >= 0.999:
			visual_root.scale = full_visual_scale
			var visual := building.get("construction_visual") as Node3D
			if is_instance_valid(visual):
				visual.queue_free()
			building["construction_visual"] = null
			building["construction_label"] = null
			if int(building.get("team", 0)) == 1:
				FrontlineAudio.play_structure_completed()
				_on_training_structure_completed(building)


func _update_production(delta: float) -> void:
	for building in structures:
		if building.has("ion_disabled_timer"):
			var ion_timer := maxf(0.0, float(building.get("ion_disabled_timer", 0.0)) - delta)
			building["ion_disabled_timer"] = ion_timer
			if ion_timer > 0.0:
				continue
		if float(building.get("construction_progress", 1.0)) < 0.999:
			continue
		var production_kind := String(building["kind"])
		if production_kind != "workshop" and production_kind != "hangar":
			continue
		var queue: Array = building["queue"]
		if queue.is_empty():
			continue
		var production_rate := 1.0
		if int(building["team"]) == 1:
			production_rate += float(general_rank - 1) * 0.10
			if rapid_fabrication_timer > 0.0:
				production_rate += 0.85
		building["production_timer"] = float(building["production_timer"]) - delta * production_rate
		if float(building["production_timer"]) <= 0.0:
			var kind := String(queue.pop_front())
			if (production_kind == "hangar" and not AIR_UNIT_KINDS.has(kind)) or (production_kind == "workshop" and AIR_UNIT_KINDS.has(kind)):
				continue
			var node: Node3D = building["node"]
			var team := int(building["team"])
			var spawn := node.position + Vector3(-3.0 if team == 1 else 3.0, 0.0, 0.0)
			var home_hangar_key := String(building.get("facility_key", "")) if AIR_UNIT_KINDS.has(kind) else ""
			_create_unit(team, kind, spawn, home_hangar_key)
			if team == 1:
				FrontlineAudio.play_production_ready()
			var new_unit: Dictionary = units[units.size() - 1]
			if team == 1:
				new_unit["goal"] = player_rally_point
				if training_mode and training_step == 13 and kind == "surveyor":
					training_target_unit_id = int(new_unit.get("id", -1))
					_set_tutorial_step(14)
			else:
				var objective := _choose_rival_objective(spawn)
				if not objective.is_empty():
					new_unit["goal"] = objective["node"].position
			if not queue.is_empty():
				var next_kind := String(queue[0])
				building["production_timer"] = float(_unit_rules(next_kind)["build"])
			else:
				building["production_timer"] = 0.0

func _calculate_unit_motion_step(unit: Dictionary, distance: float, delta: float, speed_boost: float = 1.0) -> float:
	var top_speed := float(unit.get("speed", 3.0)) * speed_boost
	var braking_factor := clampf(distance / 2.7, 0.22, 1.0)
	var desired_speed := top_speed * braking_factor
	var current_speed := float(unit.get("current_speed", 0.0))
	current_speed = move_toward(current_speed, desired_speed, float(unit.get("acceleration", 10.0)) * delta)
	unit["current_speed"] = current_speed
	return minf(distance, current_speed * delta)


func _update_units(delta: float) -> void:
	for unit in units:
		var node := unit.get("node") as Node3D
		if not is_instance_valid(node):
			continue
		var ion_slow_timer := maxf(0.0, float(unit.get("ion_slow_timer", 0.0)) - delta)
		unit["ion_slow_timer"] = ion_slow_timer
		var goal: Vector3 = unit.get("goal", node.position)
		var is_air := bool(unit.get("is_air", false))
		var waypoint := node.position
		if is_air:
			waypoint = goal
			node.position.y = float(unit.get("flight_height", 7.4)) + sin(float(Time.get_ticks_msec()) * 0.002 + float(node.get_instance_id() % 17)) * 0.20
		elif navigation != null:
			node.position.y = 0.0
			var path: Array = unit.get("navigation_path", [])
			var path_target: Vector3 = unit.get("navigation_target", Vector3(INF, 0.0, INF))
			var repath_timer := maxf(0.0, float(unit.get("repath_timer", 0.0)) - delta)
			var nav_revision := int(navigation.call("get_revision"))
			var goal_distance := Vector2(goal.x - node.position.x, goal.z - node.position.z).length()
			var target_changed := Vector2(path_target.x - goal.x, path_target.z - goal.z).length() > 1.7
			var needs_path := target_changed or int(unit.get("navigation_revision", -1)) != nav_revision
			if path.is_empty() and goal_distance > 0.85:
				needs_path = true
			if needs_path and repath_timer <= 0.0:
				path = navigation.call("find_path", node.position, goal)
				unit["navigation_path"] = path
				unit["navigation_index"] = 0
				unit["navigation_target"] = goal
				unit["navigation_revision"] = nav_revision
				unit["repath_timer"] = 0.48
			else:
				unit["repath_timer"] = repath_timer
			var path_index := int(unit.get("navigation_index", 0))
			while path_index < path.size():
				var path_point: Vector3 = path[path_index]
				if Vector2(path_point.x - node.position.x, path_point.z - node.position.z).length() <= 0.72:
					path_index += 1
				else:
					break
			unit["navigation_index"] = path_index
			if path_index < path.size():
				waypoint = path[path_index]
		var offset := Vector3(waypoint.x - node.position.x, 0.0, waypoint.z - node.position.z)
		var distance := offset.length()
		if bool(unit.get("concealed", false)) and distance > 0.35:
			unit["concealed"] = false
		if distance > 0.24:
			var direction := offset.normalized()
			if not is_air:
				var separation_timer := maxf(0.0, float(unit.get("separation_timer", 0.0)) - delta)
				var separation: Vector3 = unit.get("separation_vector", Vector3.ZERO)
				if separation_timer <= 0.0:
					separation = _unit_separation_direction(unit)
					unit["separation_vector"] = separation
					unit["separation_timer"] = 0.16 + float(node.get_instance_id() % 4) * 0.025
				else:
					unit["separation_timer"] = separation_timer
				if separation.length_squared() > 0.001:
					var adjusted := direction + separation * 0.72
					if adjusted.length_squared() > 0.001:
						direction = adjusted.normalized()
			var speed_boost := 1.16 if int(unit["team"]) == 1 and signal_surge_timer > 0.0 else 1.0
			if ion_slow_timer > 0.0:
				speed_boost *= 0.58
			var step := _calculate_unit_motion_step(unit, distance, delta, speed_boost)
			node.position += direction * step
			var road_wheels: Array = node.get_meta("road_wheels", [])
			for wheel in road_wheels:
				if is_instance_valid(wheel):
					(wheel as Node3D).rotate_object_local(Vector3.RIGHT, step * 0.9)
			var rotors: Array = node.get_meta("rotors", [])
			for rotor in rotors:
				if is_instance_valid(rotor):
					(rotor as Node3D).rotate_object_local(Vector3.UP, delta * 23.0)
			var desired_yaw := atan2(direction.x, direction.z)
			var yaw_error := wrapf(desired_yaw - node.rotation.y, -PI, PI)
			var turn_rate := 6.2
			if String(unit.get("kind", "")) == "bulwark":
				turn_rate = 3.3
			elif String(unit.get("kind", "")) in ["vanguard", "skyguard"]:
				turn_rate = 4.1
			node.rotation.y = lerp_angle(node.rotation.y, desired_yaw, minf(1.0, delta * turn_rate))
			if is_air:
				node.rotation.z = lerpf(node.rotation.z, clampf(-direction.x * 0.09, -0.16, 0.16), minf(1.0, delta * 3.0))
			else:
				node.rotation.z = lerpf(node.rotation.z, clampf(-yaw_error * 0.10, -0.07, 0.07), minf(1.0, delta * 4.0))
				node.position.y = sin(float(Time.get_ticks_msec()) * 0.010 + float(node.get_instance_id() % 13)) * 0.018
			if not is_air and is_instance_valid(battle_fx):
				var dust_timer := float(unit.get("dust_timer", 0.0)) - delta
				if dust_timer <= 0.0:
					var heavy_track := ["bulwark", "vanguard", "skyguard"].has(String(unit["kind"]))
					battle_fx.call("dust", node.position + Vector3(0.0, 0.10, -0.75), 0.72 if heavy_track else 0.34)
					if heavy_track and int(unit.get("team", -1)) == 1 and camera.global_position.distance_to(node.global_position) < 46.0:
						FrontlineAudio.play_vehicle_presence(node.global_position)
					unit["dust_timer"] = 0.52 if heavy_track else 1.05
				else:
					unit["dust_timer"] = dust_timer
		else:
			var current_speed := float(unit.get("current_speed", 0.0))
			unit["current_speed"] = move_toward(current_speed, 0.0, float(unit.get("acceleration", 10.0)) * delta)
			node.rotation.z = lerpf(node.rotation.z, 0.0, minf(1.0, delta * 4.0))
			var idle_rotors: Array = node.get_meta("rotors", [])
			for rotor in idle_rotors:
				if is_instance_valid(rotor):
					(rotor as Node3D).rotate_object_local(Vector3.UP, delta * 23.0)
		var ring := unit.get("ring") as Node3D
		if is_instance_valid(ring):
			if bool(unit.get("selected", false)):
				ring.rotate_y(delta * 0.62)
				var pulse := 1.0 + sin(float(Time.get_ticks_msec()) * 0.004) * 0.018
				ring.scale = Vector3.ONE * pulse
			else:
				ring.scale = Vector3.ONE


func _unit_separation_direction(actor: Dictionary) -> Vector3:
	var actor_node := actor.get("node") as Node3D
	if not is_instance_valid(actor_node):
		return Vector3.ZERO
	var force := Vector2.ZERO
	for other in units:
		var other_node := other.get("node") as Node3D
		if not is_instance_valid(other_node) or other_node == actor_node or bool(other.get("is_air", false)):
			continue
		var away := Vector2(actor_node.position.x - other_node.position.x, actor_node.position.z - other_node.position.z)
		var distance := away.length()
		var radius := 2.15 if String(other.get("kind", "")) in ["bulwark", "vanguard"] else 1.85
		if distance > 0.04 and distance < radius:
			force += away.normalized() * (1.0 - distance / radius)
	if force.length_squared() <= 0.0001:
		return Vector3.ZERO
	return Vector3(force.x, 0.0, force.y)


func _collect_navigation_blockers() -> Array[Dictionary]:
	var blockers: Array[Dictionary] = []
	var sizes := {
		"command": Vector2(3.0, 2.5), "workshop": Vector2(2.7, 2.25),
		"generator": Vector2(1.8, 1.8), "extractor": Vector2(1.8, 1.8),
		"research_lab": Vector2(2.5, 2.2), "hangar": Vector2(3.25, 2.8),
		"bastion": Vector2(1.9, 1.9), "relay": Vector2(1.3, 1.3), "trade_exchange": Vector2(3.0, 2.4)
	}
	for building in structures:
		var building_node := building.get("node") as Node3D
		if is_instance_valid(building_node):
			var logical_half: Vector2 = sizes.get(String(building.get("kind", "relay")), Vector2(1.8, 1.8))
			blockers.append({"center": Vector2(building_node.position.x, building_node.position.z), "half": logical_half * 1.24})
	for cover in cover_zones:
		var center: Vector3 = cover.get("position", Vector3.ZERO)
		for index in range(3):
			blockers.append({"center": Vector2(center.x - 1.0 + float(index), center.z + (0.10 if index % 2 == 0 else -0.65)), "half": Vector2(0.44, 0.42), "clearance": 0.48})
	var static_obstacles: Array[Dictionary] = [
		{"center": Vector2(-31.0, -11.5), "half": Vector2(4.4, 3.5)},
		{"center": Vector2(31.0, 11.5), "half": Vector2(4.4, 3.5)},
		{"center": Vector2(-31.0, 22.0), "half": Vector2(4.5, 3.5)},
		{"center": Vector2(31.0, -22.0), "half": Vector2(4.5, 3.5)},
		{"center": Vector2(0.0, 27.5), "half": Vector2(1.9, 2.5)},
		{"center": Vector2(-27.0, 11.0), "half": Vector2(2.0, 1.3)},
		{"center": Vector2(-27.0, 15.0), "half": Vector2(2.0, 1.3)},
		{"center": Vector2(27.0, 11.0), "half": Vector2(2.0, 1.3)},
		{"center": Vector2(27.0, 15.0), "half": Vector2(2.0, 1.3)}
	]
	for obstacle in static_obstacles:
		blockers.append(obstacle)
	return blockers


func _rebuild_navigation() -> void:
	if navigation == null:
		return
	navigation.call("rebuild", _collect_navigation_blockers())
	for actor in units:
		actor["navigation_revision"] = -1


func _begin_gather_target_mode() -> void:
	if match_finished:
		return
	var surveyor_count := 0
	for actor in selected_units:
		if int(actor.get("team", 0)) == 1 and String(actor.get("kind", "")) == "surveyor":
			surveyor_count += 1
	if surveyor_count == 0:
		hud_status.text = FrontlineLocale.text_for("status.gather_select_surveyor")
		return
	gather_target_mode = true
	placement_mode = ""
	rally_mode = false
	attack_move_mode = false
	hud_status.text = FrontlineLocale.text_for("status.gather_choose_field")
	FrontlineAudio.play_ui_confirm()
	if training_mode and training_step == 16:
		_set_tutorial_step(17)
	_refresh_hud()


func _issue_gather_order(deposit_index: int) -> void:
	if deposit_index < 0 or deposit_index >= deposit_stock.size():
		return
	if float(deposit_stock[deposit_index].get("amount", 0.0)) <= 0.0:
		hud_status.text = FrontlineLocale.text_for("status.gather_depleted")
		return
	var assigned := 0
	for actor in selected_units:
		if int(actor.get("team", 0)) != 1 or String(actor.get("kind", "")) != "surveyor":
			continue
		_assign_resource_run(actor, deposit_index)
		assigned += 1
	gather_target_mode = false
	if assigned > 0:
		var deposit_node := deposit_stock[deposit_index].get("node") as Node3D
		if is_instance_valid(deposit_node):
			_show_order_marker(deposit_node.position, "SUPPLY", Color(0.86, 0.70, 0.28))
		hud_status.text = FrontlineLocale.text_for("status.gather_assigned") % assigned
		FrontlineAudio.play_order_issued()
		if training_mode and training_step == 17:
			_set_tutorial_step(18)
	else:
		hud_status.text = FrontlineLocale.text_for("status.gather_select_surveyor")
	_refresh_hud()


func _assign_resource_run(actor: Dictionary, deposit_index: int) -> void:
	if String(actor.get("kind", "")) != "surveyor" or int(actor.get("team", 0)) != 1:
		return
	var deposit_node := deposit_stock[deposit_index].get("node") as Node3D
	if not is_instance_valid(deposit_node):
		return
	actor["gather_deposit_index"] = deposit_index
	actor["gather_state"] = "return" if float(actor.get("cargo_alloy", 0.0)) > 0.0 else "outbound"
	actor["gather_timer"] = 0.0
	actor["target_unit_id"] = 0
	actor["target_structure_id"] = 0
	actor["repair_target_id"] = 0
	actor["hold_position"] = false
	actor["attack_move_enabled"] = false
	actor["order_mode"] = "gather"
	actor["goal"] = deposit_node.position + Vector3(3.8, 0.0, 0.0)


func _nearest_supply_dropoff(from_position: Vector3) -> Dictionary:
	var best: Dictionary = {}
	var best_distance := INF
	for building in structures:
		if int(building.get("team", 0)) != 1:
			continue
		if not ["command", "warehouse"].has(String(building.get("kind", ""))):
			continue
		if float(building.get("construction_progress", 1.0)) < 0.999:
			continue
		var building_node := building.get("node") as Node3D
		if not is_instance_valid(building_node):
			continue
		var distance := Vector2(building_node.position.x - from_position.x, building_node.position.z - from_position.z).length()
		if distance < best_distance:
			best_distance = distance
			best = building
	return best


func _update_resource_gathering(delta: float) -> void:
	for actor in units:
		if int(actor.get("team", 0)) != 1 or String(actor.get("kind", "")) != "surveyor":
			continue
		var state := String(actor.get("gather_state", "idle"))
		if state == "idle":
			continue
		var actor_node := actor.get("node") as Node3D
		if not is_instance_valid(actor_node):
			continue
		var deposit_index := int(actor.get("gather_deposit_index", -1))
		if deposit_index < 0 or deposit_index >= deposit_stock.size():
			actor["gather_state"] = "idle"
			actor["gather_deposit_index"] = -1
			continue
		var reserve := float(deposit_stock[deposit_index].get("amount", 0.0))
		var cargo := float(actor.get("cargo_alloy", 0.0))
		var cargo_capacity := float(actor.get("cargo_capacity", SUPPLY_CARGO_CAPACITY))
		match state:
			"outbound":
				if reserve <= 0.0:
					actor["gather_state"] = "return" if cargo > 0.0 else "idle"
					continue
				var deposit_node := deposit_stock[deposit_index].get("node") as Node3D
				if not is_instance_valid(deposit_node):
					actor["gather_state"] = "idle"
					continue
				var collection_point := deposit_node.position + Vector3(3.8, 0.0, 0.0)
				actor["goal"] = collection_point
				var distance_to_field := Vector2(collection_point.x - actor_node.position.x, collection_point.z - actor_node.position.z).length()
				if distance_to_field <= 4.8:
					actor["gather_state"] = "harvest"
					actor["goal"] = actor_node.position
					actor["gather_timer"] = 0.0
			"harvest":
				if reserve <= 0.0 or cargo >= cargo_capacity - 0.01:
					actor["gather_state"] = "return"
					continue
				var amount := minf(SUPPLY_GATHER_RATE * delta, minf(reserve, cargo_capacity - cargo))
				if amount > 0.0:
					deposit_stock[deposit_index]["amount"] = maxf(0.0, reserve - amount)
					actor["cargo_alloy"] = cargo + amount
					actor["gather_timer"] = float(actor.get("gather_timer", 0.0)) + delta
					if int(float(actor["gather_timer"]) * 2.0) != int(maxf(0.0, float(actor["gather_timer"]) - delta) * 2.0):
						var reserve_label := deposit_stock[deposit_index].get("label") as Label3D
						if is_instance_valid(reserve_label):
							reserve_label.text = "FIELD RESERVE  %d" % int(deposit_stock[deposit_index]["amount"])
				if float(actor["cargo_alloy"]) >= cargo_capacity - 0.01 or float(deposit_stock[deposit_index]["amount"]) <= 0.0:
					actor["gather_state"] = "return"
			"return":
				var dropoff := _nearest_supply_dropoff(actor_node.position)
				if dropoff.is_empty():
					actor["gather_state"] = "idle"
					continue
				var dropoff_node := dropoff.get("node") as Node3D
				if not is_instance_valid(dropoff_node):
					actor["gather_state"] = "idle"
					continue
				var unloading_point := dropoff_node.position + Vector3(4.0, 0.0, 3.2)
				actor["goal"] = unloading_point
				var distance_to_base := Vector2(unloading_point.x - actor_node.position.x, unloading_point.z - actor_node.position.z).length()
				var storage_room := maxf(0.0, _resource_storage_capacity(1) - float(resources["alloy"]))
				if distance_to_base <= 5.0 and cargo > 0.0:
					var delivered := minf(cargo, storage_room)
					if delivered > 0.0:
						resources["alloy"] = minf(_resource_storage_capacity(1), float(resources["alloy"]) + delivered)
						actor["cargo_alloy"] = cargo - delivered
						FrontlineAudio.call("play_supply_delivery")
						hud_status.text = FrontlineLocale.text_for("status.gather_delivered") % int(delivered)
						if training_mode and training_step == 18:
							_set_tutorial_step(19)
						cargo = float(actor["cargo_alloy"])
					if cargo <= 0.01:
						if float(deposit_stock[deposit_index].get("amount", 0.0)) > 0.0:
							actor["gather_state"] = "outbound"
							var target_node := deposit_stock[deposit_index].get("node") as Node3D
							if is_instance_valid(target_node):
								actor["goal"] = target_node.position + Vector3(3.8, 0.0, 0.0)
							else:
								actor["gather_state"] = "idle"
					else:
							actor["gather_state"] = "idle"
							actor["gather_deposit_index"] = -1
				elif distance_to_base <= 5.0 and cargo > 0.0 and storage_room <= 0.0 and economy_alert_cooldown <= 0.0:
					hud_status.text = FrontlineLocale.text_for("status.gather_storage_full")
					economy_alert_cooldown = 12.0
		var cargo_visuals := actor.get("cargo_visuals") as Node3D
		if is_instance_valid(cargo_visuals):
			cargo_visuals.visible = float(actor.get("cargo_alloy", 0.0)) > 0.5


func _assign_nearby_starting_hauler() -> void:
	var surveyors: Array[Dictionary] = []
	for actor in units:
		if int(actor.get("team", 0)) == 1 and String(actor.get("kind", "")) == "surveyor":
			surveyors.append(actor)
	if surveyors.is_empty():
		return
	var hauler: Dictionary = surveyors[1] if surveyors.size() > 1 else surveyors[0]
	var hauler_node := hauler.get("node") as Node3D
	if not is_instance_valid(hauler_node):
		return
	var best_index := -1
	var best_distance := INF
	for index in range(mini(resource_deposits.size(), deposit_stock.size())):
		if float(deposit_stock[index].get("amount", 0.0)) <= 0.0 or not _has_been_explored(resource_deposits[index]):
			continue
		var distance := Vector2(resource_deposits[index].x - hauler_node.position.x, resource_deposits[index].z - hauler_node.position.z).length()
		if distance < best_distance:
			best_distance = distance
			best_index = index
	if best_index >= 0:
		_assign_resource_run(hauler, best_index)


func _update_capture(delta: float) -> void:
	for site in sites:
		var site_node: Node3D = site["node"]
		var player_presence := 0.0
		var rival_presence := 0.0
		for actor in units:
			var node := actor["node"] as Node3D
			if not is_instance_valid(node):
				continue
			if int(actor.get("target_unit_id", 0)) > 0 or int(actor.get("target_structure_id", 0)) > 0 or int(actor.get("repair_target_id", 0)) > 0:
				continue
			var distance := Vector2(node.position.x - site_node.position.x, node.position.z - site_node.position.z).length()
			if distance <= SITE_RADIUS:
				if int(actor["team"]) == 1:
					player_presence += float(actor["capture"])
				else:
					rival_presence += float(actor["capture"])
		var previous_owner := int(site["owner"])
		var progress := float(site["progress"])
		if player_presence > 0.0 and rival_presence == 0.0:
			var bonus := 1.0
			for building in structures:
				if int(building["team"]) == 1 and String(building["kind"]) == "relay":
					var relay_node: Node3D = building["node"]
					if Vector2(relay_node.position.x - site_node.position.x, relay_node.position.z - site_node.position.z).length() < 7.0:
						bonus += 0.45
			var signal_bonus := 1.12 if signal_surge_timer > 0.0 else 1.0
			var general_capture_bonus := 1.0 + float(general_rank - 1) * 0.05
			progress = minf(1.0, progress + delta * 0.075 * player_presence * bonus * signal_bonus * general_capture_bonus)
		elif rival_presence > 0.0 and player_presence == 0.0:
			progress = maxf(0.0, progress - delta * 0.075 * rival_presence)
		site["progress"] = progress
		if progress >= 0.995:
			site["owner"] = 1
		elif progress <= 0.005:
			site["owner"] = -1
		else:
			site["owner"] = 0
		if previous_owner != int(site["owner"]):
			var new_owner := int(site["owner"])
			hud_status.text = FrontlineLocale.text_for("status.relay_owner") % [String(site["name"]), _owner_name(new_owner)]
			_update_site_visual(site)
			if new_owner != 0:
				_award_capture_xp(site_node.position, new_owner)
				if new_owner == 1:
					FrontlineAudio.play_capture()
				else:
					FrontlineAudio.play_objective_alert()
			if new_owner == 1:
				_award_relay_command_point(site)
				if training_mode and training_step == 21 and String(site.get("name", "")) == training_target_site_name:
					_set_tutorial_step(22)



func _award_relay_command_point(site: Dictionary) -> void:
	var relay_name := String(site.get("name", ""))
	if relay_name.is_empty() or rewarded_relay_names.has(relay_name):
		return
	rewarded_relay_names.append(relay_name)
	if command_points < command_points_cap:
		command_points += 1
		hud_status.text = FrontlineLocale.text_for("general.command_point")
	else:
		hud_status.text = FrontlineLocale.text_for("general.command_points_full")
	_refresh_hud()


func _create_ion_cascade_visual(center: Vector3) -> void:
	var effect := Node3D.new()
	effect.name = "IonCascadeVisual"
	effect.position = Vector3(center.x, 0.0, center.z)
	world_root.add_child(effect)
	var outer_material := _make_material(Color(0.10, 0.72, 0.88, 0.24), 0.04, 0.22, Color(0.06, 0.52, 0.92))
	outer_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	outer_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var core_material := _make_material(Color(0.46, 0.91, 0.94, 0.30), 0.02, 0.16, Color(0.28, 0.84, 0.96))
	core_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	core_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_add_cylinder(effect, 0.52, 8.6, outer_material, Vector3(0.0, 4.3, 0.0))
	_add_cylinder(effect, 0.17, 8.9, core_material, Vector3(0.0, 4.45, 0.0))
	for ring_index in range(3):
		var radius := 5.0 + float(ring_index) * 5.0
		var ring := _add_torus(effect, radius, 0.09, outer_material, Vector3(0.0, 0.18 + float(ring_index) * 0.04, 0.0))
		ring.name = "IonWaveRing_%d" % ring_index
	var tween := create_tween()
	tween.tween_property(effect, "rotation:y", TAU, 2.6)
	tween.tween_callback(Callable(effect, "queue_free"))


func _use_ion_cascade() -> void:
	if match_finished:
		return
	if general_rank < 2:
		hud_status.text = FrontlineLocale.text_for("general.ion_unlock")
		return
	if ion_cascade_cooldown > 0.0:
		hud_status.text = FrontlineLocale.text_for("general.ion_cooldown") % ceili(ion_cascade_cooldown)
		return
	if command_points < 1:
		hud_status.text = FrontlineLocale.text_for("general.supply_missing")
		return
	if float(resources.get("energy", 0.0)) < 220.0:
		hud_status.text = FrontlineLocale.text_for("general.ion_energy")
		return
	var rival_command: Dictionary = {}
	for building in structures:
		if int(building.get("team", 0)) == -1 and String(building.get("kind", "")) == "command":
			rival_command = building
			break
	if rival_command.is_empty():
		hud_status.text = FrontlineLocale.text_for("general.ion_no_target")
		return
	var command_node := rival_command.get("node") as Node3D
	if not is_instance_valid(command_node):
		hud_status.text = FrontlineLocale.text_for("general.ion_no_target")
		return
	var center := command_node.position
	var affected_facilities := 0
	var affected_units := 0
	for building in structures:
		if int(building.get("team", 0)) != -1 or not ["workshop", "hangar"].has(String(building.get("kind", ""))):
			continue
		var building_node := building.get("node") as Node3D
		if not is_instance_valid(building_node) or building_node.position.distance_to(center) > 18.0:
			continue
		building["ion_disabled_timer"] = maxf(10.0, float(building.get("ion_disabled_timer", 0.0)))
		affected_facilities += 1
	for actor in units:
		if int(actor.get("team", 0)) != -1:
			continue
		var actor_node := actor.get("node") as Node3D
		if not is_instance_valid(actor_node) or Vector2(actor_node.position.x - center.x, actor_node.position.z - center.z).length() > 18.0:
			continue
		actor["ion_slow_timer"] = maxf(10.0, float(actor.get("ion_slow_timer", 0.0)))
		affected_units += 1
	if affected_facilities == 0 and affected_units == 0:
		hud_status.text = FrontlineLocale.text_for("general.ion_no_target")
		return
	resources["energy"] = float(resources["energy"]) - 220.0
	command_points -= 1
	ion_cascade_cooldown = 120.0
	_create_ion_cascade_visual(center)
	hud_status.text = FrontlineLocale.text_for("general.ion_active") % [affected_facilities, affected_units]
	_refresh_hud()


func _activate_command_power() -> void:
	if match_finished:
		return
	if general_rank < 2:
		hud_status.text = FrontlineLocale.text_for("general.power_unlock")
		return
	if command_power_cooldown > 0.0:
		hud_status.text = FrontlineLocale.text_for("general.power_cooldown") % ceili(command_power_cooldown)
		return
	if command_points < 1:
		hud_status.text = FrontlineLocale.text_for("general.supply_missing")
		return
	command_points -= 1
	command_power_cooldown = 90.0
	match active_command_profile:
		"northwatch_recon":
			scan_timer = maxf(scan_timer, 18.0)
			scan_cooldown = maxf(scan_cooldown, 76.0)
			_update_fog_of_war()
			hud_status.text = FrontlineLocale.text_for("general.power_northwatch_active")
		"bastion_engineering":
			rapid_fabrication_timer = 22.0
			hud_status.text = FrontlineLocale.text_for("general.power_bastion_active")
		_:
			var capacity := _resource_storage_capacity(1)
			var warehouse_count := 0
			for building in structures:
				if int(building.get("team", 0)) == 1 and String(building.get("kind", "")) == "warehouse" and float(building.get("construction_progress", 1.0)) >= 0.999:
					warehouse_count += 1
			var alloy_drop := 210.0 + float(warehouse_count) * 25.0
			resources["alloy"] = minf(capacity, float(resources["alloy"]) + alloy_drop)
			resources["energy"] = minf(capacity, float(resources["energy"]) + 125.0)
			hud_status.text = FrontlineLocale.text_for("general.power_atlas_active") % [int(alloy_drop), 125]
	_refresh_hud()


func _promote_general() -> void:
	if match_finished or general_rank >= 3:
		hud_status.text = FrontlineLocale.text_for("general.max_rank")
		return
	var alloy_cost := 280.0 if general_rank == 1 else 420.0
	var energy_cost := 160.0 if general_rank == 1 else 260.0
	if float(resources["alloy"]) < alloy_cost or float(resources["energy"]) < energy_cost:
		hud_status.text = FrontlineLocale.text_for("general.resources_missing")
		return
	resources["alloy"] = float(resources["alloy"]) - alloy_cost
	resources["energy"] = float(resources["energy"]) - energy_cost
	general_rank += 1
	command_points_cap += 1
	command_points = mini(command_points + 1, command_points_cap)
	hud_status.text = FrontlineLocale.text_for("general.rank_up")
	_refresh_hud()


func _use_supply_convoy() -> void:
	if match_finished:
		return
	if command_points < 1:
		hud_status.text = FrontlineLocale.text_for("general.supply_missing")
		return
	command_points -= 1
	var storage_capacity := _resource_storage_capacity(1)
	resources["alloy"] = minf(storage_capacity, float(resources["alloy"]) + 150.0)
	resources["energy"] = minf(storage_capacity, float(resources["energy"]) + 100.0)
	hud_status.text = FrontlineLocale.text_for("general.supply_received")
	_refresh_hud()


func _refresh_general_board() -> void:
	if not is_instance_valid(general_rank_label):
		return
	general_rank_label.text = "%s  %d / 3" % [FrontlineLocale.text_for("general.rank"), general_rank]
	general_rank_progress.value = float(general_rank)
	general_doctrine_label.text = FrontlineLocale.text_for("doctrine." + active_command_profile + ".card").replace("\n", "  /  ")
	general_doctrine_description.text = FrontlineLocale.text_for("doctrine." + active_command_profile + ".description")
	command_points_label.text = "%s  %d / %d" % [FrontlineLocale.text_for("general.points"), command_points, command_points_cap]
	general_passive_label.text = FrontlineLocale.text_for("general.passive") % [
		int((general_rank - 1) * 10),
		int((general_rank - 1) * 5)
	]
	if general_rank == 1:
		general_promote_button.tooltip_text = FrontlineLocale.text_for("general.rank_cost_2")
	elif general_rank == 2:
		general_promote_button.tooltip_text = FrontlineLocale.text_for("general.rank_cost_3")
	else:
		general_promote_button.tooltip_text = FrontlineLocale.text_for("general.max_rank")
	general_promote_button.disabled = general_rank >= 3
	supply_convoy_button.disabled = command_points < 1
	if is_instance_valid(general_supply_info_label):
		general_supply_info_label.text = FrontlineLocale.text_for("general.supply_info")
		if general_rank < 2:
			general_supply_info_label.text += "\n" + FrontlineLocale.text_for("general.power_unlock")
		elif rapid_fabrication_timer > 0.0 and active_command_profile == "bastion_engineering":
			general_supply_info_label.text += "\n" + (FrontlineLocale.text_for("general.fabrication_remaining") % ceili(rapid_fabrication_timer))
	if is_instance_valid(general_power_button):
		var power_key := "general.power_atlas_button"
		match active_command_profile:
			"northwatch_recon":
				power_key = "general.power_northwatch_button"
			"bastion_engineering":
				power_key = "general.power_bastion_button"
		general_power_button.text = FrontlineLocale.text_for(power_key)
		general_power_button.disabled = general_rank < 2 or command_points < 1 or command_power_cooldown > 0.0
		if general_rank < 2:
			general_power_button.tooltip_text = FrontlineLocale.text_for("general.power_unlock")
		elif command_power_cooldown > 0.0:
			general_power_button.tooltip_text = FrontlineLocale.text_for("general.power_cooldown") % ceili(command_power_cooldown)
		else:
			general_power_button.tooltip_text = FrontlineLocale.text_for("general.power_spend")


func _apply_localization(_language: String = "") -> void:
	if is_instance_valid(ui_root):
		ui_root.layout_direction = Control.LAYOUT_DIRECTION_RTL if FrontlineLocale.current_language == "ar" else Control.LAYOUT_DIRECTION_LTR
		_apply_localized_controls(ui_root)
	if is_instance_valid(hud_title):
		hud_title.text = FrontlineLocale.text_for("hud.title_short" if hud_compact_layout else "hud.title")
	if is_instance_valid(command_tabs):
		var keys := ["tab.base", "tab.infantry", "tab.vehicles", "tab.air", "tab.command", "tab.upgrades", "tab.operations", "tab.general", "tab.market"]
		for index in range(mini(command_tabs.get_tab_count(), keys.size())):
			command_tabs.set_tab_title(index, FrontlineLocale.text_for(keys[index]))
	if is_instance_valid(pause_button):
		var pause_key := "hud.resume" if user_paused else "hud.pause"
		pause_button.set_meta("frontline_translation_key", pause_key)
		pause_button.text = FrontlineLocale.text_for(pause_key)
	if is_instance_valid(economy_help_button):
		economy_help_button.tooltip_text = FrontlineLocale.text_for("economy.help.tooltip")
	if is_instance_valid(economy_help_panel):
		if FrontlineLocale.current_language == "ar":
			economy_help_panel.anchor_left = 1.0
			economy_help_panel.anchor_right = 1.0
			economy_help_panel.offset_left = -340.0
			economy_help_panel.offset_right = -14.0
		else:
			economy_help_panel.anchor_left = 0.0
			economy_help_panel.anchor_right = 0.0
			economy_help_panel.offset_left = 14.0
			economy_help_panel.offset_right = 340.0
	_refresh_general_board()
	if training_mode and training_step >= 0:
		_set_tutorial_step(training_step)
	_refresh_command_context()


func _apply_localized_controls(parent: Node) -> void:
	for child in parent.get_children():
		if child is Label or child is Button:
			if child.has_meta("frontline_translation_key"):
				var translation_key := String(child.get_meta("frontline_translation_key"))
				child.text = _command_button_caption(translation_key) if translation_key.begins_with("action.") else FrontlineLocale.text_for(translation_key)
		_apply_localized_controls(child)


func _update_site_visual(site: Dictionary) -> void:
	var owner := int(site["owner"])
	var color := PLAYER_COLOR if owner == 1 else (RIVAL_COLOR if owner == -1 else NEUTRAL_COLOR)
	var ring: MeshInstance3D = site["ring"]
	var mat := ring.material_override as StandardMaterial3D
	if mat:
		mat.albedo_color = color
		mat.emission = color * 0.28
	var beacon: MeshInstance3D = site["beacon"]
	var beacon_mat := beacon.material_override as StandardMaterial3D
	if beacon_mat:
		beacon_mat.albedo_color = color.lightened(0.20)
		beacon_mat.emission = color * 0.55


func _update_rival_ai(delta: float) -> void:
	if mission_key == "frontier_survey" and match_elapsed < mission_opening_seconds:
		return
	ai_tick += delta
	ai_production_tick -= delta
	if ai_tick >= 2.4:
		ai_tick = 0.0
		for actor in units:
			if int(actor.get("team", 0)) != -1:
				continue
			if int(actor.get("target_unit_id", 0)) > 0 or int(actor.get("target_structure_id", 0)) > 0 or int(actor.get("repair_target_id", 0)) > 0:
				continue
			var node := actor.get("node") as Node3D
			if not is_instance_valid(node):
				continue

			var role := String(actor.get("ai_role", "escort"))
			var assigned_name := String(actor.get("ai_objective_site", ""))
			var assigned_site := _find_rival_site_by_name(assigned_name)
			if not assigned_site.is_empty():
				var context := _rival_site_context(assigned_site, node.position, actor)
				var guard := _rival_guard_candidate(assigned_site)
				var is_guard := false
				if not guard.is_empty():
					var guard_node := guard.get("node") as Node3D
					is_guard = is_instance_valid(guard_node) and guard_node.get_instance_id() == node.get_instance_id()
				var keep_assignment := bool(rival_tactics.call("should_keep_assignment", context, role, is_guard))
				if keep_assignment:
					var site_node := assigned_site.get("node") as Node3D
					var site_distance := 100.0
					if is_instance_valid(site_node):
						site_distance = Vector2(site_node.position.x - node.position.x, site_node.position.z - node.position.z).length()
					if bool(rival_tactics.call("should_hold_guard", context, site_distance, is_guard)):
						actor["hold_position"] = true
						actor["order_mode"] = "hold"
						actor["goal"] = node.position
					else:
						actor["hold_position"] = false
						actor["order_mode"] = "capture" if role == "capture" else "move"
					continue
				actor["ai_objective_site"] = ""
				actor["hold_position"] = false

			var objective := _choose_rival_objective(node.position, role)
			if not objective.is_empty():
				_assign_rival_objective(actor, objective)

	if ai_production_tick <= 0.0:
		ai_production_tick = rival_ai_interval
		var workshop: Dictionary = {}
		for building in structures:
			if int(building.get("team", 0)) == -1 and String(building.get("kind", "")) == "workshop":
				workshop = building
				break
		if workshop.is_empty():
			_rival_try_base_expansion()
			return
		if _rival_try_economic_expansion():
			return
		if _rival_try_base_expansion():
			return
		var player_sentinels := 0
		var rival_sentinels := 0
		var rival_aegis := 0
		var player_bastions := 0
		var player_air_strikers := 0
		var rival_skyguards := 0
		var player_heavy_armor := 0
		var rival_heavy_armor := 0
		for actor in units:
			var actor_node := actor.get("node") as Node3D
			if not is_instance_valid(actor_node):
				continue
			var actor_kind := String(actor.get("kind", ""))
			var actor_team := int(actor.get("team", 0))
			if actor_team == 1 and not _unit_visible_to_team(actor, -1):
				continue
			if actor_kind == "sentinel" and actor_team == 1:
				player_sentinels += 1
			elif actor_kind == "sentinel" and actor_team == -1:
				rival_sentinels += 1
			if actor_kind == "aegis" and actor_team == -1:
				rival_aegis += 1
			if actor_team == 1 and actor_kind in ["wraith", "falcon", "viper_heli"]:
				player_air_strikers += 1
			if actor_kind == "skyguard" and actor_team == -1:
				rival_skyguards += 1
			if actor_kind in ["vanguard", "bulwark"] and actor_team == 1:
				player_heavy_armor += 1
			elif actor_kind in ["vanguard", "bulwark"] and actor_team == -1:
				rival_heavy_armor += 1
		for building in structures:
			if int(building.get("team", 0)) != 1:
				continue
			var building_node := building.get("node") as Node3D
			if is_instance_valid(building_node) and _team_can_see_position(-1, building_node.position) and String(building.get("kind", "")) == "bastion":
				player_bastions += 1
		if _rival_try_air_production(player_air_strikers, player_heavy_armor):
			return
		var kind := "surveyor"
		if player_air_strikers > rival_skyguards and rival_skyguards < 4:
			kind = "skyguard"
		elif player_heavy_armor > rival_heavy_armor + 1:
			kind = "bulwark"
		elif player_sentinels >= 2 and rival_aegis == 0:
			kind = "aegis"
		elif player_sentinels > rival_sentinels and rival_sentinels < 3:
			kind = "sentinel"
		elif player_bastions > 0:
			kind = "vanguard"
		var profile := _unit_rules(kind)
		var total_cost := float(profile["alloy"]) + float(profile["energy"])
		if enemy_resources >= total_cost:
			enemy_resources -= total_cost
			var workshop_node := workshop["node"] as Node3D
			_create_unit(-1, kind, workshop_node.position + Vector3(3.0, 0.0, 0.0))
			var new_unit: Dictionary = units[units.size() - 1]
			var objective := _choose_rival_objective(workshop_node.position, String(new_unit.get("ai_role", "escort")))
			if not objective.is_empty():
				_assign_rival_objective(new_unit, objective)



func _rival_try_base_expansion() -> bool:
	var snapshot := {
		"bank": enemy_resources,
		"elapsed": match_elapsed,
		"workshops": 0,
		"hangars": 0,
		"research_labs": 0,
		"bastions": 0,
		"warehouses": 0,
		"player_air": 0
	}
	var rival_command_position := Vector3(24.0, 0.0, 0.0)
	for building in structures:
		if int(building.get("team", 0)) == -1:
			var kind := String(building.get("kind", ""))
			match kind:
				"workshop":
					snapshot["workshops"] += 1
				"hangar":
					snapshot["hangars"] += 1
				"research_lab":
					snapshot["research_labs"] += 1
				"bastion":
					snapshot["bastions"] += 1
				"warehouse":
					snapshot["warehouses"] += 1
				"command":
					var command_node := building.get("node") as Node3D
					if is_instance_valid(command_node):
						rival_command_position = command_node.position
	for actor in units:
		if int(actor.get("team", 0)) == 1 and _unit_visible_to_team(actor, -1) and String(actor.get("kind", "")) in ["wraith", "falcon", "viper_heli"]:
			snapshot["player_air"] += 1
	var action := String(rival_tactics.call("choose_base_action", snapshot))
	var costs := {
		"workshop": Vector2(210.0, 120.0),
		"hangar": Vector2(265.0, 170.0),
		"research_lab": Vector2(210.0, 135.0),
		"bastion": Vector2(230.0, 150.0),
		"warehouse": Vector2(190.0, 95.0)
	}
	if not costs.has(action):
		return false
	var cost: Vector2 = costs[action]
	var total_cost := cost.x + cost.y
	if enemy_resources < total_cost:
		return false
	var offsets: Array[Vector3] = [
		Vector3(10.0, 0.0, 9.0), Vector3(10.0, 0.0, -9.0),
		Vector3(-10.0, 0.0, 9.0), Vector3(-10.0, 0.0, -9.0),
		Vector3(0.0, 0.0, 15.0), Vector3(0.0, 0.0, -15.0),
		Vector3(17.0, 0.0, 0.0), Vector3(-17.0, 0.0, 0.0),
		Vector3(19.0, 0.0, 12.0), Vector3(-19.0, 0.0, -12.0),
		Vector3(19.0, 0.0, -12.0), Vector3(-19.0, 0.0, 12.0)
	]
	for offset in offsets:
		var candidate := rival_command_position + offset
		if absf(candidate.x) > MAP_LIMIT - 8.0 or absf(candidate.z) > MAP_LIMIT - 8.0:
			continue
		var clear_slot := true
		var near_network := false
		for building in structures:
			var building_node := building.get("node") as Node3D
			if not is_instance_valid(building_node):
				continue
			var distance := Vector2(candidate.x - building_node.position.x, candidate.z - building_node.position.z).length()
			if int(building.get("team", 0)) == -1 and distance <= 17.0:
				near_network = true
			var minimum_spacing := 7.4 if action == "hangar" or String(building.get("kind", "")) == "hangar" else 6.0
			if distance < minimum_spacing:
				clear_slot = false
				break
		if not clear_slot or not near_network:
			continue
		enemy_resources -= total_cost
		_create_structure(-1, action, candidate)
		var new_building: Dictionary = structures[structures.size() - 1]
		var build_duration := 14.0 if action in ["hangar", "research_lab"] else (11.0 if action == "bastion" else 12.0)
		_begin_structure_construction(new_building, build_duration)
		_rebuild_navigation()
		return true
	return false


func _rival_try_air_production(player_air_strikers: int, player_heavy_armor: int) -> bool:
	var hangar: Dictionary = {}
	var rival_falcons := 0
	var rival_vipers := 0
	var rival_medevacs := 0
	var rival_drones := 0
	var injured_rival_units := 0
	for actor in units:
		if int(actor.get("team", 0)) != -1:
			continue
		var kind := String(actor.get("kind", ""))
		if kind == "falcon":
			rival_falcons += 1
		elif kind == "viper_heli":
			rival_vipers += 1
		elif kind == "medevac_heli":
			rival_medevacs += 1
		elif kind == "scout_drone":
			rival_drones += 1
		if float(actor.get("hp", 0.0)) < float(actor.get("max_hp", 0.0)) * 0.72:
			injured_rival_units += 1
	for building in structures:
		if int(building.get("team", 0)) != -1 or String(building.get("kind", "")) != "hangar":
			continue
		if float(building.get("construction_progress", 1.0)) < 0.999:
			continue
		hangar = building
		break
	if hangar.is_empty():
		return false
	var hangar_key := String(hangar.get("facility_key", ""))
	var active_or_queued := _aircraft_count_for_hangar(hangar_key) + (hangar.get("queue", []) as Array).size()
	if active_or_queued >= int(hangar.get("aircraft_capacity", AIRCRAFT_CAPACITY)):
		return false
	var kind := "scout_drone"
	if player_air_strikers > rival_falcons and rival_falcons < 2:
		kind = "falcon"
	elif player_heavy_armor >= 2 and rival_vipers < 2:
		kind = "viper_heli"
	elif injured_rival_units >= 2 and rival_medevacs == 0:
		kind = "medevac_heli"
	elif rival_drones > 0 and rival_vipers < 1:
		kind = "viper_heli"
	var profile := _unit_rules(kind)
	var total_cost := float(profile["alloy"]) + float(profile["energy"])
	if enemy_resources < total_cost:
		return false
	enemy_resources -= total_cost
	var queue: Array = hangar.get("queue", [])
	var was_empty := queue.is_empty()
	queue.append(kind)
	hangar["queue"] = queue
	if was_empty:
		hangar["production_timer"] = float(profile["build"])
	return true


func _rival_try_economic_expansion() -> bool:
	var rival_extractors := 0
	var rival_generators := 0
	var used_deposits: Dictionary = {}
	for building in structures:
		if int(building.get("team", 0)) != -1:
			continue
		var kind := String(building.get("kind", ""))
		if kind == "extractor":
			rival_extractors += 1
			var deposit_index := int(building.get("deposit_index", -1))
			if deposit_index >= 0:
				used_deposits[deposit_index] = true
		elif kind == "generator":
			rival_generators += 1
	var free_deposits: Array[int] = []
	for index in range(mini(resource_deposits.size(), deposit_stock.size())):
		if used_deposits.has(index):
			continue
		if float(deposit_stock[index].get("amount", 0.0)) > 180.0:
			free_deposits.append(index)
	var action := String(rival_tactics.call("choose_economy_action", {
		"bank": enemy_resources,
		"extractors": rival_extractors,
		"generators": rival_generators,
		"free_deposits": free_deposits.size()
	}))
	if action == "extractor" and not free_deposits.is_empty() and enemy_resources >= 330.0:
		var rival_command_position := Vector3(24.0, 0.0, 0.0)
		for building in structures:
			if int(building.get("team", 0)) == -1 and String(building.get("kind", "")) == "command":
				var command_node := building.get("node") as Node3D
				if is_instance_valid(command_node):
					rival_command_position = command_node.position
				break
		var best_index := free_deposits[0]
		var best_distance := INF
		for index in free_deposits:
			var deposit_position: Vector3 = resource_deposits[index]
			var distance := Vector2(deposit_position.x - rival_command_position.x, deposit_position.z - rival_command_position.z).length()
			if distance < best_distance:
				best_distance = distance
				best_index = index
		enemy_resources -= 330.0
		_create_structure(-1, "extractor", resource_deposits[best_index] + Vector3(-3.0, 0.0, 0.0))
		structures[structures.size() - 1]["deposit_index"] = best_index
		_rebuild_navigation()
		return true
	if action == "generator" and enemy_resources >= 260.0:
		var rival_base := Vector3(24.0, 0.0, 0.0)
		for building in structures:
			if int(building.get("team", 0)) == -1 and String(building.get("kind", "")) == "command":
				var command_node := building.get("node") as Node3D
				if is_instance_valid(command_node):
					rival_base = command_node.position
				break
		var offsets: Array[Vector3] = [
			Vector3(8.0, 0.0, 8.0),
			Vector3(8.0, 0.0, -8.0),
			Vector3(-8.0, 0.0, 8.0),
			Vector3(-8.0, 0.0, -8.0),
			Vector3(12.0, 0.0, 0.0)
		]
		for offset in offsets:
			var candidate := rival_base + offset
			var clear_slot := true
			for building in structures:
				var building_node := building.get("node") as Node3D
				if not is_instance_valid(building_node):
					continue
				var distance := Vector2(candidate.x - building_node.position.x, candidate.z - building_node.position.z).length()
				if distance < 5.8:
					clear_slot = false
					break
			if clear_slot:
				enemy_resources -= 260.0
				_create_structure(-1, "generator", candidate)
				_rebuild_navigation()
				return true
	return false


func _find_rival_site_by_name(site_name: String) -> Dictionary:
	if site_name.is_empty():
		return {}
	for site in sites:
		if String(site.get("name", "")) == site_name:
			if mission_objective_mode == "central" and String(site_name) != "CENTRAL RELAY":
				return {}
			return site
	return {}


func _rival_site_context(site: Dictionary, from: Vector3, actor: Dictionary = {}) -> Dictionary:
	var site_node := site.get("node") as Node3D
	if not is_instance_valid(site_node):
		return {}
	var site_name := String(site.get("name", ""))
	var assigned := 0
	var capture_assignments := 0
	var rival_presence := 0
	var player_presence := 0
	var player_air_presence := 0
	for candidate in units:
		var candidate_node := candidate.get("node") as Node3D
		if not is_instance_valid(candidate_node):
			continue
		var candidate_team := int(candidate.get("team", 0))
		var candidate_role := String(candidate.get("ai_role", "escort"))
		if candidate_team == -1 and String(candidate.get("ai_objective_site", "")) == site_name and candidate != actor:
			assigned += 1
			if candidate_role == "capture":
				capture_assignments += 1
		var distance := Vector2(candidate_node.position.x - site_node.position.x, candidate_node.position.z - site_node.position.z).length()
		if distance > SITE_RADIUS + 3.0:
			continue
		if candidate_team == -1:
			rival_presence += 1
		elif candidate_team == 1 and _team_can_see_position(-1, candidate_node.position):
			player_presence += 1
			if bool(candidate.get("is_air", false)):
				player_air_presence += 1
	var from_distance := Vector2(site_node.position.x - from.x, site_node.position.z - from.z).length()
	return {
		"name": site_name,
		"owner": int(site.get("owner", 0)),
		"progress": float(site.get("progress", 0.5)),
		"distance": from_distance,
		"assigned": assigned,
		"capture_assignments": capture_assignments,
		"rival_presence": rival_presence,
		"player_presence": player_presence,
		"player_air_presence": player_air_presence,
		"current": false
	}


func _rival_guard_candidate(site: Dictionary) -> Dictionary:
	var site_name := String(site.get("name", ""))
	var best: Dictionary = {}
	var best_priority := 99
	var best_id := 2147483647
	for actor in units:
		if int(actor.get("team", 0)) != -1 or String(actor.get("ai_objective_site", "")) != site_name:
			continue
		var node := actor.get("node") as Node3D
		if not is_instance_valid(node):
			continue
		var role := String(actor.get("ai_role", "escort"))
		var priority := 3
		match role:
			"escort":
				priority = 0
			"support":
				priority = 1
			"air_defense":
				priority = 2
			"assault":
				priority = 3
			"capture":
				priority = 4
		var candidate_id := int(node.get_instance_id())
		if priority < best_priority or (priority == best_priority and candidate_id < best_id):
			best = actor
			best_priority = priority
			best_id = candidate_id
	return best


func _assign_rival_objective(actor: Dictionary, site: Dictionary) -> void:
	var site_node := site.get("node") as Node3D
	var actor_node := actor.get("node") as Node3D
	if not is_instance_valid(site_node) or not is_instance_valid(actor_node):
		return
	var site_name := String(site.get("name", ""))
	var role := String(actor.get("ai_role", "escort"))
	var slot := 0
	for candidate in units:
		if candidate == actor:
			continue
		if int(candidate.get("team", 0)) == -1 and String(candidate.get("ai_objective_site", "")) == site_name:
			slot += 1
	var angle := float(slot) * 2.399963
	var radius := 2.55 if role == "capture" else 3.85
	var offset := Vector3(cos(angle) * radius, 0.0, sin(angle) * radius)
	actor["goal"] = site_node.position + offset
	actor["ai_objective_site"] = site_name
	actor["hold_position"] = false
	actor["attack_move_enabled"] = false
	actor["order_mode"] = "capture" if role == "capture" else "move"
	actor["target_unit_id"] = 0
	actor["target_structure_id"] = 0
	actor["repair_target_id"] = 0
	actor["navigation_path"] = []
	actor["navigation_index"] = 0


func _choose_rival_objective(from: Vector3, role: String = "escort") -> Dictionary:
	var best: Dictionary = {}
	var best_score := INF
	for site_index in range(sites.size()):
		if mission_objective_mode == "central" and site_index != 1:
			continue
		var site: Dictionary = sites[site_index]
		var context := _rival_site_context(site, from)
		if context.is_empty():
			continue
		var score := float(rival_tactics.call("score_objective", context, role))
		if score < best_score:
			best_score = score
			best = site
	return best


func _update_match_state(delta: float) -> void:
	match_elapsed += delta
	var player_sites := 0
	var rival_sites := 0
	var player_command := false
	var rival_command := false
	for site in sites:
		if int(site.get("owner", 0)) == 1:
			player_sites += 1
		elif int(site.get("owner", 0)) == -1:
			rival_sites += 1
	for building in structures:
		if String(building.get("kind", "")) == "command":
			if int(building.get("team", 0)) == 1:
				player_command = true
			else:
				rival_command = true
	if not player_command:
		_finish_match(false, "command")
		return
	if not rival_command:
		_finish_match(true, "command")
		return
	if mission_objective_mode == "central":
		var central_owner := int(sites[1].get("owner", 0)) if sites.size() > 1 else 0
		player_hold = player_hold + delta if central_owner == 1 else 0.0
		rival_hold = rival_hold + delta if central_owner == -1 else 0.0
	else:
		player_hold = player_hold + delta if player_sites >= 2 else 0.0
		rival_hold = rival_hold + delta if rival_sites >= 2 else 0.0
	if match_elapsed >= mission_opening_seconds and player_hold >= win_hold_seconds:
		_finish_match(true, "relay")
	elif match_elapsed >= mission_opening_seconds and rival_hold >= win_hold_seconds:
		_finish_match(false, "relay")
	elif match_elapsed >= match_time_limit:
		var player_score := _calculate_match_score(1)
		var rival_score := _calculate_match_score(-1)
		if is_equal_approx(player_score, rival_score):
			_finish_match(false, "draw")
		else:
			_finish_match(player_score > rival_score, "time")


func _calculate_match_score(team: int) -> float:
	var score := 0.0
	for site in sites:
		if int(site.get("owner", 0)) == team:
			score += 120.0
	for building in structures:
		if int(building.get("team", 0)) != team:
			continue
		var max_hp := maxf(1.0, float(building.get("max_hp", 1.0)))
		var integrity := clampf(float(building.get("hp", 0.0)) / max_hp, 0.0, 1.0)
		score += 34.0 * integrity if String(building.get("kind", "")) == "command" else 13.0 * integrity
	for actor in units:
		if int(actor.get("team", 0)) != team:
			continue
		var max_hp := maxf(1.0, float(actor.get("max_hp", 1.0)))
		score += 7.0 + 4.0 * clampf(float(actor.get("hp", 0.0)) / max_hp, 0.0, 1.0)
	if team == 1:
		score += (float(resources.get("alloy", 0.0)) + float(resources.get("energy", 0.0))) * 0.02
	else:
		score += enemy_resources * 0.02
	return score


func _build_match_report() -> Dictionary:
	var player_units_remaining := 0
	var rival_units_remaining := 0
	var player_structures_remaining := 0
	var rival_structures_remaining := 0
	var player_relays := 0
	var rival_relays := 0
	for actor in units:
		if int(actor.get("team", 0)) == 1:
			player_units_remaining += 1
		elif int(actor.get("team", 0)) == -1:
			rival_units_remaining += 1
	for building in structures:
		if int(building.get("team", 0)) == 1:
			player_structures_remaining += 1
		elif int(building.get("team", 0)) == -1:
			rival_structures_remaining += 1
	for site in sites:
		if int(site.get("owner", 0)) == 1:
			player_relays += 1
		elif int(site.get("owner", 0)) == -1:
			rival_relays += 1
	return {
		"player_score": int(round(_calculate_match_score(1))),
		"rival_score": int(round(_calculate_match_score(-1))),
		"player_units": player_units_remaining,
		"rival_units": rival_units_remaining,
		"player_structures": player_structures_remaining,
		"rival_structures": rival_structures_remaining,
		"player_relays": player_relays,
		"rival_relays": rival_relays,
		"player_alloy": int(float(resources.get("alloy", 0.0))),
		"player_energy": int(float(resources.get("energy", 0.0)))
	}


func _finish_match(player_won: bool, reason: String = "objective") -> void:
	if match_finished:
		return
	if layout_edit_mode:
		_cancel_structure_layout_edit(false)
	_set_paused(false)
	match_finished = true
	FrontlineAudio.play_match_result(player_won and reason != "draw")
	end_panel.visible = true
	var report := _build_match_report()
	var career_stats: Dictionary = FrontlineCareer.record_match(
		"win" if player_won and reason != "draw" else ("draw" if reason == "draw" else "loss"),
		reason, mission_key, match_elapsed, int(report["player_score"]), int(report["rival_score"])
	)
	var column := VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 9)
	end_panel.add_child(column)
	var title_key := "end.draw_title"
	var detail_key := "end.draw_detail"
	if reason != "draw":
		if reason == "command":
			title_key = "end.win_title" if player_won else "end.loss_title"
			detail_key = "end.win_command" if player_won else "end.loss_command"
		elif reason == "relay":
			title_key = "end.win_title" if player_won else "end.loss_title"
			detail_key = "end.win_relay" if player_won else "end.loss_relay"
		elif reason == "time":
			title_key = "end.win_title" if player_won else "end.loss_title"
			detail_key = "end.win_time" if player_won else "end.loss_time"
	var result_color := Color(0.72, 0.79, 0.83) if reason == "draw" else (PLAYER_COLOR if player_won else RIVAL_COLOR)
	var heading := _make_label(title_key, 28, result_color)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(heading)
	var detail := _make_label(detail_key, 16, LIGHT_TEXT)
	detail.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(detail)
	var duration := int(match_elapsed)
	var mission_title := FrontlineLocale.text_for("mission." + mission_key + ".title")
	var summary := FrontlineLocale.text_for("end.summary") % [
		mission_title, player_units_lost, rival_units_lost, report["player_relays"], report["rival_relays"],
		int(duration / 60), duration % 60
	]
	if reason == "draw":
		summary += "\n" + FrontlineLocale.text_for("end.draw_detail")
	var report_text := FrontlineLocale.text_for("end.score_line") % [report["player_score"], report["rival_score"]]
	report_text += "\n" + (FrontlineLocale.text_for("end.forces_line") % [report["player_units"], report["rival_units"]])
	report_text += "\n" + (FrontlineLocale.text_for("end.infrastructure_line") % [report["player_structures"], report["rival_structures"]])
	report_text += "\n" + (FrontlineLocale.text_for("end.reserve_line") % [report["player_alloy"], report["player_energy"]])
	report_text += "\n" + (FrontlineLocale.text_for("end.career_line") % [career_stats.get("wins", 0), career_stats.get("losses", 0), career_stats.get("draws", 0), career_stats.get("matches", 0)])
	var summary_label := _make_label(summary, 15, Color(0.72, 0.86, 0.84))
	summary_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	summary_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(summary_label)
	var report_label := _make_label(report_text, 14, Color(0.59, 0.79, 0.79))
	report_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	report_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(report_label)
	var restart := Button.new()
	restart.text = FrontlineLocale.text_for("end.play_again")
	restart.set_meta("frontline_translation_key", "end.play_again")
	restart.custom_minimum_size = Vector2(280.0, 50.0)
	restart.add_theme_font_size_override("font_size", 16)
	restart.pressed.connect(_restart_match)
	column.add_child(restart)
	var quit_button := Button.new()
	quit_button.text = FrontlineLocale.text_for("end.quit")
	quit_button.set_meta("frontline_translation_key", "end.quit")
	quit_button.custom_minimum_size = Vector2(280.0, 48.0)
	quit_button.add_theme_font_size_override("font_size", 15)
	quit_button.pressed.connect(func(): get_tree().quit())
	column.add_child(quit_button)

func _dismantle_selected_structure() -> void:
	if match_finished or training_mode or selected_structure.is_empty():
		return
	var kind := String(selected_structure.get("kind", ""))
	if kind == "command" or int(selected_structure.get("team", 0)) != 1:
		return
	var structure_id := int(selected_structure.get("id", -1))
	if dismantle_confirm_id != structure_id:
		dismantle_confirm_id = structure_id
		hud_status.text = FrontlineLocale.text_for("status.dismantle_confirm") % _structure_display_name(kind)
		_refresh_hud()
		return

	var building_costs := {
		"workshop": [210.0, 120.0],
		"generator": [115.0, 85.0],
		"extractor": [135.0, 45.0],
		"relay": [100.0, 125.0],
		"bastion": [230.0, 150.0],
		"research_lab": [210.0, 135.0],
		"hangar": [265.0, 170.0],
		"warehouse": [190.0, 95.0],
		"trade_exchange": [260.0, 110.0]
	}
	var cost: Array = building_costs.get(kind, [0.0, 0.0])
	var progress := clampf(float(selected_structure.get("construction_progress", 1.0)), 0.0, 1.0)
	var refund_factor := 0.35 if progress >= 0.999 else 0.08 * progress
	var alloy_refund := float(cost[0]) * refund_factor
	var energy_refund := float(cost[1]) * refund_factor
	var storage_capacity := _resource_storage_capacity(1)
	resources["alloy"] = minf(storage_capacity, float(resources["alloy"]) + alloy_refund)
	resources["energy"] = minf(storage_capacity, float(resources["energy"]) + energy_refund)
	var construction_visual := selected_structure.get("construction_visual") as Node3D
	if is_instance_valid(construction_visual):
		construction_visual.queue_free()
	selected_structure["construction_visual"] = null
	selected_structure["construction_label"] = null
	var node := selected_structure.get("node") as Node3D
	structures.erase(selected_structure)
	if is_instance_valid(node):
		node.queue_free()
	dismantle_confirm_id = -1
	_rebuild_navigation()
	_clear_selection()
	_refresh_hud()
	hud_status.text = FrontlineLocale.text_for("status.dismantle_complete") % [int(alloy_refund), int(energy_refund)]


func _clear_selection() -> void:
	dismantle_confirm_id = -1
	gather_target_mode = false
	attack_target_mode = false
	pending_mobile_group_save = false
	command_context_override_page = -1
	for actor in selected_units:
		var ring := actor["ring"] as MeshInstance3D
		if is_instance_valid(ring):
			ring.visible = false
		actor["selected"] = false
		_update_health_display(actor)
	selected_units.clear()
	selected_structure = {}
	_refresh_command_context()


func _refresh_building_preview() -> void:
	if not is_instance_valid(hud_structure_preview_root):
		return
	if selected_structure.is_empty():
		if is_instance_valid(_building_preview_model):
			_building_preview_model.queue_free()
		_building_preview_model = null
		_previewed_structure_id = -1
		return
	var selected_id := int(selected_structure.get("id", -1))
	if selected_id == _previewed_structure_id and is_instance_valid(_building_preview_model):
		return
	if is_instance_valid(_building_preview_model):
		_building_preview_model.queue_free()
		_building_preview_model = null
	var source_node := selected_structure.get("node") as Node3D
	if not is_instance_valid(source_node):
		return
	var preview_model := source_node.duplicate() as Node3D
	if preview_model == null:
		return
	preview_model.position = Vector3.ZERO
	preview_model.rotation = Vector3.ZERO
	preview_model.scale = Vector3.ONE
	preview_model.name = "SelectedFacilityModel"
	for label_node in preview_model.find_children("*", "Label3D", true, false):
		(label_node as Label3D).visible = false
	hud_structure_preview_root.add_child(preview_model)
	_building_preview_model = preview_model
	_previewed_structure_id = selected_id
	var kind := String(selected_structure.get("kind", ""))
	var framing := 12.0
	if kind in ["warehouse", "hangar"]:
		framing = 14.0
	elif kind == "command":
		framing = 13.0
	hud_structure_preview_camera.size = framing
	hud_structure_preview_camera.look_at(Vector3(0.0, 1.4, 0.0), Vector3.UP)
	hud_structure_preview.render_target_update_mode = SubViewport.UPDATE_ONCE


func _structure_info_copy(kind: String) -> String:
	var english := {
		"command": "Main headquarters for base management and construction access.",
		"workshop": "Industrial facility for production and routine maintenance.",
		"generator": "Provides power for the settlement and its facilities.",
		"extractor": "Collects Alloy from a discovered resource deposit.",
		"relay": "Connects regional sites to the operations network.",
		"bastion": "A fixed site-security and observation facility.",
		"research_lab": "Unlocks general upgrades and technical improvements.",
		"hangar": "An aviation-support building with its own service area.",
		"warehouse": "Expands the amount of resources that can be stored.",
		"trade_exchange": "Automatically sells a small amount of surplus Alloy for Credits while preserving a reserve."
	}
	var arabic := {
		"command": "المقر الرئيسي لإدارة القاعدة وإتاحة إنشاء المنشآت.",
		"workshop": "منشأة صناعية للإنتاج والصيانة الدورية.",
		"generator": "يوفّر الطاقة للقاعدة والمنشآت المرتبطة بها.",
		"extractor": "يجمع سبيكة Alloy من مكمن موارد مكتشف.",
		"relay": "يربط المواقع الإقليمية بشبكة العمليات.",
		"bastion": "منشأة ثابتة للمراقبة وحماية الموقع.",
		"research_lab": "يفتح التحسينات العامة والتطويرات التقنية.",
		"hangar": "منشأة دعم للطيران مع منطقة خدمات خاصة بها.",
		"warehouse": "يزيد كمية الموارد التي يمكن تخزينها.",
		"trade_exchange": "يبيع جزءاً صغيراً من فائض السبائك تلقائياً مقابل الرصيد، مع إبقاء احتياطي في المخزون."
	}
	return String(arabic.get(kind, "منشأة من شبكة FRONTLINE.")) if FrontlineLocale.current_language == "ar" else String(english.get(kind, "A FRONTLINE network facility."))


func _unit_display_name(kind: String) -> String:
	return FrontlineLocale.text_for("unit." + kind.to_lower())


func _structure_display_name(kind: String) -> String:
	return FrontlineLocale.text_for("structure." + kind.to_lower())


func _set_command_tab_for_unit(kind: String) -> void:
	if not is_instance_valid(command_tabs):
		return
	var tab_index := 4
	if kind == "surveyor":
		tab_index = 1
	elif kind == "engineer":
		tab_index = 0
	command_tabs.current_tab = tab_index


func _select_friendly_structure(building: Dictionary) -> void:
	_clear_selection()
	selected_structure = building
	var kind := String(building.get("kind", ""))
	var tab_index := 0
	if kind == "workshop":
		tab_index = 2
	elif kind == "hangar":
		tab_index = 3
	elif kind == "research_lab":
		tab_index = 5
	elif kind == "trade_exchange":
		tab_index = 8
	if is_instance_valid(command_tabs):
		command_tabs.current_tab = tab_index
	hud_status.text = FrontlineLocale.text_for("status.structure_selected") % _structure_display_name(kind)
	if training_mode and training_step == 11 and kind == "workshop" and int(building.get("id", -1)) == training_workshop_id:
		_set_tutorial_step(12)
	_refresh_hud()


func _select_unit(unit: Dictionary, additive: bool = false) -> void:
	if additive and selected_units.has(unit):
		selected_units.erase(unit)
		unit["selected"] = false
		var existing_ring := unit["ring"] as MeshInstance3D
		if is_instance_valid(existing_ring):
			existing_ring.visible = false
		_update_health_display(unit)
		_refresh_hud()
		return
	if not additive:
		_clear_selection()
	if not selected_units.has(unit):
		selected_units.append(unit)
	unit["selected"] = true
	var ring := unit["ring"] as MeshInstance3D
	ring.visible = true
	_update_health_display(unit)
	_set_command_tab_for_unit(String(unit["kind"]))
	if training_mode and training_step == 1 and String(unit.get("kind", "")) == "engineer":
		_set_tutorial_step(2)
	elif training_mode and training_step == 14 and int(unit.get("id", -1)) == training_target_unit_id:
		_set_tutorial_step(15)
	FrontlineAudio.play_selection()
	hud_status.text = FrontlineLocale.text_for("status.unit_selected") % _unit_display_name(String(unit["kind"]))
	_refresh_hud()


func _is_node_on_screen(node: Node3D) -> bool:
	if not is_instance_valid(node) or not node.visible or camera.is_position_behind(node.global_position):
		return false
	return get_viewport().get_visible_rect().has_point(camera.unproject_position(node.global_position))


func _select_units_of_type(kind: String, visible_only: bool = true) -> void:
	_clear_selection()
	for actor in units:
		if int(actor["team"]) != 1 or String(actor["kind"]) != kind:
			continue
		var node := actor.get("node") as Node3D
		if not is_instance_valid(node) or (visible_only and not _is_node_on_screen(node)):
			continue
		selected_units.append(actor)
		actor["selected"] = true
		var ring := actor["ring"] as MeshInstance3D
		ring.visible = true
		_update_health_display(actor)
	_refresh_hud()
	_set_command_tab_for_unit(kind)
	hud_status.text = FrontlineLocale.text_for("status.type_selected") % [selected_units.size(), _unit_display_name(kind)]


func _select_all_player_units() -> void:
	_clear_selection()
	for actor in units:
		if int(actor.get("team", -1)) != 1:
			continue
		var node := actor.get("node") as Node3D
		if not is_instance_valid(node):
			continue
		selected_units.append(actor)
		actor["selected"] = true
		var ring := actor["ring"] as MeshInstance3D
		ring.visible = true
		_update_health_display(actor)
	_refresh_hud()
	hud_status.text = FrontlineLocale.text_for("status.all_army_selected") % selected_units.size()


func _select_combat_units_on_screen() -> void:
	_clear_selection()
	for actor in units:
		if int(actor.get("team", -1)) != 1 or float(actor.get("damage", 0.0)) <= 0.0:
			continue
		var node := actor.get("node") as Node3D
		if not is_instance_valid(node) or not _is_node_on_screen(node):
			continue
		selected_units.append(actor)
		actor["selected"] = true
		var ring := actor["ring"] as MeshInstance3D
		ring.visible = true
		_update_health_display(actor)
	_refresh_hud()
	hud_status.text = FrontlineLocale.text_for("status.selected_count") % selected_units.size()


func _issue_return_to_base_order() -> void:
	if selected_units.is_empty():
		hud_status.text = FrontlineLocale.text_for("status.return_base_select")
		return
	var command_hub: Dictionary = {}
	for building in structures:
		if int(building.get("team", -1)) == 1 and String(building.get("kind", "")) == "command":
			command_hub = building
			break
	if command_hub.is_empty():
		hud_status.text = FrontlineLocale.text_for("status.return_base_missing")
		return
	var node := command_hub.get("node") as Node3D
	if not is_instance_valid(node):
		return
	_issue_move_order(node.position + Vector3(6.0, 0.0, 6.0))
	hud_status.text = FrontlineLocale.text_for("status.return_base") % selected_units.size()


func _cancel_current_command() -> void:
	placement_mode = ""
	rally_mode = false
	attack_move_mode = false
	attack_target_mode = false
	pending_mobile_group_save = false
	_clear_selection()
	hud_status.text = FrontlineLocale.text_for("status.command_cancelled")

func _assign_control_group(group_key: String) -> void:
	if not control_groups.has(group_key):
		return
	if selected_units.is_empty():
		hud_status.text = FrontlineLocale.text_for("status.group_need_units") % group_key
		return
	var saved: Array[Dictionary] = []
	for actor in selected_units:
		if int(actor["team"]) == 1 and units.has(actor):
			saved.append(actor)
	control_groups[group_key] = saved
	hud_status.text = FrontlineLocale.text_for("status.group_saved") % [group_key, saved.size()]
	_refresh_hud()


func _recall_control_group(group_key: String) -> void:
	if not control_groups.has(group_key):
		return
	var stored: Array = control_groups[group_key]
	_clear_selection()
	for actor in stored:
		if not actor is Dictionary or not units.has(actor):
			continue
		var node := actor.get("node") as Node3D
		if not is_instance_valid(node) or int(actor.get("team", -1)) != 1:
			continue
		selected_units.append(actor)
		actor["selected"] = true
		var ring := actor["ring"] as MeshInstance3D
		ring.visible = true
		_update_health_display(actor)
	if selected_units.is_empty():
		hud_status.text = FrontlineLocale.text_for("status.group_empty") % group_key
	else:
		hud_status.text = FrontlineLocale.text_for("status.group_recalled") % [group_key, selected_units.size()]
	_refresh_hud()




func _formation_offset(index: int, count: int, mode: String, forward: Vector3) -> Vector3:
	var direction := Vector3(forward.x, 0.0, forward.z).normalized()
	if direction.length_squared() < 0.001:
		direction = Vector3.FORWARD
	var lateral := Vector3(-direction.z, 0.0, direction.x)
	if mode == "LINE":
		return lateral * (float(index) - float(count - 1) * 0.5) * 2.1
	if mode == "COLUMN":
		return -direction * (float(index) - float(count - 1) * 0.5) * 2.2
	var row := int(floor((sqrt(float(8 * index + 1)) - 1.0) * 0.5))
	var first_index := row * (row + 1) / 2
	var column := index - first_index
	return lateral * (float(column) - float(row) * 0.5) * 2.0 - direction * float(row) * 2.0


func _show_order_marker(destination: Vector3, marker_text: String, tint: Color = Color(0.22, 0.88, 0.42)) -> void:
	FrontlineAudio.play_order_issued()
	var marker := Node3D.new()
	marker.name = "OrderMarker"
	marker.position = Vector3(destination.x, 0.0, destination.z)
	world_root.add_child(marker)
	var marker_material := _make_material(tint, 0.08, 0.30, tint * 0.72)
	_add_torus(marker, 0.92, 0.80, marker_material, Vector3(0.0, 0.12, 0.0))
	_add_cylinder(marker, 0.045, 0.72, marker_material, Vector3(0.0, 0.43, 0.0), 0.035)
	var label := Label3D.new()
	label.text = marker_text
	label.position = Vector3(0.0, 0.95, 0.0)
	label.font_size = 24
	label.pixel_size = 0.008
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.modulate = tint.lightened(0.18)
	marker.add_child(label)
	get_tree().create_timer(1.35).timeout.connect(marker.queue_free)


func _nearest_deposit_at_screen_point(screen_point: Vector2) -> int:
	var viewport_height := get_viewport().get_visible_rect().size.y
	var pixels_per_world := viewport_height / maxf(camera.size, 1.0)
	var hit_radius := clampf(pixels_per_world * 1.35, 24.0, 54.0)
	var nearest_index := -1
	var nearest_distance := hit_radius
	for index in range(deposit_stock.size()):
		var deposit_node := deposit_stock[index].get("node") as Node3D
		if not is_instance_valid(deposit_node) or not deposit_node.visible:
			continue
		var distance := _screen_hit_distance(deposit_node, screen_point, 1.1)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest_index = index
	return nearest_index


func _issue_move_order(point: Vector3) -> void:
	gather_target_mode = false
	var destination := Vector3(clampf(point.x, -MAP_LIMIT, MAP_LIMIT), 0.0, clampf(point.z, -MAP_LIMIT, MAP_LIMIT))
	var count := selected_units.size()
	var group_center := Vector3.ZERO
	for actor in selected_units:
		var actor_node := actor["node"] as Node3D
		if is_instance_valid(actor_node):
			group_center += actor_node.position
	group_center /= float(maxi(1, count))
	var forward := destination - group_center
	for i in range(count):
		var actor: Dictionary = selected_units[i]
		actor["target_unit_id"] = 0
		actor["target_structure_id"] = 0
		actor["repair_target_id"] = 0
		actor["concealed"] = false
		actor["gather_state"] = "idle"
		actor["gather_deposit_index"] = -1
		actor["hold_position"] = false
		actor["attack_move_enabled"] = false
		actor["order_mode"] = "move"
		var offset := _formation_offset(i, count, formation_mode, forward)
		var unit_goal := Vector3(clampf(destination.x + offset.x, -MAP_LIMIT, MAP_LIMIT), 0.0, clampf(destination.z + offset.z, -MAP_LIMIT, MAP_LIMIT))
		actor["goal"] = unit_goal
		actor["attack_move_goal"] = unit_goal
	placement_mode = ""
	rally_mode = false
	attack_move_mode = false
	_show_order_marker(destination, "MOVE", Color(0.22, 0.90, 0.40))
	if training_mode and training_step == 15:
		for actor in selected_units:
			if int(actor.get("id", -1)) == training_target_unit_id:
				_set_tutorial_step(16)
				break
	elif training_mode and training_step == 20:
		for site in sites:
			if String(site.get("name", "")) != training_target_site_name:
				continue
			var target_site_node := site.get("node") as Node3D
			if is_instance_valid(target_site_node) and destination.distance_to(target_site_node.position) <= 0.5:
				_set_tutorial_step(21)
				break
	hud_status.text = FrontlineLocale.text_for("status.moving") % [selected_units.size(), FrontlineLocale.text_for("formation." + formation_mode.to_lower())]
	_refresh_hud()


func _assign_attack_move_order(point: Vector3) -> void:
	gather_target_mode = false
	var destination := Vector3(clampf(point.x, -MAP_LIMIT, MAP_LIMIT), 0.0, clampf(point.z, -MAP_LIMIT, MAP_LIMIT))
	var count := selected_units.size()
	var group_center := Vector3.ZERO
	for actor in selected_units:
		var actor_node := actor["node"] as Node3D
		if is_instance_valid(actor_node):
			group_center += actor_node.position
	group_center /= float(maxi(1, count))
	var forward := destination - group_center
	var assigned := 0
	for i in range(count):
		var actor: Dictionary = selected_units[i]
		if float(actor.get("damage", 0.0)) <= 0.0:
			continue
		actor["target_unit_id"] = 0
		actor["target_structure_id"] = 0
		actor["repair_target_id"] = 0
		actor["hold_position"] = false
		actor["attack_move_enabled"] = true
		actor["order_mode"] = "attack_move"
		var offset := _formation_offset(i, count, formation_mode, forward)
		var unit_goal := Vector3(clampf(destination.x + offset.x, -MAP_LIMIT, MAP_LIMIT), 0.0, clampf(destination.z + offset.z, -MAP_LIMIT, MAP_LIMIT))
		actor["goal"] = unit_goal
		actor["attack_move_goal"] = unit_goal
		assigned += 1
	placement_mode = ""
	rally_mode = false
	attack_move_mode = false
	_show_order_marker(destination, "ADVANCE", Color(0.22, 0.90, 0.40))
	hud_status.text = FrontlineLocale.text_for("status.attack_move_assigned") % assigned
	_refresh_hud()


func _screen_to_ground(screen_point: Vector2) -> Vector3:
	var ray_origin := camera.project_ray_origin(screen_point)
	var ray_direction := camera.project_ray_normal(screen_point)
	if absf(ray_direction.y) < 0.001:
		return Vector3.ZERO
	var distance := -ray_origin.y / ray_direction.y
	if distance < 0.0:
		return Vector3.ZERO
	var point := ray_origin + ray_direction * distance
	return Vector3(clampf(point.x, -MAP_LIMIT, MAP_LIMIT), 0.0, clampf(point.z, -MAP_LIMIT, MAP_LIMIT))


func _screen_hit_distance(node: Node3D, screen_point: Vector2, height_offset: float = 0.0) -> float:
	if not is_instance_valid(node) or not node.visible:
		return INF
	var projected_position := node.global_position + Vector3(0.0, height_offset, 0.0)
	if camera.is_position_behind(projected_position):
		return INF
	return camera.unproject_position(projected_position).distance_to(screen_point)


func _handle_map_tap(screen_point: Vector2, command_click: bool = false, additive: bool = false, is_mobile: bool = false) -> void:
	if match_finished:
		return
	var point := _screen_to_ground(screen_point)
	if layout_edit_mode:
		_preview_structure_layout_at(point)
		return
	if rally_mode:
		player_rally_point = Vector3(point.x, 0.0, point.z)
		rally_marker.position = player_rally_point
		rally_mode = false
		hud_status.text = FrontlineLocale.text_for("status.rally_point_set")
		_refresh_hud()
		return
	if gather_target_mode:
		var gather_target := _nearest_deposit_at_screen_point(screen_point)
		if gather_target >= 0:
			_issue_gather_order(gather_target)
			return
		hud_status.text = FrontlineLocale.text_for("status.gather_choose_field")
		return
	if attack_move_mode:
		_assign_attack_move_order(point)
		return
	if placement_mode != "":
		if command_click and not is_mobile:
			placement_mode = ""
			hud_status.text = FrontlineLocale.text_for("status.place_cancelled")
			_refresh_hud()
		else:
			_place_structure(point)
		return

	var viewport_height := get_viewport().get_visible_rect().size.y
	var pixels_per_world := viewport_height / maxf(camera.size, 1.0)
	var unit_hit_radius := clampf(pixels_per_world * 1.85, 24.0, 48.0)
	var nearest_unit: Dictionary = {}
	var nearest_unit_distance := unit_hit_radius
	for actor in units:
		var node := actor.get("node") as Node3D
		if not is_instance_valid(node):
			continue
		if int(actor.get("team", -1)) == -1 and not node.visible:
			continue
		var screen_distance := _screen_hit_distance(node, screen_point, 1.0)
		if screen_distance < nearest_unit_distance:
			nearest_unit_distance = screen_distance
			nearest_unit = actor

	if not nearest_unit.is_empty():
		if int(nearest_unit["team"]) == 1:
			if attack_target_mode:
				hud_status.text = FrontlineLocale.text_for("status.mobile_attack_mode")
				return
			if command_click and not is_mobile:
				return
			var tapped_node := nearest_unit["node"] as Node3D
			var tapped_id := int(tapped_node.get_instance_id())
			var now := Time.get_ticks_msec()
			if not additive and tapped_id == last_tapped_unit_id and now - last_tapped_unit_time <= 460:
				_select_units_of_type(String(nearest_unit["kind"]), true)
				last_tapped_unit_id = 0
			else:
				_select_unit(nearest_unit, additive)
				last_tapped_unit_id = tapped_id
				last_tapped_unit_time = now
		elif not selected_units.is_empty() and (command_click or attack_target_mode) and not mobile_selection_mode:
			_issue_attack_order(nearest_unit)
			attack_target_mode = false
			_refresh_mobile_control_ui()
		elif not selected_units.is_empty():
			hud_status.text = FrontlineLocale.text_for("status.rival_contact")
		else:
			hud_status.text = FrontlineLocale.text_for("status.rival_hidden")
		return

	var structure_hit_radius := clampf(pixels_per_world * 2.45, 32.0, 62.0)
	var nearest_structure: Dictionary = {}
	var nearest_structure_distance := structure_hit_radius
	for building in structures:
		var node := building.get("node") as Node3D
		if not is_instance_valid(node):
			continue
		if int(building.get("team", -1)) == -1 and not node.visible:
			continue
		var screen_distance := _screen_hit_distance(node, screen_point, 1.6)
		if screen_distance < nearest_structure_distance:
			nearest_structure_distance = screen_distance
			nearest_structure = building
	if not nearest_structure.is_empty():
		if int(nearest_structure["team"]) == 1:
			if attack_target_mode:
				hud_status.text = FrontlineLocale.text_for("status.mobile_attack_mode")
				return
			if not selected_units.is_empty() and float(nearest_structure["hp"]) < float(nearest_structure["max_hp"]) and command_click:
				_issue_repair_order(nearest_structure)
			else:
				_select_friendly_structure(nearest_structure)
				hud_status.text = FrontlineLocale.text_for("status.structure_health") % [_structure_display_name(String(nearest_structure["kind"])), int(100.0 * float(nearest_structure["hp"]) / maxf(1.0, float(nearest_structure["max_hp"])))]
		elif not selected_units.is_empty() and (command_click or attack_target_mode) and not mobile_selection_mode:
			_issue_structure_attack(nearest_structure)
			attack_target_mode = false
			_refresh_mobile_control_ui()
		elif not selected_units.is_empty():
			hud_status.text = FrontlineLocale.text_for("status.rival_structure")
		else:
			hud_status.text = FrontlineLocale.text_for("status.rival_structure_select")
		return

	var deposit_hit := _nearest_deposit_at_screen_point(screen_point)
	if deposit_hit >= 0:
		var has_surveyor := false
		for actor in selected_units:
			if int(actor.get("team", 0)) == 1 and String(actor.get("kind", "")) == "surveyor":
				has_surveyor = true
				break
		if has_surveyor and (is_mobile or command_click) and not mobile_selection_mode and not attack_target_mode:
			_issue_gather_order(deposit_hit)
			return
		var remaining := int(float(deposit_stock[deposit_hit].get("amount", 0.0)))
		hud_status.text = FrontlineLocale.text_for("status.deposit_info") % remaining
		return

	var site_hit_radius := clampf(pixels_per_world * 2.35, 30.0, 58.0)
	for site in sites:
		var node := site["node"] as Node3D
		if _screen_hit_distance(node, screen_point, 1.7) <= site_hit_radius:
			if not selected_units.is_empty() and command_click and not mobile_selection_mode and not attack_target_mode:
				_issue_move_order(node.position)
				hud_status.text = FrontlineLocale.text_for("status.capture_route") % String(site["name"])
			else:
				hud_status.text = FrontlineLocale.text_for("status.site_summary") % [String(site["name"]), _owner_name(int(site["owner"]))]
			return

	if attack_target_mode:
		hud_status.text = FrontlineLocale.text_for("status.mobile_attack_mode")
		return
	# SELECT changes drag behaviour only. A single tap on open ground remains a MOVE order.
	if not selected_units.is_empty() and command_click:
		_issue_move_order(point)
	elif not additive:
		_clear_selection()
		hud_status.text = FrontlineLocale.text_for("status.no_selection_drag")
		_refresh_hud()

func _owner_name(owner: int) -> String:
	if owner == 1:
		return FrontlineLocale.text_for("site.player")
	if owner == -1:
		return FrontlineLocale.text_for("site.rival")
	return FrontlineLocale.text_for("site.neutral")


func _zoom_camera(direction: float) -> void:
	camera_zoom_target = clampf(camera_zoom_target + direction * 5.5, CAMERA_MIN_SIZE, CAMERA_MAX_SIZE)


func _update_camera_zoom(delta: float) -> void:
	if not is_instance_valid(camera):
		return
	camera_zoom_target = clampf(camera_zoom_target, CAMERA_MIN_SIZE, CAMERA_MAX_SIZE)
	camera.size = lerpf(camera.size, camera_zoom_target, 1.0 - exp(-8.0 * delta))


func _center_camera() -> void:
	_focus_camera_on(Vector3.ZERO, CAMERA_START_SIZE)


func _center_camera_on_base() -> void:
	for building in structures:
		if int(building.get("team", -1)) != 1 or String(building.get("kind", "")) != "command":
			continue
		var node := building.get("node") as Node3D
		if is_instance_valid(node):
			_focus_camera_on(node.global_position, camera_zoom_target)
			hud_status.text = FrontlineLocale.text_for("status.camera_base")
			return


func _center_camera_on_selection() -> void:
	var selected_positions: Array[Vector3] = []
	if not selected_structure.is_empty():
		var structure_node := selected_structure.get("node") as Node3D
		if is_instance_valid(structure_node):
			selected_positions.append(structure_node.global_position)
	else:
		for actor in selected_units:
			var unit_node := actor.get("node") as Node3D
			if is_instance_valid(unit_node):
				selected_positions.append(unit_node.global_position)

	if selected_positions.is_empty():
		_center_camera_on_base()
		return

	var focus := Vector3.ZERO
	for position in selected_positions:
		focus += position
	focus /= float(selected_positions.size())

	var spread := 0.0
	for position in selected_positions:
		var offset := Vector2(position.x - focus.x, position.z - focus.z)
		spread = maxf(spread, offset.length())
	var target_zoom := camera_zoom_target
	if selected_positions.size() > 1:
		target_zoom = clampf(maxf(target_zoom, spread * 2.8 + CAMERA_MIN_SIZE), CAMERA_MIN_SIZE, CAMERA_MAX_SIZE)
	_focus_camera_on(focus, target_zoom)
	if is_instance_valid(hud_status):
		hud_status.text = FrontlineLocale.text_for("status.camera_selection")


func _on_minimap_location_requested(world_position: Vector2) -> void:
	_focus_camera_on(Vector3(world_position.x, 0.0, world_position.y), camera_zoom_target)
	hud_status.text = FrontlineLocale.text_for("status.minimap_jump")


func _focus_camera_on(world_point: Vector3, zoom: float = -1.0) -> void:
	if not is_instance_valid(camera):
		return
	var focus := Vector3(clampf(world_point.x, -MAP_LIMIT, MAP_LIMIT), 0.0, clampf(world_point.z, -MAP_LIMIT, MAP_LIMIT))
	camera.global_position = focus + Vector3(0.0, 38.0, 32.0)
	camera.look_at(focus, Vector3.UP)
	if zoom > 0.0:
		camera_zoom_target = clampf(zoom, CAMERA_MIN_SIZE, CAMERA_MAX_SIZE)
	_clamp_camera_to_map()


func _clamp_camera_to_map() -> void:
	if not is_instance_valid(camera):
		return
	var viewport_size := get_viewport().get_visible_rect().size
	var aspect := viewport_size.x / maxf(1.0, viewport_size.y)
	var half_x := camera.size * aspect * 0.48
	var half_z := camera.size * 0.52
	var max_x := maxf(0.0, MAP_LIMIT - half_x)
	var max_z := maxf(0.0, MAP_LIMIT - half_z)
	var focus := _screen_to_ground(viewport_size * 0.5)
	var bounded_x := clampf(focus.x, -max_x, max_x)
	var bounded_z := clampf(focus.z, -max_z, max_z)
	camera.global_position += Vector3(bounded_x - focus.x, 0.0, bounded_z - focus.z)

func _pan_camera(screen_delta: Vector2) -> void:
	var right := camera.global_transform.basis.x
	var forward := -camera.global_transform.basis.z
	right.y = 0.0
	forward.y = 0.0
	right = right.normalized()
	forward = forward.normalized()
	camera.global_position += (-right * screen_delta.x + forward * screen_delta.y) * camera.size * 0.00155 * camera_speed_multiplier
	_clamp_camera_to_map()


func _update_camera_keyboard(delta: float) -> void:
	var direction := Vector3.ZERO
	if edge_scroll_enabled and not FrontlinePreferences.is_mobile_platform() and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
		var pointer := get_viewport().get_mouse_position()
		var viewport_size := get_viewport().get_visible_rect().size
		const EDGE := 18.0
		if pointer.x <= EDGE:
			direction.x -= 1.0
		elif pointer.x >= viewport_size.x - EDGE:
			direction.x += 1.0
		if pointer.y <= EDGE:
			direction.z -= 1.0
		elif pointer.y >= viewport_size.y - EDGE:
			direction.z += 1.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		direction.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		direction.x += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		direction.z -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		direction.z += 1.0
	if direction.length() > 0.0:
		camera.global_position += direction.normalized() * delta * camera.size * 0.72 * camera_speed_multiplier
		_clamp_camera_to_map()


func _select_units_in_rect(rect: Rect2, additive: bool = false) -> void:
	if not additive:
		_clear_selection()
	for actor in units:
		if int(actor["team"]) != 1:
			continue
		var node := actor["node"] as Node3D
		if not is_instance_valid(node):
			continue
		var screen_position := camera.unproject_position(node.global_position)
		if rect.has_point(screen_position) and not selected_units.has(actor):
			selected_units.append(actor)
			actor["selected"] = true
			var ring := actor["ring"] as MeshInstance3D
			ring.visible = true
			_update_health_display(actor)
	if selected_units.size() > 0:
		hud_status.text = FrontlineLocale.text_for("status.selected_count") % selected_units.size()
	else:
		hud_status.text = FrontlineLocale.text_for("status.no_units_in_box")
	_refresh_hud()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var key_event := event as InputEventKey
		if key_event.pressed and not key_event.echo and key_event.keycode == KEY_ESCAPE:
			if layout_edit_mode:
				_cancel_structure_layout_edit()
			else:
				_toggle_pause()
			get_viewport().set_input_as_handled()
			return
		if key_event.pressed and not key_event.echo:
			if key_event.keycode == KEY_Q:
				_select_combat_units_on_screen()
				get_viewport().set_input_as_handled()
				return
			if key_event.keycode == KEY_E and not selected_units.is_empty():
				_select_units_of_type(String(selected_units[0].get("kind", "")), true)
				get_viewport().set_input_as_handled()
				return
			if key_event.keycode == KEY_H:
				_center_camera_on_base()
				get_viewport().set_input_as_handled()
				return
			var group_key := ""
			if key_event.keycode == KEY_1:
				group_key = "1"
			elif key_event.keycode == KEY_2:
				group_key = "2"
			elif key_event.keycode == KEY_3:
				group_key = "3"
			elif key_event.keycode == KEY_4:
				group_key = "4"
			if group_key != "":
				if key_event.ctrl_pressed:
					_assign_control_group(group_key)
				else:
					_recall_control_group(group_key)
				get_viewport().set_input_as_handled()
				return
	if get_tree().paused:
		return
	if event is InputEventMouseButton:
		var mouse_event := event as InputEventMouseButton
		if mouse_event.button_index == MOUSE_BUTTON_LEFT:
			if mouse_event.pressed:
				left_dragging = true
				left_drag_moved = false
				left_drag_origin = mouse_event.position
			else:
				if left_dragging:
					if left_drag_moved:
						var left := minf(left_drag_origin.x, mouse_event.position.x)
						var top := minf(left_drag_origin.y, mouse_event.position.y)
						var rect := Rect2(left, top, absf(mouse_event.position.x - left_drag_origin.x), absf(mouse_event.position.y - left_drag_origin.y))
						_select_units_in_rect(rect, mouse_event.shift_pressed)
					else:
						_handle_map_tap(mouse_event.position, false, mouse_event.shift_pressed, false)
				left_dragging = false
				if is_instance_valid(selection_rect):
					selection_rect.visible = false
				get_viewport().set_input_as_handled()
		elif mouse_event.button_index == MOUSE_BUTTON_RIGHT:
			if mouse_event.pressed:
				right_dragging = true
				right_drag_moved = false
				right_drag_origin = mouse_event.position
			else:
				if right_dragging and not right_drag_moved:
					_handle_map_tap(mouse_event.position, true, false, false)
					get_viewport().set_input_as_handled()
				right_dragging = false
				right_drag_moved = false
		elif mouse_event.pressed and mouse_event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_zoom_camera(-1.0)
			get_viewport().set_input_as_handled()
		elif mouse_event.pressed and mouse_event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_zoom_camera(1.0)
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion:
		var motion := event as InputEventMouseMotion
		if left_dragging and left_drag_origin.distance_to(motion.position) > 9.0:
			left_drag_moved = true
			if is_instance_valid(selection_rect):
				var selection_box := Rect2(left_drag_origin, motion.position - left_drag_origin).abs()
				selection_rect.position = selection_box.position
				selection_rect.size = selection_box.size
				selection_rect.visible = true
		if right_dragging:
			if right_drag_origin.distance_to(motion.position) > 9.0:
				right_drag_moved = true
			if right_drag_moved:
				_pan_camera(motion.relative)
	elif event is InputEventScreenTouch:
		var touch_event := event as InputEventScreenTouch
		if touch_event.pressed:
			active_touch_positions[touch_event.index] = touch_event.position
			if active_touch_positions.size() == 1:
				touch_origin = touch_event.position
				touch_moved = false
				touch_started_at_msec = Time.get_ticks_msec()
				touch_long_press_ready = false
				touch_marquee_active = false
				multi_touch_active = false
			elif active_touch_positions.size() >= 2:
				multi_touch_active = true
				touch_long_press_ready = false
				touch_marquee_active = false
				if is_instance_valid(selection_rect):
					selection_rect.visible = false
				var points: Array = active_touch_positions.values()
				pinch_last_center = (points[0] + points[1]) * 0.5
				pinch_last_distance = points[0].distance_to(points[1])
			get_viewport().set_input_as_handled()
		else:
			var had_multitouch := multi_touch_active or active_touch_positions.size() > 1
			active_touch_positions.erase(touch_event.index)
			if not had_multitouch and not touch_event.canceled:
				if touch_marquee_active:
					var touch_rect := Rect2(touch_origin, touch_event.position - touch_origin).abs()
					_select_units_in_rect(touch_rect)
				elif not touch_moved:
					_handle_map_tap(touch_event.position, true, false, true)
			if active_touch_positions.size() == 1:
				var remaining: Vector2 = active_touch_positions.values()[0]
				touch_origin = remaining
				touch_moved = true
				touch_started_at_msec = 0
				touch_long_press_ready = false
				touch_marquee_active = false
				pinch_last_distance = 0.0
			elif active_touch_positions.is_empty():
				touch_moved = false
				touch_started_at_msec = 0
				touch_long_press_ready = false
				touch_marquee_active = false
				multi_touch_active = false
				pinch_last_distance = 0.0
			if is_instance_valid(selection_rect):
				selection_rect.visible = false
			get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag:
		var drag_event := event as InputEventScreenDrag
		if active_touch_positions.has(drag_event.index):
			active_touch_positions[drag_event.index] = drag_event.position
			if active_touch_positions.size() >= 2:
				multi_touch_active = true
				touch_long_press_ready = false
				var points: Array = active_touch_positions.values()
				var first_point: Vector2 = points[0]
				var second_point: Vector2 = points[1]
				var center: Vector2 = (first_point + second_point) * 0.5
				var distance: float = first_point.distance_to(second_point)
				if pinch_last_distance > 0.0:
					_pan_camera(center - pinch_last_center)
					camera_zoom_target = clampf(camera_zoom_target + (pinch_last_distance - distance) * 0.018, CAMERA_MIN_SIZE, CAMERA_MAX_SIZE)
				pinch_last_center = center
				pinch_last_distance = distance
			else:
				var drag_distance := touch_origin.distance_to(drag_event.position)
				if (mobile_selection_mode or touch_long_press_ready) and drag_distance > 10.0:
					touch_marquee_active = true
					touch_moved = true
					if is_instance_valid(selection_rect):
						var touch_box := Rect2(touch_origin, drag_event.position - touch_origin).abs()
						selection_rect.position = touch_box.position
						selection_rect.size = touch_box.size
						selection_rect.visible = true
				elif not touch_marquee_active:
					touch_moved = true
					_pan_camera(drag_event.relative)
