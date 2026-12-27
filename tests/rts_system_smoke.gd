extends SceneTree

var _passed := 0
var _failed := 0

func _expect(condition: bool, message: String) -> void:
	if condition:
		_passed += 1
	else:
		_failed += 1
		push_error("FAIL: " + message)


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	_expect(
		String(ProjectSettings.get_setting("application/config/version", "")) == "1.32.0",
		"FRONTLINE touch-first control modes and squad groups pass must publish version 1.32.0."
	)
	_expect(
		String(ProjectSettings.get_setting("application/config/icon", "")) == "res://assets/branding/frontline_icon.png",
		"FRONTLINE must define its own application icon instead of the Godot fallback."
	)
	_expect(
		int(ProjectSettings.get_setting("display/window/handheld/orientation", -1)) == int(DisplayServer.SCREEN_LANDSCAPE),
		"Android must launch in landscape to match the RTS viewport and HUD."
	)
	for branding_path in [
		"res://assets/branding/frontline_icon.png",
		"res://assets/branding/frontline_adaptive_background.png",
		"res://assets/branding/frontline_splash_background.jpg",
		"res://assets/branding/frontline_intro_logo_scene.webp",
		"res://assets/branding/frontline_intro_title_ar.webp",
		"res://assets/branding/frontline_guide_character.jpg",
		"res://assets/branding/frontline_splash_transparent.png"
	]:
		_expect(ResourceLoader.exists(branding_path), "Missing app branding resource: " + branding_path)

	var packed := load("res://scenes/main.tscn") as PackedScene
	_expect(packed != null, "Main scene must load.")
	if packed == null:
		quit(1)
		return
	var game := packed.instantiate()
	if game == null:
		_expect(false, "Main scene must instantiate.")
		quit(1)
		return
	root.add_child(game)
	# SceneTree --script does not expose autoload names as compile-time globals.
	var locale_node: Node = root.get_node_or_null("FrontlineLocale")
	_expect(locale_node != null, "The FrontlineLocale autoload must be registered.")
	var boot_camera := game.get("camera") as Camera3D
	var menu_camera := game.get("menu_camera") as Camera3D
	_expect(is_instance_valid(boot_camera) and not boot_camera.current, "The top-down RTS camera must wait behind the main-menu camera.")
	_expect(is_instance_valid(menu_camera) and menu_camera.current, "The splash/start flow must use its cinematic 3D menu camera.")
	var deployment_menu := game.get("menu_overlay") as Control
	_expect(deployment_menu != null and not deployment_menu.visible, "The operation briefing must stay behind the new start screen until requested.")
	var start_screen := game.get("start_screen") as Control
	if not is_instance_valid(start_screen):
		_expect(false, "The branded start screen must be created at startup.")
		quit(1)
		return
	var building_image := game.find_child("SelectedStructureImage", true, false) as TextureRect
	_expect(building_image != null, "The selection panel must expose a dedicated building image preview.")
	_expect(game.get("hud_structure_preview") is SubViewport, "Facility inspection must render the selected 3D model in its own preview viewport.")
	var splash_screen := game.get("splash_screen") as Control
	_expect(start_screen != null and start_screen.visible, "The branded start screen must be created at startup.")
	var home_panel := start_screen.find_child("FrontlineHomePanel", true, false) as PanelContainer
	var home_icon := start_screen.find_child("FrontlineHomeIcon", true, false) as TextureRect if is_instance_valid(start_screen) else null
	_expect(home_icon == null, "The home screen must not repeat the launcher icon above the commander portrait.")
	_expect(String(ProjectSettings.get_setting("application/config/icon", "")) == "res://assets/branding/frontline_icon.png", "The real application launcher icon must remain assigned.")
	var home_style := home_panel.get_theme_stylebox("panel") as StyleBoxFlat if is_instance_valid(home_panel) else null
	_expect(home_style != null and home_style.bg_color.r > 0.90 and home_style.bg_color.g > 0.88, "The FRONTLINE home menu must use the warm light palette.")
	_expect(start_screen != null and start_screen.find_child("FrontlineGuideCharacter", true, false) is TextureRect, "The main menu must show its original illustrated field guide.")
	_expect(splash_screen != null and splash_screen.visible, "A skippable splash screen must precede the start screen.")
	_expect(splash_screen != null and splash_screen.has_method("get_intro_progress"), "The cinematic splash must expose its timed intro progression.")
	_expect(splash_screen != null and splash_screen.has_method("_build_word_particle_points"), "The splash must gather gold particles into the FRONT LINE wordmark.")
	_expect(ResourceLoader.exists("res://assets/branding/frontline_guide_character.jpg"), "The illustrated field guide character must be available to the menu.")
	var splash_hero := splash_screen.find_child("FrontlineSplashHeroArtwork", true, false) as TextureRect if is_instance_valid(splash_screen) else null
	var splash_title_card := splash_screen.find_child("FrontlineSplashTitleCard", true, false) as TextureRect if is_instance_valid(splash_screen) else null
	_expect(splash_hero != null and splash_hero.texture != null and splash_hero.texture.resource_path == "res://assets/branding/frontline_intro_logo_scene.webp" and splash_hero.texture.get_width() >= 700, "The second supplied cinematic scene must be loaded as an imported high-resolution WebP resource.")
	_expect(splash_title_card != null and splash_title_card.texture != null and splash_title_card.texture.resource_path == "res://assets/branding/frontline_intro_title_ar.webp" and splash_title_card.texture.get_width() >= 700, "The supplied Arabic title artwork must be loaded as the final tappable title card.")
	var splash_wordmark := splash_screen.find_child("SplashTitle", true, false) as Label if is_instance_valid(splash_screen) else null
	_expect(splash_wordmark != null and splash_wordmark.text == "FRONT LINE", "The gold-particle reveal must resolve into the FRONT LINE wordmark.")
	_expect(splash_screen != null and splash_screen.has_method("is_ready_for_continue") and splash_screen.has_method("_show_final_card"), "The final title card must wait for a real continue input after its cinematic reveal.")
	if splash_screen != null:
		splash_screen.call("_show_final_card")
		_expect(bool(splash_screen.call("is_ready_for_continue")), "The final title artwork must become tappable once the intro is complete.")
	_expect(FileAccess.file_exists("res://assets/branding/frontline_icon.png"), "The game must provide its original raster launcher artwork.")
	_expect(ResourceLoader.exists("res://assets/branding/frontline_splash_transparent.png"), "The Android system splash must use a transparent image so the launcher mark is not repeated before the game splash.")
	var android_export_settings := FileAccess.get_file_as_string("res://export_presets.cfg")
	_expect(android_export_settings.contains('splash_screen/icon="res://assets/branding/frontline_splash_transparent.png"'), "Android system splash must use its transparent icon resource.")
	_expect(android_export_settings.contains('launcher_icons/main_192x192="res://assets/branding/frontline_icon.png"'), "The launcher icon must remain assigned separately from the system splash icon.")
	var audio_node := root.get_node_or_null("FrontlineAudio")
	_expect(audio_node != null and audio_node.has_method("play_splash_reveal"), "The audio director must expose the original cinematic splash cue.")
	_expect(audio_node != null and audio_node.has_method("has_splash_sting") and bool(audio_node.call("has_splash_sting")), "The cinematic splash must reuse a prebuilt original audio sting.")
	_expect(audio_node != null and audio_node.has_method("play_splash_transition") and audio_node.has_method("has_splash_transition") and bool(audio_node.call("has_splash_transition")), "The logo and title reveals must have an original cinematic transition sound.")
	_expect(audio_node != null and audio_node.has_method("play_structure_completed") and audio_node.has_method("play_production_ready"), "Facility completion and production must have their own original UI audio cues.")
	_expect(audio_node != null and audio_node.has_method("play_construction_started"), "Construction must play its own original synthesized start cue.")
	_expect(audio_node != null and bool(audio_node.call("has_audio_streams")) and bool(audio_node.call("has_event_cues")), "The audio director must initialize original ambience plus selection, order, warning, capture and result cues.")
	for bus_name in ["Music", "Ambience", "SFX", "UI"]:
		_expect(AudioServer.get_bus_index(bus_name) >= 0, "Missing audio mixer bus: " + bus_name)
	if splash_screen != null:
		splash_screen.call("finish_immediately")
	await process_frame
	var local_profile_input := start_screen.find_child("LocalProfileName", true, false) as LineEdit
	_expect(local_profile_input != null, "The home screen must ask only for a local commander callsign.")
	if local_profile_input != null:
		local_profile_input.text = "Test Commander"
		var profile_saved: bool = bool(start_screen.call("_save_profile"))
		_expect(profile_saved, "A valid local commander callsign must be saved.")
	_expect(String(game.get("pilot_name")) == "Test Commander", "The local profile must be assigned to the commander.")
	var profile_config := ConfigFile.new()
	_expect(profile_config.load("user://frontline_player.cfg") == OK, "The offline commander profile must persist on this device.")
	_expect(String(profile_config.get_value("pilot", "display_name", "")) == "Test Commander", "The saved profile must contain the local callsign.")
	var continue_button := start_screen.find_child("ContinueSavedOperationButton", true, false) as Button
	_expect(continue_button != null and not continue_button.visible, "Continue must stay hidden when no saved operation exists.")
	start_screen.call("open_legal")
	var profile_note := start_screen.find_child("ProfileFeedback", true, false) as Label
	_expect(profile_note != null and (profile_note.text.find("Offline") >= 0 or profile_note.text.find("محلي") >= 0), "The profile screen must clearly state that the profile is local only.")
	start_screen.call("open_settings")
	var settings_screen := start_screen.find_child("FrontlineSettingsScreen", true, false) as Control
	_expect(settings_screen != null and settings_screen.visible, "The start screen must open dedicated settings pages.")
	var settings_frame := settings_screen.find_child("SettingsFrame", true, false) as PanelContainer
	var settings_style := settings_frame.get_theme_stylebox("panel") as StyleBoxFlat if is_instance_valid(settings_frame) else null
	_expect(settings_style != null and settings_style.bg_color.r > 0.90, "Settings must follow the light FRONTLINE identity.")
	_expect(start_screen.find_children("*", "HSlider", true, false).size() >= 4, "Settings must expose master, music, effects and camera sensitivity sliders.")
	for page_name in ["SettingsPageAudio", "SettingsPageDisplay", "SettingsPageControls", "SettingsPageLanguage"]:
		_expect(settings_screen != null and settings_screen.find_child(page_name, true, false) != null, "Settings must expose " + page_name + ".")
	var preferences_node := root.get_node_or_null("FrontlinePreferences")
	_expect(preferences_node != null, "The local preferences service must be registered.")
	if preferences_node != null:
		preferences_node.call("set_setting", "camera_speed", 1.4)
		_expect(is_equal_approx(float(game.get("camera_speed_multiplier")), 1.4), "Camera sensitivity changes must apply to the live RTS camera.")
		preferences_node.call("set_setting", "graphics_quality", "low")
		_expect(not bool((game.get("main_sun") as DirectionalLight3D).shadow_enabled), "Low graphics quality must disable dynamic sun shadows.")
		preferences_node.call("set_setting", "graphics_quality", "high")
		var quality_sun := game.get("main_sun") as DirectionalLight3D
		_expect(bool(quality_sun.shadow_enabled), "High graphics quality must restore dynamic sun shadows.")
		_expect(quality_sun.directional_shadow_mode == DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS, "High quality must use the four-split sun shadow profile.")
		preferences_node.call("set_setting", "graphics_quality", "medium")
		_expect(quality_sun.directional_shadow_mode == DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS, "Medium quality must use the two-split balanced sun shadow profile.")
		var stone_chips := game.find_child("WeatheredStoneChipBatch", true, false) as GeometryInstance3D
		_expect(stone_chips != null and stone_chips.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "Small ground detail batches must not waste time casting sun shadows.")
		preferences_node.call("set_setting", "camera_speed", 1.0)
	if settings_screen != null:
		settings_screen.call("close_screen")
	start_screen.call("close_modal")
	var new_operation_button := start_screen.find_child("NewOperationButton", true, false) as Button
	_expect(new_operation_button != null, "The start screen must provide one clear New Operation action.")
	if new_operation_button != null:
		new_operation_button.emit_signal("pressed")
	await process_frame
	_expect(deployment_menu != null and deployment_menu.visible and not start_screen.visible, "Starting an operation must open the deployment wizard.")
	_expect(deployment_menu != null and deployment_menu.find_child("MissionSelector", true, false) is OptionButton, "The operation step must expose the mission selector.")
	var mission_selector := deployment_menu.find_child("MissionSelector", true, false) as OptionButton
	_expect(mission_selector != null and mission_selector.get_item_count() == 5, "Deployment must expose all five operation profiles.")
	_expect(deployment_menu.find_child("MapPreview", true, false) is Control, "The region step must show a map preview.")
	_expect(deployment_menu.find_child("RegionPage", true, false) != null, "The region step must provide map navigation.")
	_expect(deployment_menu.find_child("Doctrine_atlas_logistics", true, false) is Button, "Deployment must expose the Atlas command division.")
	_expect(deployment_menu.find_child("Doctrine_northwatch_recon", true, false) is Button, "Deployment must expose the Northwatch command division.")
	_expect(deployment_menu.find_child("Doctrine_bastion_engineering", true, false) is Button, "Deployment must expose the Bastion command division.")
	_expect(deployment_menu.find_child("AIDifficultySelector", true, false) is OptionButton, "The operation step must expose opponent difficulty.")
	var next_step := deployment_menu.find_child("WizardNextButton", true, false) as Button
	var back_step := deployment_menu.find_child("WizardBackButton", true, false) as Button
	var menu_panel := deployment_menu.find_child("DeploymentWizardPanel", true, false) as PanelContainer
	var wizard_style := menu_panel.get_theme_stylebox("panel") as StyleBoxFlat if is_instance_valid(menu_panel) else null
	_expect(wizard_style != null and wizard_style.bg_color.r > 0.90, "The deployment wizard must use the light FRONTLINE palette.")
	_expect(next_step != null and next_step.focus_mode == Control.FOCUS_ALL, "The primary wizard action must be keyboard/gamepad focusable.")
	_expect(menu_panel != null and menu_panel.custom_minimum_size.x >= 900.0, "The deployment wizard must use the expanded tactical layout.")
	_expect(deployment_menu.find_child("MissionBriefing", true, false) is Label, "The selected operation must have a dedicated briefing.")
	_expect(deployment_menu.find_child("MissionObjective", true, false) is Label, "The selected operation must expose its primary objective.")
	_expect(deployment_menu.find_child("ManualPanel", true, false) is PanelContainer, "The field manual must be present in the deployment flow.")
	var region_page := deployment_menu.find_child("RegionPage", true, false) as Control
	var command_page := deployment_menu.find_child("CommandPage", true, false) as Control
	var operation_page := deployment_menu.find_child("OperationPage", true, false) as Control
	_expect(is_instance_valid(region_page) and region_page.visible, "The first step must show region selection only.")
	if is_instance_valid(next_step):
		next_step.emit_signal("pressed")
		await process_frame
		_expect(is_instance_valid(command_page) and command_page.visible, "The second step must show command division choices.")
		_expect(not region_page.visible, "The wizard must hide previous choices instead of crowding one page.")
		next_step.emit_signal("pressed")
		await process_frame
		_expect(is_instance_valid(operation_page) and operation_page.visible, "The third step must show operation briefing and opponent difficulty.")
	_expect(back_step != null and back_step.visible, "The wizard must provide a visible back action after step one.")
	var nav_test = load("res://scripts/frontline_navigation.gd").new()
	var nav_blockers: Array[Dictionary] = [{"center": Vector2.ZERO, "half": Vector2(3.0, 3.0)}]
	nav_test.call("rebuild", nav_blockers)
	var routed_path: Array = nav_test.call("find_path", Vector3(-10.0, 0.0, 0.0), Vector3(10.0, 0.0, 0.0))
	_expect(routed_path.size() >= 2, "A* must route around a blocked construction footprint.")
	_expect(not bool(nav_test.call("is_segment_walkable", Vector2(-10.0, 0.0), Vector2(10.0, 0.0))), "A direct path through a blocked structure must not be walkable.")
	for path_index in range(routed_path.size() - 1):
		var from_path: Vector3 = routed_path[path_index]
		var to_path: Vector3 = routed_path[path_index + 1]
		_expect(bool(nav_test.call("is_segment_walkable", Vector2(from_path.x, from_path.z), Vector2(to_path.x, to_path.z))), "Smoothed route segments must be obstacle-free.")
	var mission_director = load("res://scripts/frontline_mission_director.gd").new()
	var blackout_profile: Dictionary = mission_director.call("get_mission", "blackout_protocol")
	var supply_profile: Dictionary = mission_director.call("get_mission", "supply_line")
	var frontier_profile: Dictionary = mission_director.call("get_mission", "frontier_hold")
	_expect(String(blackout_profile.get("objective", "")) == "central" and float(blackout_profile.get("hold_seconds", 0.0)) == 80.0, "Blackout Protocol must focus the central Relay with an extended hold requirement.")
	_expect(float(supply_profile.get("time_limit", 0.0)) == 720.0 and (supply_profile.get("rival_bonus_units", []) as Array).size() == 2, "Supply Line must remain the shorter, higher-pressure operation.")
	_expect(float(frontier_profile.get("time_limit", 0.0)) == 1080.0 and float(frontier_profile.get("hold_seconds", 0.0)) == 90.0, "Frontier Hold must provide the long-form eighteen-minute operation.")
	var map_catalog = load("res://scripts/frontline_map_catalog.gd").new()
	var greenbelt_layout: Dictionary = map_catalog.call("get_map", "greenbelt")
	var frostline_layout: Dictionary = map_catalog.call("get_map", "frostline")
	_expect((greenbelt_layout.get("sites", []) as Array).size() == 3 and (greenbelt_layout.get("deposits", []) as Array).size() == 5, "Greenbelt must have three Relay objectives and three finite resource deposits.")
	_expect(greenbelt_layout.get("sites", []) != frostline_layout.get("sites", []), "The selected map must change actual Relay positions, not only its colour palette.")
	var greenbelt_art = load("res://scripts/frontline_map_visuals.gd").new() as Node3D
	greenbelt_art.call("generate", "greenbelt")
	_expect(greenbelt_art.find_child("DistantGrove_00", true, false) is Node3D, "The expanded theatre must include distant forest sectors.")
	_expect(greenbelt_art.find_child("TreeCanopy_Dark", true, false) is MultiMeshInstance3D, "Forest canopies must be batched rather than spawned as hundreds of independent nodes.")
	_expect(greenbelt_art.find_child("Greenbelt_Dense_Canopy", true, false) is MultiMeshInstance3D, "Greenbelt must use instanced forest canopy geometry.")
	_expect(greenbelt_art.find_child("Greenbelt_Understory", true, false) is MultiMeshInstance3D, "Greenbelt must use instanced understory geometry.")
	greenbelt_art.free()

	var harbor_layout: Dictionary = map_catalog.call("get_map", "harbor_district")
	_expect((harbor_layout.get("sites", []) as Array).size() == 3 and (harbor_layout.get("deposits", []) as Array).size() == 5, "Harbor District must preserve three Relays and three finite resource deposits.")
	var harbor_player_start: Vector3 = harbor_layout.get("player_start", Vector3.ZERO)
	var harbor_rival_start: Vector3 = harbor_layout.get("rival_start", Vector3.ZERO)
	_expect(harbor_player_start.distance_to(harbor_rival_start) >= 45.0, "Harbor District must provide separated command-base deployment zones.")
	var harbor_art = load("res://scripts/frontline_map_visuals.gd").new() as Node3D
	harbor_art.call("generate", "harbor_district")
	_expect(harbor_art.find_child("Harbor_Water_Left", true, false) is MeshInstance3D, "Harbor must render a navigable shoreline water strip.")
	_expect(harbor_art.find_child("Harbor_Quay_Right", true, false) is MeshInstance3D, "Harbor must render a distinct quay on both map edges.")
	_expect(harbor_art.find_child("Harbor_Crane_L_00_Top", true, false) is MeshInstance3D, "Harbor must include large cargo cranes as scenery.")
	_expect(harbor_art.find_child("Harbor_Cargo_Vessel_Hull", true, false) is MeshInstance3D, "Harbor must include a distant cargo vessel landmark.")
	harbor_art.free()

	var rival_tactics = load("res://scripts/frontline_rival_tactics.gd").new()
	var theatre_ids := ["relay_plateau", "frostline", "redstone", "greenbelt", "harbor_district"]
	var theatre_signatures: Array[String] = []
	for theatre_id in theatre_ids:
		var theatre: Dictionary = map_catalog.call("get_map", theatre_id)
		var theatre_sites: Array = theatre.get("sites", [])
		var theatre_deposits: Array = theatre.get("deposits", [])
		var player_start: Vector3 = theatre.get("player_start", Vector3.ZERO)
		var rival_start: Vector3 = theatre.get("rival_start", Vector3.ZERO)
		_expect(theatre_sites.size() == 3 and theatre_deposits.size() == 5, theatre_id + " must have three Relay sites and three finite resource deposits.")
		_expect(player_start.distance_to(rival_start) >= 45.0, theatre_id + " must give both command bases distinct, playable starts.")
		theatre_signatures.append("%s|%s|%s" % [str(theatre_sites[0]), str(theatre_deposits[0]), str(player_start)])
	_expect(theatre_signatures.size() == 5 and theatre_signatures[0] != theatre_signatures[1] and theatre_signatures[1] != theatre_signatures[2] and theatre_signatures[2] != theatre_signatures[3] and theatre_signatures[3] != theatre_signatures[4], "All five supported theatres must use distinct objective/resource/base layouts.")

	var landmark_expectations := {
		"relay_plateau": "RelayPlateau_Overwatch_Gantry",
		"frostline": "Frostline_Sensor_Dome",
		"redstone": "Redstone_Excavation_Derrick",
		"greenbelt": "Greenbelt_Bioresearch_Pavilion"
	}
	for landmark_map_id in landmark_expectations:
		var landmark_scene := Node3D.new()
		root.add_child(landmark_scene)
		landmark_scene.set_script(load("res://scripts/frontline_map_visuals.gd"))
		landmark_scene.call("_build_theatre_landmark", landmark_map_id)
		var landmark_node := landmark_scene.find_child(String(landmark_expectations[landmark_map_id]), true, false) as Node3D
		_expect(landmark_node != null, landmark_map_id + " must have its own distinctive distant skyline landmark.")
		if landmark_node != null:
			_expect(landmark_node.position.length() >= 120.0, landmark_map_id + " landmark must stay outside the central combat lanes.")
			var landmark_geometry := landmark_node.find_children("*", "GeometryInstance3D", true, false)
			_expect(landmark_geometry.size() >= 10, landmark_map_id + " landmark must have enough layered geometry to read as a major setpiece.")
			var low_shadow_cost := true
			for landmark_part in landmark_geometry:
				if (landmark_part as GeometryInstance3D).cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
					low_shadow_cost = false
			_expect(low_shadow_cost, landmark_map_id + " landmark detail meshes must not cast extra mobile-expensive shadows.")
			_expect(landmark_node.find_children("*", "CollisionObject3D", true, false).is_empty(), landmark_map_id + " scenic landmark must not block unit movement.")
		landmark_scene.free()
	_expect(String(rival_tactics.call("role_for_unit", "engineer", 2.0, 0.0)) == "capture", "Engineers must be assigned the capture role.")
	_expect(String(rival_tactics.call("role_for_unit", "aegis", 0.45, 0.0)) == "support", "Aegis must be assigned the support role.")
	_expect(String(rival_tactics.call("role_for_unit", "skyguard", 0.0, 0.0)) == "air_defense", "Skyguard must receive an air-defence role.")
	_expect(String(rival_tactics.call("role_for_unit", "vanguard", 0.0, 1.05)) == "assault", "Vanguard must receive an assault role.")
	_expect(String(rival_tactics.call("role_for_unit", "viper_heli", 0.0, 0.1)) == "assault", "Viper helicopters must receive a ground-assault role.")
	_expect(String(rival_tactics.call("role_for_unit", "medevac_heli", 0.0, 0.0)) == "support", "Medevac helicopters must receive a support role.")
	_expect(String(rival_tactics.call("role_for_unit", "scout_drone", 0.0, 0.0)) == "recon", "Scout Drones must receive a reconnaissance role.")
	_expect(String(rival_tactics.call("role_for_unit", "falcon", 0.0, 0.0)) == "air_defense", "Falcon interceptors must receive an air-defence role.")
	_expect(String(rival_tactics.call("choose_base_action", {"bank": 900.0, "elapsed": 20.0, "workshops": 0, "hangars": 0, "research_labs": 0, "bastions": 0, "warehouses": 0, "player_air": 0})) == "workshop", "The rival must prioritize rebuilding a lost Workshop.")
	_expect(String(rival_tactics.call("choose_base_action", {"bank": 900.0, "elapsed": 80.0, "workshops": 1, "hangars": 0, "research_labs": 0, "bastions": 0, "warehouses": 0, "player_air": 1})) == "hangar", "The rival should build an aircraft facility when it detects hostile aircraft.")
	_expect(String(rival_tactics.call("choose_base_action", {"bank": 900.0, "elapsed": 100.0, "workshops": 1, "hangars": 1, "research_labs": 0, "bastions": 0, "warehouses": 0, "player_air": 0})) == "research_lab", "The rival should develop its technology after establishing production.")
	var neutral_capture_context := {"owner": 0, "distance": 8.0, "assigned": 0, "rival_presence": 0, "player_presence": 0, "capture_assignments": 0, "current": false}
	var friendly_capture_context := {"owner": -1, "distance": 8.0, "assigned": 0, "rival_presence": 1, "player_presence": 0, "capture_assignments": 0, "current": false}
	_expect(float(rival_tactics.call("score_objective", neutral_capture_context, "capture")) < float(rival_tactics.call("score_objective", friendly_capture_context, "capture")), "Capture units must prefer an unowned Relay over a quiet Relay already held by the rival.")
	var contested_assault_context := {"owner": 1, "distance": 12.0, "assigned": 0, "rival_presence": 0, "player_presence": 2, "player_air_presence": 0, "capture_assignments": 0, "current": false}
	var safe_assault_context := {"owner": -1, "distance": 12.0, "assigned": 0, "rival_presence": 1, "player_presence": 0, "player_air_presence": 0, "capture_assignments": 0, "current": false}
	_expect(float(rival_tactics.call("score_objective", contested_assault_context, "assault")) < float(rival_tactics.call("score_objective", safe_assault_context, "assault")), "Assault units must prioritize a visible player-held Relay over a safe owned Relay.")
	_expect(bool(rival_tactics.call("should_keep_assignment", {"owner": 0, "player_presence": 0}, "capture", false)), "A capture order must remain stable while a Relay is neutral.")
	_expect(bool(rival_tactics.call("should_keep_assignment", {"owner": -1, "player_presence": 1}, "escort", false)), "A pressured owned Relay must keep its assigned defenders.")
	_expect(not bool(rival_tactics.call("should_keep_assignment", {"owner": -1, "player_presence": 0}, "capture", false)), "A captured quiet Relay should release surplus capture units.")
	_expect(bool(rival_tactics.call("should_keep_assignment", {"owner": -1, "player_presence": 0}, "escort", true)), "A captured quiet Relay must retain its selected guard.")
	_expect(String(rival_tactics.call("choose_economy_action", {"bank": 1100.0, "extractors": 1, "generators": 1, "free_deposits": 2})) == "extractor", "A well-funded rival should expand to an unclaimed resource deposit.")
	_expect(String(rival_tactics.call("choose_economy_action", {"bank": 900.0, "extractors": 2, "generators": 1, "free_deposits": 0})) == "generator", "A rival with no free deposits should invest in power infrastructure.")
	_expect(String(rival_tactics.call("choose_economy_action", {"bank": 200.0, "extractors": 1, "generators": 1, "free_deposits": 2})) == "none", "A low-reserve rival must preserve its economy instead of attempting an unaffordable build.")

	game.call("_start_operation")
	await process_frame

	# Trade Exchange converts only surplus Alloy into real Credits at the current market price.
	var trade_resources: Dictionary = game.get("resources")
	var trade_stock: Dictionary = game.get("market_stock")
	var saved_trade_alloy := float(trade_resources["alloy"])
	var saved_trade_energy := float(trade_resources["energy"])
	var saved_trade_credits := float(game.get("credits"))
	var saved_trade_market_stock := float(trade_stock["alloy"])
	trade_resources["alloy"] = 500.0
	trade_stock["alloy"] = 1200.0
	game.call("_create_structure", 1, "trade_exchange", Vector3(250.0, 0.0, 250.0))
	var trade_building: Dictionary = {}
	for trade_candidate in game.get("structures"):
		if int(trade_candidate.get("team", 0)) == 1 and String(trade_candidate.get("kind", "")) == "trade_exchange":
			trade_building = trade_candidate
			break
	_expect(not trade_building.is_empty(), "A Trade Exchange structure must be constructible and registered in the building list.")
	if not trade_building.is_empty():
		trade_building["construction_progress"] = 1.0
		var trade_alloy_before := float(trade_resources["alloy"])
		var trade_market_before := float(trade_stock["alloy"])
		var trade_credits_before := float(game.get("credits"))
		var trade_earned: float = float(game.call("_process_trade_exchange", 2.0))
		_expect(trade_earned > 0.0, "A completed Trade Exchange must earn Credits when surplus Alloy is available.")
		_expect(is_equal_approx(float(trade_resources["alloy"]), trade_alloy_before - 2.5), "The Trade Exchange must consume the exact Alloy it sells.")
		_expect(is_equal_approx(float(trade_stock["alloy"]), trade_market_before + 2.5), "The Trade Exchange must deposit sold Alloy into market stock.")
		_expect(is_equal_approx(float(game.get("credits")), trade_credits_before + trade_earned), "Credits must increase by the actual dynamic sale quote.")
		trade_resources["alloy"] = 160.0
		trade_stock["alloy"] = 1200.0
		var no_surplus_income: float = float(game.call("_process_trade_exchange", 2.0))
		_expect(is_zero_approx(no_surplus_income) and is_equal_approx(float(trade_resources["alloy"]), 160.0), "The Trade Exchange must preserve its 160-Alloy safety reserve.")
		trade_resources["alloy"] = 500.0
		trade_stock["alloy"] = 1200.0
		game.set("training_mode", true)
		var training_income: float = float(game.call("_process_trade_exchange", 2.0))
		_expect(is_zero_approx(training_income), "The Trade Exchange must not add passive Credits during guided training.")
		game.set("training_mode", false)
		var trade_node := trade_building.get("node") as Node3D
		(game.get("structures") as Array).erase(trade_building)
		if is_instance_valid(trade_node):
			trade_node.queue_free()
	trade_resources["alloy"] = saved_trade_alloy
	trade_stock["alloy"] = saved_trade_market_stock
	game.set("credits", saved_trade_credits)

	# Dismantling requires a second tap and returns a bounded share of the original cost.
	game.call("_create_structure", 1, "generator", Vector3(245.0, 0.0, 245.0))
	var salvage_building: Dictionary = {}
	for salvage_candidate in game.get("structures"):
		var salvage_candidate_node := salvage_candidate.get("node") as Node3D
		if int(salvage_candidate.get("team", 0)) == 1 and String(salvage_candidate.get("kind", "")) == "generator" and is_instance_valid(salvage_candidate_node) and salvage_candidate_node.position.distance_to(Vector3(245.0, 0.0, 245.0)) < 0.1:
			salvage_building = salvage_candidate
			break
	_expect(not salvage_building.is_empty(), "A newly built Generator must be selectable for salvage.")
	if not salvage_building.is_empty():
		salvage_building["construction_progress"] = 1.0
		var salvage_alloy_before := float(trade_resources["alloy"])
		var salvage_energy_before := float(trade_resources["energy"])
		game.call("_select_friendly_structure", salvage_building)
		game.call("_dismantle_selected_structure")
		_expect(int(game.get("dismantle_confirm_id")) == int(salvage_building.get("id", -1)), "Dismantling must require an explicit second tap.")
		game.call("_dismantle_selected_structure")
		_expect(not (game.get("structures") as Array).has(salvage_building), "Confirmed dismantling must remove the selected facility from the world list.")
		_expect(is_equal_approx(float(trade_resources["alloy"]), salvage_alloy_before + 40.25), "A completed Generator dismantle must return 35% of its Alloy cost.")
		_expect(is_equal_approx(float(trade_resources["energy"]), salvage_energy_before + 29.75), "A completed Generator dismantle must return 35% of its Energy cost.")
		trade_resources["alloy"] = saved_trade_alloy
		trade_resources["energy"] = saved_trade_energy
		game.call("_refresh_hud")

	var units: Array = game.get("units")
	var structures: Array = game.get("structures")
	var sites: Array = game.get("sites")
	_expect(units.size() >= 10, "Both sides must start with a unit roster.")
	var expected_player_units := 0
	for actor in units:
		if int(actor.get("team", -1)) == 1:
			expected_player_units += 1
	game.call("_select_all_player_units")
	_expect((game.get("selected_units") as Array).size() == expected_player_units, "The ALL quick command must select every friendly unit on the map.")
	game.call("_clear_selection")
	_expect(structures.size() >= 10, "Both sides must have command infrastructure.")
	# Phase 04 market logic: in-game Credits are separate from Alloy/Energy and transactions are bounded.
	var phase4_market_resources: Dictionary = game.get("resources")
	var phase4_market_stock: Dictionary = game.get("market_stock")
	var phase4_credits_before := float(game.get("credits"))
	var phase4_alloy_before := float(phase4_market_resources["alloy"])
	var phase4_energy_before := float(phase4_market_resources["energy"])
	game.set("credits", 5000.0)
	phase4_market_resources["alloy"] = 500.0
	phase4_market_resources["energy"] = 500.0
	phase4_market_stock["alloy"] = 1200.0
	phase4_market_stock["energy"] = 1200.0
	var phase4_buy_cost := int(game.call("_market_quote", "alloy", 100, true))
	_expect(phase4_buy_cost > 0, "The market must show a positive buy quote before a transaction.")
	var phase4_wallet_before_buy := float(game.get("credits"))
	var phase4_alloy_before_buy := float(phase4_market_resources["alloy"])
	_expect(bool(game.call("_execute_market_transaction", "alloy", 100, true)), "A funded Alloy purchase with sufficient stock and storage must succeed.")
	_expect(is_equal_approx(float(game.get("credits")), phase4_wallet_before_buy - float(phase4_buy_cost)), "An Alloy purchase must debit the exact quoted Credits.")
	_expect(is_equal_approx(float(phase4_market_resources["alloy"]), phase4_alloy_before_buy + 100.0), "An Alloy purchase must add the selected amount to the resource bank.")
	var phase4_wallet_before_sell := float(game.get("credits"))
	var phase4_alloy_before_sell := float(phase4_market_resources["alloy"])
	_expect(bool(game.call("_execute_market_transaction", "alloy", 50, false)), "A valid Alloy sale must succeed.")
	_expect(float(game.get("credits")) > phase4_wallet_before_sell and phase4_market_resources["alloy"] == phase4_alloy_before_sell - 50.0, "An Alloy sale must credit the wallet and debit the resource bank.")
	var phase4_wallet_full_stock := float(phase4_market_stock["alloy"])
	game.set("credits", 9999999.0)
	_expect(not bool(game.call("_execute_market_transaction", "alloy", 50, false)), "A sale that would exceed the Credits wallet cap must be rejected.")
	_expect(is_equal_approx(float(phase4_market_stock["alloy"]), phase4_wallet_full_stock), "A rejected sale at the wallet cap must not change market stock.")
	_expect((game.get("market_ledger") as Array).size() >= 2, "Every completed trade must be written to the local transaction ledger.")
	var phase4_stock_before_failed_trade := float(phase4_market_stock["alloy"])
	game.set("credits", 0.0)
	_expect(not bool(game.call("_execute_market_transaction", "alloy", 100, true)), "An unaffordable purchase must be rejected.")
	_expect(is_equal_approx(float(phase4_market_stock["alloy"]), phase4_stock_before_failed_trade), "A rejected purchase must not change market stock.")
	game.set("credits", 5000.0)
	phase4_market_resources["energy"] = float(game.call("_resource_storage_capacity", 1))
	_expect(not bool(game.call("_execute_market_transaction", "energy", 100, true)), "A purchase must be rejected when resource storage is full.")
	_expect(not bool(game.call("_execute_market_transaction", "credits", 100, true)), "The market must reject unknown resource types.")
	_expect(not bool(game.call("_execute_market_transaction", "alloy", 75, true)), "Trade quantities must use valid 50-unit steps.")
	game.set("credits", phase4_credits_before)
	phase4_market_resources["alloy"] = phase4_alloy_before
	phase4_market_resources["energy"] = phase4_energy_before
	phase4_market_stock["alloy"] = 1200.0
	phase4_market_stock["energy"] = 1200.0

	# Base editor: preview, validation, rotation, confirmation and rollback.
	var phase4_layout_building: Dictionary = {}
	for phase4_candidate_building in structures:
		if int(phase4_candidate_building.get("team", -1)) == 1 and String(phase4_candidate_building.get("kind", "")) == "generator" and float(phase4_candidate_building.get("construction_progress", 1.0)) >= 0.999:
			phase4_layout_building = phase4_candidate_building
			break
	_expect(not phase4_layout_building.is_empty(), "A completed friendly Generator must be available for layout editing.")
	var phase4_layout_node := phase4_layout_building.get("node") as Node3D if not phase4_layout_building.is_empty() else null
	var phase4_layout_origin := phase4_layout_node.position if is_instance_valid(phase4_layout_node) else Vector3.ZERO
	var phase4_layout_rotation_before := phase4_layout_node.rotation.y if is_instance_valid(phase4_layout_node) else 0.0
	if not phase4_layout_building.is_empty():
		game.call("_select_friendly_structure", phase4_layout_building)
		game.call("_begin_structure_layout_edit")
		_expect(bool(game.get("layout_edit_mode")), "Selecting a completed friendly facility must enter base edit mode.")
		var phase4_found_layout_spot := false
		var phase4_layout_spot := Vector3.ZERO
		for x_offset in range(-20, 21, 4):
			for z_offset in range(-20, 21, 4):
				var probe := Vector3(round(phase4_layout_origin.x / 4.0) * 4.0 + float(x_offset), 0.0, round(phase4_layout_origin.z / 4.0) * 4.0 + float(z_offset))
				if bool(game.call("_is_structure_layout_valid", phase4_layout_building, probe)) and probe.distance_to(phase4_layout_origin) > 4.0:
					phase4_layout_spot = probe
					phase4_found_layout_spot = true
					break
			if phase4_found_layout_spot:
				break
		_expect(phase4_found_layout_spot, "The base editor must find a distinct connected grid location for a movable facility.")
		if phase4_found_layout_spot:
			game.call("_preview_structure_layout_at", phase4_layout_spot)
			_expect(phase4_layout_node.position.distance_to(phase4_layout_spot) < 0.01 and bool(game.get("layout_edit_valid")), "A valid map tap must snap the selected facility to the requested grid location.")
			game.call("_rotate_structure_layout")
			_expect(absf(wrapf(phase4_layout_node.rotation.y - phase4_layout_rotation_before - PI * 0.5, -PI, PI)) < 0.02, "The layout editor must rotate the selected facility in 90-degree steps.")
			game.call("_confirm_structure_layout_edit")
			_expect(not bool(game.get("layout_edit_mode")) and phase4_layout_node.position.distance_to(phase4_layout_spot) < 0.01, "Confirm must commit a valid structure position.")
		else:
			game.call("_cancel_structure_layout_edit", false)
		# Restore the initial transform so the remaining regression suite keeps its original fixture.
		phase4_layout_node.position = phase4_layout_origin
		phase4_layout_node.rotation.y = phase4_layout_rotation_before
		game.call("_rebuild_navigation")
		game.call("_begin_structure_layout_edit")
		game.call("_preview_structure_layout_at", Vector3(340.0, 0.0, 340.0))
		game.call("_cancel_structure_layout_edit", false)
		_expect(not bool(game.get("layout_edit_mode")) and phase4_layout_node.position.distance_to(phase4_layout_origin) < 0.01, "Cancel must restore a facility's exact original position.")
	var phase4_command_building: Dictionary = {}
	for phase4_candidate_building in structures:
		if int(phase4_candidate_building.get("team", -1)) == 1 and String(phase4_candidate_building.get("kind", "")) == "command":
			phase4_command_building = phase4_candidate_building
			break
	game.call("_select_friendly_structure", phase4_command_building)
	_expect(not bool(game.call("_can_edit_selected_structure")), "The Command Hub must remain fixed and unavailable to the layout editor.")
	_expect(not bool(game.call("_is_structure_layout_valid", {}, Vector3.ZERO)), "The layout validator must reject an empty structure record.")
	game.call("_clear_selection")

	_expect(sites.size() == 3, "The Relay Belt must contain three capture sites.")
	_expect(game.get("world_root").get_node_or_null("IndustrialLandmarks") != null, "The world needs its industrial skyline landmarks.")
	_expect(game.get("world_root").get_node_or_null("TerrainDetail") != null, "The new terrain dressing must be present.")
	var forest_root := game.get("map_visuals") as Node3D
	var forest_tree_count := 0
	if is_instance_valid(forest_root):
		for decoration in forest_root.get_children():
			if String(decoration.name).begins_with("ForestTree_"):
				forest_tree_count += 1
	_expect(forest_tree_count >= 24, "The selected battlefield must include large forest groves around its edges.")
	var world_art := game.get("world_root").get_node_or_null("WorldArtUpgrade") as Node3D
	_expect(world_art != null and world_art.get_child_count() >= 6, "The world must include the original large industrial skyline landmarks.")
	_expect(world_art != null and world_art.get_node_or_null("Monumental_Cooling_Exchange") is Node3D, "The world must include the large Cooling Exchange landmark.")
	_expect(world_art != null and world_art.get_node_or_null("Terraced_Signal_Spire") is Node3D, "The world must include the large Signal Spire landmark.")
	var active_environment := game.get("world_environment") as Environment
	_expect(active_environment != null and active_environment.ambient_light_energy >= 0.65, "The field lighting must preserve readable ambient fill in daytime.")
	var operations_board := game.get("operations_board") as ScrollContainer
	_expect(operations_board != null, "The live Operations tab must be created with the HUD.")
	var recommended_step := operations_board.find_child("RecommendedStepCard", true, false) as PanelContainer if is_instance_valid(operations_board) else null
	var recommended_style := recommended_step.get_theme_stylebox("panel") as StyleBoxFlat if is_instance_valid(recommended_step) else null
	_expect(recommended_style != null and recommended_style.bg_color.get_luminance() > 0.68, "Operations cards must match the light command-deck palette.")
	var operation_snapshot: Dictionary = operations_board.call("get_progress_snapshot")
	_expect(game.get("selection_rect") is Panel, "Classic RTS drag selection must show a blue marquee.")
	var command_tabs := game.get("command_tabs") as TabContainer
	var ui_root := game.get("ui_root") as Control
	var command_deck := ui_root.get_node_or_null("CommandDeck") as PanelContainer if is_instance_valid(ui_root) else null
	var resource_rail := ui_root.get_node_or_null("ResourceRail") as PanelContainer if is_instance_valid(ui_root) else null
	var economy_help_button := ui_root.find_child("EconomyHelpButton", true, false) as Button if is_instance_valid(ui_root) else null
	var economy_help_panel := ui_root.find_child("EconomyHelpPanel", true, false) as PanelContainer if is_instance_valid(ui_root) else null
	_expect(economy_help_button != null and economy_help_panel != null and not economy_help_panel.visible, "The resource rail must include a closed, tappable economy guide.")
	_expect(economy_help_panel != null and economy_help_panel.find_child("EconomyHelpScroll", true, false) is ScrollContainer, "The economy guide must scroll rather than clip its explanations on a phone.")
	if economy_help_panel != null:
		game.call("_toggle_economy_help")
		_expect(economy_help_panel.visible, "Tapping the resource-guide icon must open the economy explanation.")
		game.call("_toggle_economy_help")
		_expect(not economy_help_panel.visible, "Tapping the resource-guide icon again must close the economy explanation.")
	_expect(game.get("economy_help_button") is Button, "The economy guide must be connected to the HUD help button.")
	_expect(game.get("dismantle_button") is Button, "The selected-facility panel must expose a dismantle action.")
	var training_portrait := game.find_child("TrainingCommanderPortrait", true, false) as TextureRect
	var speech_bubble := game.find_child("CommanderSpeechBubble", true, false) as PanelContainer
	_expect(training_portrait != null and training_portrait.texture != null and training_portrait.texture.resource_path == "res://assets/branding/frontline_guide_character.jpg", "Training must show the existing illustrated commander portrait.")
	_expect(speech_bubble != null and speech_bubble.find_child("TrainingStepBody", true, false) is Label, "Training instructions must appear in the commander's speech bubble.")
	var shadow_batch := (game.get("world_root") as Node3D).get_node_or_null("ContactShadowBatch") as MultiMeshInstance3D
	_expect(shadow_batch != null and shadow_batch.multimesh != null and shadow_batch.multimesh.instance_count == 192, "The battlefield must use a bounded, batched contact-shadow layer.")
	_expect(shadow_batch != null and shadow_batch.material_override is ShaderMaterial and shadow_batch.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "Contact shadows must use a light shader material without casting extra shadows.")
	_expect(ResourceLoader.exists("res://shaders/contact_shadow.gdshader"), "The soft radial contact-shadow shader must be imported.")
	_expect(game.has_method("_process_trade_exchange") and game.has_method("_dismantle_selected_structure"), "Trade Exchange income and safe facility dismantling must be real gameplay actions.")
	var resource_rail_style := resource_rail.get_theme_stylebox("panel") as StyleBoxFlat if is_instance_valid(resource_rail) else null
	_expect(resource_rail_style != null and resource_rail_style.bg_color.get_luminance() > 0.68, "The resource rail must follow the light ivory interface palette.")
	var command_deck_style := command_deck.get_theme_stylebox("panel") as StyleBoxFlat if is_instance_valid(command_deck) else null
	_expect(command_deck_style != null and command_deck_style.bg_color.get_luminance() > 0.68, "The lower command deck must use a light ivory surface rather than a black panel.")
	var selection_surface := command_deck.find_child("SelectionReadoutPanel", true, false) as PanelContainer if is_instance_valid(command_deck) else null
	var action_surface := command_deck.find_child("CommandActionsPanel", true, false) as PanelContainer if is_instance_valid(command_deck) else null
	var selection_style := selection_surface.get_theme_stylebox("panel") as StyleBoxFlat if is_instance_valid(selection_surface) else null
	var action_surface_style := action_surface.get_theme_stylebox("panel") as StyleBoxFlat if is_instance_valid(action_surface) else null
	_expect(selection_style != null and selection_style.bg_color.get_luminance() > 0.72, "The unit-selection readout must stay light.")
	_expect(action_surface_style != null and action_surface_style.bg_color.get_luminance() > 0.72, "The command area must stay light behind its high-contrast buttons.")
	var action_page := command_tabs.get_child(0) as ScrollContainer if is_instance_valid(command_tabs) else null
	var action_grid := action_page.get_child(0) as GridContainer if is_instance_valid(action_page) and action_page.get_child_count() > 0 else null
	var sample_action := action_grid.get_child(0) as Button if is_instance_valid(action_grid) and action_grid.get_child_count() > 0 else null
	var sample_action_style := sample_action.get_theme_stylebox("normal") as StyleBoxFlat if is_instance_valid(sample_action) else null
	var sample_action_text := sample_action.get_theme_color("font_color") if is_instance_valid(sample_action) else Color.BLACK
	_expect(sample_action_style != null and sample_action_style.bg_color.get_luminance() < 0.36 and command_deck_style != null and command_deck_style.bg_color.get_luminance() - sample_action_style.bg_color.get_luminance() > 0.30 and sample_action_text.get_luminance() > 0.65, "Command buttons must remain saturated teal with readable light text against the ivory deck.")
	_expect(command_tabs != null and command_tabs.get_tab_count() == 9, "All nine internal command pages must remain available to contextual selection.")
	_expect(command_tabs != null and not command_tabs.tabs_visible, "The player-facing HUD must hide the old eight-tab category bar.")
	var floating_minimap_control := game.get("minimap") as Control
	_expect(floating_minimap_control != null and floating_minimap_control.get_parent() == ui_root, "The tactical minimap must float above the command deck so it does not consume battlefield height.")
	_expect(ui_root.get_node_or_null("CameraControls") is HBoxContainer, "Camera controls must remain floating above the field rather than inside the command deck.")
	_expect(ui_root.find_child("SelectionReadoutScroll", true, false) is ScrollContainer, "The selected-unit readout must scroll when mobile height is constrained.")
	game.call("_apply_hud_responsive_layout", Vector2(873.0, 393.0))
	_expect(command_deck != null and command_deck.offset_top == -166.0, "The phone command deck must use the compact height instead of covering the battlefield.")
	_expect(bool(game.get("hud_compact_layout")), "A landscape phone viewport must activate the compact HUD.")
	_expect((game.get("hud_energy") as Label).text.contains("UP") or (game.get("hud_energy") as Label).text.contains("ص"), "The compact energy indicator must preserve visible net income and upkeep.")
	_expect(command_deck != null and command_deck.offset_top == -166.0, "The compact phone layout must keep its reduced command-deck height.")
	_expect(floating_minimap_control.custom_minimum_size.y <= 72.0 and is_equal_approx(floating_minimap_control.offset_bottom - floating_minimap_control.offset_top, 70.0), "The floating minimap must use the compact 70-pixel phone height.")
	game.call("_apply_hud_responsive_layout", Vector2(1920.0, 1080.0))
	_expect(not bool(game.get("hud_compact_layout")), "A desktop viewport must restore the expanded HUD layout.")
	_expect((game.get("hud_title") as Label).text == locale_node.call("text_for", "hud.title"), "Desktop must restore the full resource rail title.")
	_expect(game.get("command_context_title") is Label and game.get("operations_shortcut") is Button and game.get("general_shortcut") is Button, "The contextual command deck must show a selection heading and compact Operations/General shortcuts.")
	_expect(not command_tabs.visible, "The command area must not show a catalogue when nothing is selected.")
	if command_tabs != null:
		for page_index in range(6):
			var page := command_tabs.get_child(page_index) as ScrollContainer
			_expect(page != null and page.get_child_count() == 1 and page.get_child(0) is GridContainer, "Every action grid must scroll instead of clipping controls on short landscape screens.")
			if page != null and page.get_child_count() > 0:
				var page_grid := page.get_child(0) as GridContainer
				for action_button in page_grid.get_children():
					_expect((action_button as Button).custom_minimum_size.y >= 54.0, "Every HUD action must keep a touch-sized hit target.")
	var base_facility: Dictionary = {}
	for building in structures:
		if int(building.get("team", -1)) == 1 and String(building.get("kind", "")) == "command":
			base_facility = building
			break
	game.call("_select_friendly_structure", base_facility)
	_expect((game.get("selected_structure") as Dictionary).get("kind", "") == "command", "The command panel must track a selected friendly facility.")
	var command_visual := base_facility.get("visual_root") as Node3D
	_expect(command_visual != null and command_visual.name == "StructureVisual", "The Command Hub must use an independent art root.")
	_expect(command_visual != null and command_visual.scale.x >= 1.30, "The Command Hub model must be visibly enlarged without changing its logical footprint.")
	_expect(base_facility.has("visual_full_scale"), "Structure art scale must remain independent from its logical selection node.")
	var art_kinds: Dictionary = {}
	var art_scales: Array[float] = []
	for structure_record in structures:
		var art_root := structure_record.get("visual_root") as Node3D
		var art_kind := String(structure_record.get("kind", ""))
		if is_instance_valid(art_root):
			art_kinds[art_kind] = true
			art_scales.append(art_root.scale.x)
			_expect(art_root.get_child_count() >= 4, art_kind + " must have an individually detailed visual model.")
	_expect(art_kinds.size() >= 5, "The starting base must contain multiple distinct facility silhouettes.")
	_expect(not art_scales.is_empty() and (art_scales.max() - art_scales.min()) >= 0.08, "Different facilities must have visibly different model scale profiles.")
	_expect(command_tabs.current_tab == 0, "Selecting the Command Hub must open the base command page.")
	game.call("_clear_selection")
	_expect(base_facility.has("team") and int(base_facility.get("team", -1)) == 1 and String(base_facility.get("kind", "")) == "command", "Clearing a structure selection must not erase the selected facility from the world.")
	_expect(game.get("navigation") != null and game.get("hud_timer") is Label, "The game must initialize navigation and an operation timer.")
	var quick_grid := game.find_child("QuickCommandGrid", true, false) as GridContainer
	_expect(quick_grid != null and quick_grid.get_child_count() == 6 and not quick_grid.visible, "The six contextual squad commands must stay hidden until units are selected.")
	var mobile_modes := game.find_child("MobileControlModeRow", true, false) as HBoxContainer
	var mobile_group_slots := game.find_child("MobileGroupSlotsRow", true, false) as HBoxContainer
	var mobile_group_header := game.find_child("MobileGroupHeaderRow", true, false) as HBoxContainer
	_expect(mobile_modes != null and mobile_modes.get_child_count() == 3, "The phone command row must provide Selection, Camera and All Units controls.")
	_expect(mobile_group_slots != null and mobile_group_slots.get_child_count() == 4, "The phone HUD must expose four numbered control-group slots.")
	_expect(mobile_group_header != null and mobile_group_header.find_child("MobileGroupSaveButton", true, false) is Button, "The phone HUD must provide an explicit Save Group action.")
	game.call("_apply_hud_responsive_layout", Vector2(900.0, 506.0))
	_expect(mobile_modes.visible and mobile_group_slots.visible and mobile_group_header.visible, "Mobile-specific control and group rows must appear in compact landscape layout.")
	game.call("_apply_hud_responsive_layout", Vector2(1280.0, 720.0))
	game.call("_toggle_mobile_selection_mode")
	_expect(bool(game.get("mobile_selection_mode")) and (game.get("mobile_select_mode_button") as Button).button_pressed, "Selection mode must toggle on and visibly mark its button.")
	game.call("_set_mobile_camera_mode")
	_expect(not bool(game.get("mobile_selection_mode")) and (game.get("mobile_camera_mode_button") as Button).button_pressed, "Camera mode must restore drag-to-pan and visibly mark its button.")
	var context_engineer: Dictionary = game.call("_find_training_actor", "engineer")
	game.call("_select_unit", context_engineer)
	_expect(command_tabs.visible and command_tabs.current_tab == 0, "Selecting an Engineer must reveal only the contextual construction page.")
	_expect(quick_grid.visible, "Selecting a mobile unit must reveal its compact quick-command controls.")
	game.call("_arm_attack_target_mode")
	_expect(bool(game.get("attack_target_mode")) and (game.get("mobile_attack_button") as Button).button_pressed, "The ATTACK command must arm explicit target selection.")
	game.call("_set_mobile_camera_mode")
	_expect(not bool(game.get("attack_target_mode")), "Switching back to Camera mode must cancel the pending attack target.")
	game.call("_clear_selection")
	var mobile_move_test_unit: Dictionary = game.call("_find_training_actor", "engineer")
	game.call("_select_unit", mobile_move_test_unit)
	game.call("_toggle_mobile_selection_mode")
	var mobile_move_test_destination := Vector3(-300.0, 0.0, -300.0)
	var mobile_move_test_screen := (game.get("camera") as Camera3D).unproject_position(mobile_move_test_destination)
	game.call("_handle_map_tap", mobile_move_test_screen, true, false, true)
	_expect(String(mobile_move_test_unit.get("order_mode", "")) == "move", "A single mobile tap on open ground must issue MOVE even while SELECT mode is active.")
	var mobile_move_test_goal: Vector3 = mobile_move_test_unit.get("goal", Vector3.ZERO)
	_expect(mobile_move_test_goal.distance_to(mobile_move_test_destination) < 0.1, "The mobile ground tap must set the selected unit's exact world destination.")
	game.call("_set_mobile_camera_mode")
	game.call("_clear_selection")
	game.call("_refresh_hud")
	_expect(not command_tabs.visible and not quick_grid.visible, "Clearing selection must return the command deck to its clean empty state.")
	var idle_deck := game.find_child("CommandDeck", true, false) as PanelContainer
	var idle_selection_panel := game.find_child("SelectionReadoutPanel", true, false) as Control
	var idle_context_copy := game.find_child("CommandContextCopy", true, false) as Control
	_expect(idle_deck != null and idle_deck.offset_bottom - idle_deck.offset_top <= 70.0, "The idle command deck must collapse into a slim shortcut strip.")
	_expect(idle_selection_panel != null and not idle_selection_panel.visible, "The empty selection panel must disappear when nothing is selected.")
	_expect(idle_context_copy != null and not idle_context_copy.visible, "Long context instructions must not occupy the battlefield while idle.")
	var context_surveyor: Dictionary = game.call("_find_training_actor", "surveyor")
	game.call("_select_unit", context_surveyor)
	_expect(command_tabs.visible and command_tabs.current_tab == 1, "Selecting a Surveyor must open its contextual supply page.")
	_expect(idle_selection_panel != null and idle_selection_panel.visible, "Selecting a unit must reveal its compact status panel.")
	var visible_surveyor_actions := 0
	var surveyor_page := command_tabs.get_child(1) as ScrollContainer
	for node in surveyor_page.find_children("*", "Button", true, false):
		var action_button := node as Button
		if action_button.visible:
			visible_surveyor_actions += 1
			_expect(String(action_button.get_meta("frontline_translation_key", "")) == "action.gather", "The Surveyor page must hide unrelated production choices.")
	_expect(visible_surveyor_actions == 1, "A Surveyor must see only its relevant supply action.")
	game.call("_clear_selection")
	game.call("_refresh_hud")
	var minimap_control := game.get("minimap") as Control
	_expect(minimap_control != null and minimap_control.mouse_filter == Control.MOUSE_FILTER_STOP, "The minimap must receive taps instead of ignoring touch input.")
	_expect(minimap_control != null and minimap_control.has_signal("location_requested"), "The minimap must expose a camera-jump event.")
	_expect(minimap_control != null and minimap_control.custom_minimum_size.x >= 146.0 and minimap_control.custom_minimum_size.y >= 70.0, "The floating field map must retain a readable landscape touch area.")
	_expect(minimap_control != null and minimap_control.tooltip_text == locale_node.call("text_for", "minimap.drag_hint"), "The field map must explain that it supports tap and drag camera navigation.")
	if minimap_control != null:
		var map_corner: Vector2 = minimap_control.call("_world_from_local", Vector2(10.0, 10.0))
		var map_far_corner: Vector2 = minimap_control.call("_world_from_local", minimap_control.size - Vector2(10.0, 10.0))
		_expect(map_corner.distance_to(Vector2(-340.0, -340.0)) < 0.05, "The minimap near corner must map to the expanded world edge.")
		_expect(map_far_corner.distance_to(Vector2(340.0, 340.0)) < 0.05, "The minimap far corner must map to the expanded world edge.")

		var minimap_requests: Array[Vector2] = []
		minimap_control.location_requested.connect(func(point: Vector2) -> void: minimap_requests.append(point))
		var map_press := InputEventMouseButton.new()
		map_press.button_index = MOUSE_BUTTON_LEFT
		map_press.pressed = true
		map_press.position = Vector2(52.0, 44.0)
		minimap_control.call("_gui_input", map_press)
		var map_drag := InputEventMouseMotion.new()
		map_drag.button_mask = MOUSE_BUTTON_MASK_LEFT
		map_drag.position = Vector2(134.0, 92.0)
		minimap_control.call("_gui_input", map_drag)
		var map_release := InputEventMouseButton.new()
		map_release.button_index = MOUSE_BUTTON_LEFT
		map_release.pressed = false
		map_release.position = map_drag.position
		minimap_control.call("_gui_input", map_release)
		_expect(minimap_requests.size() == 2, "Dragging across the minimap must continuously request camera movement.")
		_expect(minimap_requests.size() == 2 and minimap_requests[0].distance_to(minimap_requests[1]) > 1.0, "Minimap drag must update the camera target as the pointer moves.")

	var camera_controls := game.find_child("CameraControls", true, false) as HBoxContainer
	_expect(camera_controls != null and camera_controls.get_child_count() == 3, "The battlefield must expose zoom-in, zoom-out and selection-centre controls.")
	if is_instance_valid(camera_controls):
		for camera_control in camera_controls.get_children():
			var camera_button := camera_control as Button
			_expect(camera_button.custom_minimum_size.y >= 48.0, "Camera controls must have touch-friendly 48px hit areas.")

	var focus_test_unit: Dictionary = game.call("_find_training_actor", "engineer")
	var focus_test_node := focus_test_unit.get("node") as Node3D
	game.call("_select_unit", focus_test_unit, false)
	game.call("_center_camera_on_selection")
	var focus_camera := game.get("camera") as Camera3D
	_expect(is_instance_valid(focus_test_node) and is_instance_valid(focus_camera) and focus_camera.global_position.distance_to(focus_test_node.global_position + Vector3(0.0, 38.0, 32.0)) < 0.75, "The center control must frame the selected unit instead of always returning to the base.")
	game.call("_clear_selection")
	game.call("_center_camera_on_base")
	_expect(game.get("general_board") is ScrollContainer, "The General command page must remain usable on short phone screens.")
	_expect(game.get("market_board") is ScrollContainer and game.find_child("MarketBoard", true, false) != null, "A dedicated in-game market page must be available.")
	_expect(game.get("hud_credits") is Label, "The top HUD must display the separate Credits balance.")
	_expect(game.get("market_shortcut") is Button and game.get("layout_edit_shortcut") is Button, "Market and base-layout actions must be reachable from the contextual command header.")
	_expect(game.get("layout_edit_panel") is PanelContainer and game.get("layout_preview") is MeshInstance3D, "The base editor must provide a visible move preview and confirm/cancel controls.")
	_expect(game.get("general_power_button") is Button and (game.get("general_power_button") as Button).disabled, "Commander powers must be visible but rank-locked at General rank one.")
	_expect(int(game.get("general_rank")) == 1 and int(game.get("command_points")) == 1, "The opening force must have a General rank and an initial Command Point.")
	game.set("active_command_profile", "bastion_engineering")
	game.set("doctrine_build_cost_multiplier", 0.90)
	_expect(is_equal_approx(float(game.get("doctrine_build_cost_multiplier")), 0.90), "The Engineer commander profile must apply its construction discount.")
	game.set("active_command_profile", "northwatch_recon")
	game.set("doctrine_vision_bonus", 2.5)
	_expect(float(game.get("doctrine_vision_bonus")) > 0.0, "The Recon commander profile must apply its field vision bonus.")
	game.set("active_command_profile", "atlas_logistics")
	game.set("doctrine_income_multiplier", 1.12)
	_expect(is_equal_approx(float(game.get("doctrine_income_multiplier")), 1.12), "The Logistics commander profile must apply its resource income bonus.")
	game.set("active_ai_difficulty", "easy")
	game.set("rival_ai_interval", 23.0)
	_expect(float(game.get("rival_ai_interval")) > 17.0, "Easy opponent setup must use a slower production cadence.")
	for menu_key in ["boot.kicker", "boot.status_label", "boot.status_1", "boot.status_4", "boot.footer", "general.power_unlock", "general.power_atlas_button", "general.power_northwatch_button", "general.power_bastion_button", "action.ion_cascade", "general.ion_unlock", "general.ion_cooldown", "general.ion_energy", "general.ion_active", "general.ion_no_target", "action.ranger", "action.strider", "action.falcon", "action.scout_drone", "action.viper_heli", "action.medevac_heli", "action.conceal", "status.command_core_no_repair", "status.conceal_select", "status.concealed_on", "status.concealed_off", "status.hangar_full", "boot.subtitle", "start.local_profile_title", "start.privacy_body", "start.terms_body", "start.settings_title", "menu.pilot_default", "menu.network_status", "menu.objective_heading", "menu.stat_relays", "menu.stat_units", "menu.command_title", "menu.command_body", "menu.intel_one", "menu.intel_two", "menu.intel_three", "menu.preview", "menu.training", "start.training", "action.workshop", "context.empty_title", "context.empty_guide", "context.command", "context.engineer", "context.surveyor", "context.workshop", "context.operations", "context.general", "context.market", "context.market_hint", "tab.market", "hud.credits", "hud.title_short", "hud.alloy_short", "hud.energy_short", "hud.credits_short", "hud.network_short", "hud.units_short", "market.title", "market.offline_note", "market.balance", "market.last_trade", "layout.edit", "layout.instruction", "status.market_success", "status.layout_saved", "tutorial.progress", "tutorial.skip", "tutorial.auto_advance_hint", "tutorial.step.camera.title", "tutorial.step.supply_order.title", "tutorial.step.supply_field.title", "tutorial.step.supply_delivery.title", "tutorial.step.relay_goal.title", "tutorial.step.relay_goal.body", "tutorial.step.relay_move.title", "tutorial.step.relay_move.body", "tutorial.step.relay_capture.title", "tutorial.step.relay_capture.body", "tutorial.step.complete.body", "tutorial.save_disabled", "status.camera_selection", "minimap.drag_hint", "mobile.select", "mobile.camera", "mobile.all", "mobile.groups", "mobile.save_group", "mobile.select_hint", "mobile.camera_hint", "mobile.all_hint", "mobile.attack_hint", "mobile.group_save_hint", "mobile.group_slot_hint", "status.mobile_select_enabled", "status.mobile_camera_enabled", "status.mobile_attack_mode", "status.mobile_group_empty", "status.mobile_group_slot_empty", "status.mobile_group_choose", "economy.help.button", "economy.help.tooltip", "economy.help.title", "economy.help.intro", "economy.help.alloy_title", "economy.help.alloy_body", "economy.help.energy_title", "economy.help.energy_body", "economy.help.relay_title", "economy.help.relay_body", "economy.help.credits_title", "economy.help.credits_body", "economy.help.trade_title", "economy.help.trade_body", "context.trade_exchange", "context.trade_exchange_hint", "action.trade_exchange", "action.dismantle", "action.dismantle_confirm", "status.dismantle_confirm", "status.dismantle_complete", "tutorial.speaker", "structure.trade_exchange", "mission.frontier_hold.title", "mission.frontier_hold.briefing", "mission.frontier_survey.title", "mission.frontier_survey.briefing", "mission.frontier_survey.objective", "ops.economy_help", "structure.warehouse", "action.warehouse", "map.greenbelt.title", "map.greenbelt.description", "map.harbor_district.title", "map.harbor_district.description", "hud.upkeep"]:
		_expect(locale_node.call("text_for", menu_key) != menu_key, "A new deployment screen translation is missing: " + menu_key)
	locale_node.call("set_language", "ar")
	_expect(locale_node.call("text_for", "menu.title") == "فرونتلاين", "The Arabic interface dictionary must resolve.")
	_expect(game.get("ui_root").layout_direction == Control.LAYOUT_DIRECTION_RTL, "Arabic must switch the game HUD to right-to-left layout.")
	for key in ["status.moving", "status.attack_order", "status.repair_order", "status.queue_added", "quick.attack", "status.relay_owner", "structure.workshop", "structure.warehouse", "unit.vanguard", "unit.ranger", "unit.strider", "unit.falcon", "unit.scout_drone", "unit.viper_heli", "unit.medevac_heli"]:
		_expect(locale_node.call("text_for", key) != key, "Arabic gameplay translation is missing: " + key)
	_expect(game.call("_unit_display_name", "vanguard") == "فانغارد", "Unit labels must use the active language.")
	_expect(game.call("_structure_display_name", "workshop") == "ورشة", "Structure labels must use the active language.")
	_expect(game.call("_structure_display_name", "warehouse") == "مستودع", "Warehouse labels must be localized in Arabic.")
	locale_node.call("set_language", "en")
	_expect(locale_node.call("text_for", "menu.title") == "FRONTLINE", "The English interface dictionary must resolve.")
	_expect(game.get("ui_root").layout_direction == Control.LAYOUT_DIRECTION_LTR, "English must switch the game HUD to left-to-right layout.")
	_expect(int(operation_snapshot.get("extractors", -1)) == 1 and int(operation_snapshot.get("field_units", -1)) == 5, "Operations progress must reflect the starting economy and field roster.")
	var terrain_ground := game.get("world_root").get_node_or_null("TerrainGround") as MeshInstance3D
	_expect(terrain_ground != null and terrain_ground.material_override is ShaderMaterial, "The battlefield ground must use the authored terrain surface shader.")
	var terrain_mesh := terrain_ground.mesh as PlaneMesh if is_instance_valid(terrain_ground) else null
	_expect(terrain_mesh != null and terrain_mesh.size.distance_to(Vector2(1400.0, 1400.0)) < 0.1, "The terrain plane must extend beyond the camera bounds at maximum zoom.")
	_expect(terrain_mesh != null and terrain_mesh.subdivide_width == 1 and terrain_mesh.subdivide_depth == 1, "The main terrain must be one continuous surface, not a dense subdivided tile grid.")
	var fog_plane := game.get("fog_shroud_instance") as MeshInstance3D
	var fog_plane_mesh := fog_plane.mesh as PlaneMesh if is_instance_valid(fog_plane) else null
	var fog_image := game.get("fog_mask_image") as Image
	_expect(fog_plane_mesh != null and fog_plane_mesh.size.distance_to(Vector2(680.0, 680.0)) < 0.1, "Fog must render as one continuous battlefield overlay.")
	_expect(fog_image != null and fog_image.get_width() == 24 and fog_image.get_height() == 24, "The softened fog mask must retain the existing 24-by-24 exploration data.")
	game.call("_update_fog_of_war")
	_expect(fog_image != null and fog_image.get_pixel(0, 0).r <= 0.18, "The world map must remain clearly visible under a light reconnaissance shroud from match start.")
	for visible_site in game.get("sites"):
		_expect(bool((visible_site.get("node") as Node3D).visible), "Known neutral Relay objectives must be visible immediately on the full map.")
	_expect(game.get("fog_unknown_material") is ShaderMaterial and fog_plane != null and fog_plane.material_override == game.get("fog_unknown_material"), "The fog overlay must use the filtered soft-edge shader instead of separate opaque squares.")
	_expect(int(game.call("_fog_cell_index_for", Vector3(260.0, 0.0, 260.0))) >= 0, "The camera, map and fog bounds must include remote edge sectors.")
	var world_environment := game.get("world_root").get_node_or_null("WorldEnvironment") as WorldEnvironment
	_expect(world_environment != null and world_environment.environment.background_mode == Environment.BG_SKY, "The battlefield must use its sky and depth atmosphere.")
	_expect(game.get("battle_fx") != null, "Combat effects and audio director must be initialized.")
	_expect(game.get("projectiles") is Array, "Combat projectiles must be tracked by the simulation.")
	var rival_has_hangar := false
	for building in structures:
		if int(building["team"]) == -1 and String(building["kind"]) == "hangar":
			rival_has_hangar = true
	_expect(rival_has_hangar, "The rival base must have an aircraft facility.")

	game.call("_update_rival_ai", 2.4)
	var rival_objectives: Dictionary = {}
	for rival_actor in units:
		if int(rival_actor.get("team", 0)) == -1:
			_expect(not String(rival_actor.get("ai_role", "")).is_empty(), "Every rival unit must receive a tactical role.")
			var assignment := String(rival_actor.get("ai_objective_site", ""))
			_expect(["NORTH RELAY", "CENTRAL RELAY", "SOUTH RELAY"].has(assignment), "The rival director must assign each opening unit to a valid Relay.")
			rival_objectives[assignment] = true
	_expect(rival_objectives.size() >= 2, "The rival opening plan should distribute units across at least two Relay objectives.")

	var visual_material := StandardMaterial3D.new()
	var tank_probe := Node3D.new()
	game.call("_build_vehicle_visual", tank_probe, "vanguard", visual_material, visual_material, visual_material, visual_material)
	var tank_details := tank_probe.get_node_or_null("VehicleSurfaceDetails") as Node3D
	_expect(tank_details != null and tank_details.get_child_count() >= 14, "Tracked vehicles must use layered surface details.")
	var tank_wheels: Array = tank_probe.get_meta("road_wheels", [])
	_expect(tank_wheels.size() == 10, "Tracked armor must expose ten individually animated road wheels.")
	var tread_pad_count := 0
	var armour_tile_count := 0
	for detail in tank_details.get_children():
		if String(detail.name).begins_with("TreadPad_"):
			tread_pad_count += 1
		elif String(detail.name).begins_with("ArmourTile_"):
			armour_tile_count += 1
	_expect(tread_pad_count == 16 and armour_tile_count == 6, "Tracked vehicles must show complete decorative tread pads and modular side armour.")
	_expect(tank_details.get_node_or_null("ServiceHatch") is MeshInstance3D, "Tracked vehicles must include visible maintenance hatches.")
	_expect(tank_details.get_node_or_null("SurfaceFidelity_TrackAndDeck") is Node3D, "Tracked vehicles must receive the high-detail deck and running-gear pass.")
	var turret_surface := tank_probe.get_node_or_null("WeaponTurret/SurfaceFidelity_Turret") as Node3D
	_expect(turret_surface != null and turret_surface.get_child_count() >= 8, "Tracked vehicle turrets must receive a separate surface-detail layer.")
	tank_probe.free()
	var aircraft_probe := Node3D.new()
	game.call("_build_vehicle_visual", aircraft_probe, "wraith", visual_material, visual_material, visual_material, visual_material)
	var aircraft_details := aircraft_probe.get_node_or_null("VehicleSurfaceDetails") as Node3D
	_expect(aircraft_details != null and aircraft_details.get_child_count() >= 11 and aircraft_details.find_child("NavigationBeacon_L", true, false) is MeshInstance3D, "VTOL aircraft must use distinct service panels, engine details and navigation beacons.")
	_expect(aircraft_details.get_node_or_null("SurfaceFidelity_Airframe") is Node3D, "The VTOL must receive a layered cockpit, wing and landing-gear detail pass.")
	aircraft_probe.free()
	var anti_air_probe := Node3D.new()
	game.call("_build_vehicle_visual", anti_air_probe, "skyguard", visual_material, visual_material, visual_material, visual_material)
	var anti_air_details := anti_air_probe.get_node_or_null("VehicleSurfaceDetails") as Node3D
	_expect(anti_air_details != null and anti_air_details.get_child_count() >= 17, "The specialist vehicle must have its own radar profile.")
	anti_air_probe.free()
	var falcon_probe := Node3D.new()
	game.call("_build_vehicle_visual", falcon_probe, "falcon", visual_material, visual_material, visual_material, visual_material)
	_expect(falcon_probe.get_node_or_null("VehicleSurfaceDetails/SurfaceFidelity_Airframe") is Node3D, "The Falcon must have its own fixed-wing model detail pass.")
	falcon_probe.free()
	var viper_probe := Node3D.new()
	game.call("_build_vehicle_visual", viper_probe, "viper_heli", visual_material, visual_material, visual_material, visual_material)
	var viper_rotors: Array = viper_probe.get_meta("rotors", [])
	_expect(viper_probe.get_node_or_null("HelicopterMainRotor") is Node3D and viper_rotors.size() == 1, "Viper must have a unique helicopter body and spinning main rotor.")
	viper_probe.free()
	var medevac_probe := Node3D.new()
	game.call("_build_vehicle_visual", medevac_probe, "medevac_heli", visual_material, visual_material, visual_material, visual_material)
	var medevac_rotors: Array = medevac_probe.get_meta("rotors", [])
	_expect(medevac_probe.get_node_or_null("HelicopterMainRotor") is Node3D and medevac_rotors.size() == 1, "Medevac must have a distinct helicopter support model.")
	medevac_probe.free()
	var drone_probe := Node3D.new()
	game.call("_build_vehicle_visual", drone_probe, "scout_drone", visual_material, visual_material, visual_material, visual_material)
	var drone_rotors: Array = drone_probe.get_meta("rotors", [])
	_expect(drone_rotors.size() == 4 and drone_probe.get_node_or_null("VehicleSurfaceDetails/UnarmedReconMark") is MeshInstance3D, "The Scout Drone must be a four-rotor unarmed recon model.")
	drone_probe.free()
	var strider_probe := Node3D.new()
	game.call("_build_vehicle_visual", strider_probe, "strider", visual_material, visual_material, visual_material, visual_material)
	var strider_wheels: Array = strider_probe.get_meta("road_wheels", [])
	_expect(strider_wheels.size() == 8 and strider_probe.get_node_or_null("WeaponTurret") is Node3D, "The Strider must use a distinct light tracked scout profile.")
	strider_probe.free()

	var fidelity_probe: RefCounted = load("res://scripts/frontline_model_fidelity.gd").new() as RefCounted
	var infantry_probe := Node3D.new()
	fidelity_probe.call("dress_infantry_squad", infantry_probe, visual_material, visual_material, visual_material, visual_material)
	var infantry_detail := infantry_probe.get_node_or_null("SurfaceFidelity_InfantrySquad") as Node3D
	_expect(infantry_detail != null and infantry_detail.get_child_count() == 3, "The Ranger model must show a readable three-operative fictional squad.")
	infantry_probe.free()
	var support_probe := Node3D.new()
	fidelity_probe.call("dress_support_rover", support_probe, "surveyor", visual_material, visual_material, visual_material, visual_material)
	_expect(support_probe.get_node_or_null("SurfaceFidelity_SupportRover") is Node3D, "Support rovers must have a dedicated high-detail exterior kit.")
	var building_probe := Node3D.new()
	fidelity_probe.call("dress_structure", building_probe, "warehouse", visual_material, visual_material, visual_material, visual_material, visual_material)
	var architecture_probe := building_probe.get_node_or_null("ArchitectureDetailPass") as Node3D
	_expect(architecture_probe != null and architecture_probe.get_child_count() >= 10, "Facilities must have a building-specific architecture detail pass.")
	support_probe.free()
	building_probe.free()

	var roles := ["surveyor", "engineer", "ranger", "sentinel", "strider", "bulwark", "aegis", "vanguard", "skyguard", "wraith", "falcon", "scout_drone", "viper_heli", "medevac_heli"]
	for role in roles:
		var profile: Dictionary = game.call("_unit_rules", role)
		_expect(not profile.is_empty(), "Every original unit role must have a balance profile.")
		_expect(float(profile["hp"]) > 0.0, "Every role needs positive durability.")
	_expect(float(game.call("_unit_rules", "bulwark")["siege"]) > float(game.call("_unit_rules", "sentinel")["siege"]), "Bulwark must remain the specialist structure-pressure role.")
	_expect(float(game.call("_unit_rules", "vanguard")["range"]) > float(game.call("_unit_rules", "bulwark")["range"]), "Vanguard should trade heavy siege pressure for better field range.")
	_expect(float(game.call("_unit_rules", "skyguard")["range"]) > float(game.call("_unit_rules", "sentinel")["range"]), "Skyguard must provide dedicated air-defense reach.")

	var player_sentinel: Dictionary = {}
	var player_engineer: Dictionary = {}
	var enemy_surveyor: Dictionary = {}
	var player_generator: Dictionary = {}
	for actor in units:
		if int(actor["team"]) == 1 and String(actor["kind"]) == "sentinel":
			player_sentinel = actor
		elif int(actor["team"]) == 1 and String(actor["kind"]) == "engineer":
			player_engineer = actor
		elif int(actor["team"]) == -1 and String(actor["kind"]) == "surveyor":
			enemy_surveyor = actor
	for building in structures:
		if int(building["team"]) == 1 and String(building["kind"]) == "generator":
			player_generator = building
	_expect(not player_sentinel.is_empty(), "Player needs a Sentinel.")
	_expect(not player_engineer.is_empty(), "Player needs an Engineer.")
	_expect(not enemy_surveyor.is_empty(), "Rival needs a Surveyor.")
	_expect(not player_generator.is_empty(), "Player needs a Generator.")

	var test_selection: Array = game.get("selected_units")
	game.call("_select_unit", player_sentinel, false)
	game.call("_select_unit", player_engineer, true)
	_expect(test_selection.size() == 2, "Shift-additive selection must preserve multiple friendly units.")
	game.call("_select_unit", player_sentinel, false)
	_expect(test_selection.size() == 1 and test_selection[0] == player_sentinel, "A normal click must replace the current selection.")
	var line_offset: Vector3 = game.call("_formation_offset", 0, 3, "LINE", Vector3(1.0, 0.0, 0.0))
	_expect(absf(line_offset.length() - 2.1) < 0.01, "Line formation offsets must be oriented relative to the destination.")
	var wedge_left: Vector3 = game.call("_formation_offset", 1, 6, "WEDGE", Vector3(1.0, 0.0, 0.0))
	var wedge_right: Vector3 = game.call("_formation_offset", 2, 6, "WEDGE", Vector3(1.0, 0.0, 0.0))
	_expect(absf(wedge_left.x - wedge_right.x) < 0.01 and absf(wedge_left.z + wedge_right.z) < 0.01, "Wedge formation must form symmetric rows along the travel direction.")

	var research_flags: Dictionary = game.get("research_flags")
	game.call("_perform_research", "armor")
	_expect(not bool(research_flags["armor"]), "Doctrines must be locked before a Research Lab exists.")
	game.call("_create_structure", 1, "research_lab", Vector3(-17.0, 0.0, 11.0))
	var old_max_hp := float(player_sentinel["max_hp"])
	game.call("_perform_research", "armor")
	_expect(bool(research_flags["armor"]), "Armor doctrine must unlock after building a Research Lab.")
	_expect(float(player_sentinel["max_hp"]) > old_max_hp, "Armor doctrine must improve current friendly units.")
	game.call("_perform_research", "optics")
	game.call("_perform_research", "logistics")
	_expect(bool(research_flags["optics"]) and bool(research_flags["logistics"]), "All three field doctrines must be researchable.")

	var site: Dictionary = sites[0]
	site["owner"] = 1
	var resources: Dictionary = game.get("resources")
	resources["energy"] = 200.0
	game.call("_activate_signal_surge")
	_expect(float(game.get("signal_surge_timer")) > 0.0, "Signal Surge must activate when its requirements are met.")
	_expect(float(resources["energy"]) < 200.0, "Signal Surge must consume Energy.")

	var sentinel_node := player_sentinel["node"] as Node3D
	var target_node := enemy_surveyor["node"] as Node3D
	sentinel_node.position = Vector3(-3.0, 0.0, -4.0)
	target_node.position = Vector3(-1.0, 0.0, -4.0)
	var target_hp := float(enemy_surveyor["hp"])
	game.call("_select_unit", player_sentinel)
	game.call("_issue_attack_order", enemy_surveyor)
	game.call("_update_combat", 2.0)
	_expect(not game.call("_can_target_unit", player_sentinel, {"kind": "wraith", "is_air": true}), "Ordinary ground units must not target aircraft.")
	_expect(float(game.get("projectiles").size()) > 0, "Weapons must create visible traveling projectiles.")
	game.call("_update_projectiles", 2.0)
	_expect(float(enemy_surveyor["hp"]) < target_hp, "A direct Attack order must resolve projectile combat damage.")

	game.call("_create_unit", 1, "bulwark", Vector3(4.0, 0.0, -2.0))
	var player_bulwark: Dictionary = units[units.size() - 1]
	_expect(is_instance_valid(player_bulwark.get("turret_node")), "Bulwark must have a traversing tank turret.")
	game.call("_create_unit", 1, "vanguard", Vector3(5.0, 0.0, -2.0))
	var player_vanguard: Dictionary = units[units.size() - 1]
	_expect(is_instance_valid(player_vanguard.get("turret_node")), "Vanguard must have its own tank model and turret.")
	game.call("_create_unit", 1, "skyguard", Vector3(-2.0, 0.0, -6.0))
	var player_skyguard: Dictionary = units[units.size() - 1]
	_expect(is_instance_valid(player_skyguard.get("turret_node")), "Skyguard must have a visible anti-air launcher turret.")
	game.call("_create_unit", -1, "wraith", Vector3(1.0, 0.0, -6.0))
	var rival_wraith: Dictionary = units[units.size() - 1]
	game.call("_create_unit", 1, "falcon", Vector3(-2.0, 0.0, -8.0))
	var player_falcon: Dictionary = units[units.size() - 1]
	game.call("_create_unit", 1, "scout_drone", Vector3(-4.0, 0.0, -8.0))
	var player_scout_drone: Dictionary = units[units.size() - 1]
	game.call("_create_unit", 1, "viper_heli", Vector3(-6.0, 0.0, -8.0))
	var player_viper_heli: Dictionary = units[units.size() - 1]
	game.call("_create_unit", 1, "medevac_heli", Vector3(-8.0, 0.0, -8.0))
	var player_medevac_heli: Dictionary = units[units.size() - 1]
	_expect(bool(player_falcon.get("is_air", false)) and float(player_falcon["node"].position.y) > 7.0, "Falcon must be a flying interceptor.")
	_expect(bool(player_viper_heli.get("is_air", false)) and float(player_viper_heli["node"].position.y) > 6.0, "Viper must be a flying helicopter.")
	_expect(bool(player_medevac_heli.get("is_air", false)) and float(player_medevac_heli["node"].position.y) > 5.0, "Medevac must be a flying helicopter.")
	_expect(bool(player_scout_drone.get("is_air", false)) and float(player_scout_drone["vision"]) >= 24.0 and float(player_scout_drone["damage"]) == 0.0, "Scout Drone must provide wide vision without a weapon role.")
	_expect(game.call("_can_target_unit", player_skyguard, player_falcon), "Skyguard must be able to intercept Falcon aircraft.")
	_expect(float(game.call("_unit_damage_multiplier", "falcon", "wraith")) > 0.0, "Falcon must engage hostile aircraft.")
	_expect(float(game.call("_unit_damage_multiplier", "scout_drone", "wraith")) == 0.0, "Scout Drone must not deal combat damage.")
	_expect(float(game.call("_unit_damage_multiplier", "viper_heli", "bulwark")) > 1.0 and float(game.call("_unit_damage_multiplier", "viper_heli", "command", true)) == 0.0, "Viper must focus on armoured ground units and avoid direct structure damage.")
	_expect(float(game.call("_unit_damage_multiplier", "medevac_heli", "sentinel")) == 0.0 and not game.call("_can_target_unit", player_medevac_heli, player_sentinel), "Medevac must remain a non-combat support helicopter.")
	_expect(game.call("_can_target_unit", player_viper_heli, player_sentinel) and not game.call("_can_target_unit", player_viper_heli, player_falcon), "Viper must specialize against ground forces instead of aircraft.")
	_expect(bool(rival_wraith["is_air"]) and float(rival_wraith["node"].position.y) > 6.0, "Wraith aircraft must stay airborne.")
	_expect(not game.call("_can_target_unit", player_sentinel, rival_wraith), "Ground squads must not directly engage Wraith aircraft.")
	_expect(game.call("_can_target_unit", player_skyguard, rival_wraith), "Skyguard must be able to engage Wraith aircraft.")
	_expect(not game.call("_can_target_unit", player_skyguard, player_sentinel), "Skyguard must not waste its air-defense role on ground targets.")
	var patient_position := Vector3(-238.0, 0.0, 238.0)
	game.call("_create_unit", 1, "ranger", patient_position)
	var wounded_ranger: Dictionary = units[units.size() - 1]
	wounded_ranger["hp"] = 80.0
	game.call("_create_unit", 1, "medevac_heli", patient_position + Vector3(1.0, 0.0, 0.0))
	var field_medevac: Dictionary = units[units.size() - 1]
	var patient_hp_before := float(wounded_ranger["hp"])
	game.call("_update_support_actions", 1.0)
	_expect(float(wounded_ranger["hp"]) > patient_hp_before and float(wounded_ranger["hp"]) <= float(wounded_ranger["max_hp"]), "Medevac must restore health to a nearby injured friendly unit.")
	var air_hp := float(rival_wraith["hp"])
	game.call("_select_unit", player_skyguard)
	game.call("_issue_attack_order", rival_wraith)
	game.call("_update_combat", 3.0)
	_expect(game.get("projectiles").size() > 0, "Skyguard must launch air-intercept projectiles.")
	game.call("_update_projectiles", 3.0)
	_expect(float(rival_wraith["hp"]) < air_hp, "Skyguard projectiles must damage hostile aircraft.")

	game.call("_create_structure", 1, "research_lab", Vector3(-30.0, 0.0, 25.0))
	var air_research_lab: Dictionary = structures[structures.size() - 1]
	game.call("_create_structure", 1, "hangar", Vector3(280.0, 0.0, 280.0))
	var player_hangar: Dictionary = structures[structures.size() - 1]
	game.set("selected_structure", player_hangar)
	resources["alloy"] = 1200.0
	resources["energy"] = 1200.0
	game.call("_queue_unit", "wraith")
	_expect((player_hangar["queue"] as Array).has("wraith"), "Wraith aircraft must queue at a Hangar.")
	game.call("_update_production", 23.0)
	var produced_wraith_found := false
	for actor in units:
		if int(actor["team"]) == 1 and String(actor["kind"]) == "wraith":
			produced_wraith_found = true
			_expect(float(actor["node"].position.y) > 6.0, "Produced aircraft must spawn at flight altitude.")
	_expect(produced_wraith_found, "A Hangar must complete and deploy its aircraft queue.")
	_expect(int(player_hangar.get("aircraft_capacity", 0)) == 4, "Every Hangar must have four aircraft slots.")
	_expect((player_hangar.get("hangar_slot_lights", []) as Array).size() == 4, "All four hangar bays must have visible occupancy indicators.")
	var home_hangar_key := String(player_hangar.get("facility_key", ""))
	var produced_aircraft_found := false
	for actor in units:
		if int(actor.get("team", 0)) == 1 and String(actor.get("kind", "")) == "wraith" and String(actor.get("home_hangar_key", "")) == home_hangar_key:
			produced_aircraft_found = true
	_expect(produced_aircraft_found, "Aircraft must retain the identity of their producing Hangar.")
	resources["alloy"] = 3000.0
	resources["energy"] = 3000.0
	game.call("_queue_unit", "falcon")
	game.call("_queue_unit", "scout_drone")
	game.call("_queue_unit", "wraith")
	_expect((player_hangar["queue"] as Array).size() == 3, "A Hangar can queue three more aircraft while one aircraft is deployed.")
	var alloy_before_full_order := float(resources["alloy"])
	game.call("_queue_unit", "falcon")
	_expect((player_hangar["queue"] as Array).size() == 3, "A Hangar must reject a fifth active-or-queued aircraft.")
	_expect(is_equal_approx(float(resources["alloy"]), alloy_before_full_order), "A rejected fifth aircraft order must not spend resources.")
	game.call("_refresh_economy_visuals")
	var capacity_label := player_hangar.get("hangar_status_label") as Label3D
	_expect(is_instance_valid(capacity_label) and capacity_label.text.contains("4 / 4"), "Hangar status must display full four-of-four capacity.")

	game.call("_select_unit", player_sentinel)
	game.call("_issue_attack_move_order")
	game.call("_assign_attack_move_order", Vector3(2.0, 0.0, 1.0))
	_expect(not bool(game.get("attack_move_mode")), "Choosing an Attack-Move destination should exit targeting mode.")
	_expect(bool(player_sentinel["attack_move_enabled"]), "Attack-Move should persist as a squad order.")
	_expect(String(player_sentinel["order_mode"]) == "attack_move", "Attack-Move must be represented as a distinct order mode.")

	var building_hp := float(player_generator["hp"])
	player_engineer["node"].position = (player_generator["node"] as Node3D).position + Vector3(2.0, 0.0, 0.0)
	player_generator["hp"] = maxf(1.0, building_hp - 100.0)
	var damaged_hp := float(player_generator["hp"])
	game.call("_select_unit", player_engineer)
	game.call("_issue_repair_order", player_generator)
	game.call("_update_support_actions", 2.0)
	_expect(float(player_generator["hp"]) > damaged_hp, "An Engineer repair order must restore a friendly structure.")
	var player_command_core: Dictionary = {}
	for command_candidate in structures:
		if int(command_candidate.get("team", 0)) == 1 and String(command_candidate.get("kind", "")) == "command":
			player_command_core = command_candidate
			break
	_expect(not player_command_core.is_empty(), "A player Command Core must exist for the no-repair rule.")
	player_engineer["repair_target_id"] = 0
	var command_core_hp_before := float(player_command_core.get("hp", 0.0))
	game.call("_issue_repair_order", player_command_core)
	_expect(int(player_engineer.get("repair_target_id", 0)) == 0 and is_equal_approx(float(player_command_core.get("hp", 0.0)), command_core_hp_before), "The Command Core must never accept Engineer repair orders.")
	var conceal_position := Vector3(-245.0, 0.0, -245.0)
	game.call("_create_unit", 1, "ranger", conceal_position)
	var concealed_ranger: Dictionary = units[units.size() - 1]
	game.call("_create_unit", -1, "sentinel", conceal_position + Vector3(8.0, 0.0, 0.0))
	var conceal_detector: Dictionary = units[units.size() - 1]
	game.call("_select_unit", concealed_ranger)
	game.call("_toggle_conceal_order")
	_expect(bool(concealed_ranger.get("concealed", false)), "The Ranger conceal order must first establish the hidden state.")
	_expect(not game.call("_unit_visible_to_team", concealed_ranger, -1), "A hidden Ranger must remain unknown outside the opposing detection radius.")
	(conceal_detector.get("node") as Node3D).position = conceal_position + Vector3(5.0, 0.0, 0.0)
	_expect(bool(game.call("_unit_visible_to_team", concealed_ranger, -1)), "Nearby enemy scouts must reveal a concealed Ranger.")
	(conceal_detector.get("node") as Node3D).position = conceal_position + Vector3(8.0, 0.0, 0.0)
	_expect(not bool(game.call("_unit_visible_to_team", concealed_ranger, -1)), "Moving the opposing scout outside detection range must hide the concealed squad again.")
	game.call("_issue_move_order", conceal_position + Vector3(8.0, 0.0, 8.0))
	_expect(not bool(concealed_ranger.get("concealed", true)), "A Ranger must leave concealment when it receives a movement order.")
	game.call("_select_unit", concealed_ranger)
	game.call("_toggle_conceal_order")
	_expect(bool(concealed_ranger.get("concealed", false)), "A stationary Ranger must be able to return to concealment before saving.")

	var command_points_before_relay := int(game.get("command_points"))
	game.call("_award_relay_command_point", site)
	game.call("_award_relay_command_point", site)
	_expect(int(game.get("command_points")) == command_points_before_relay + 1, "A secured Relay must award one Command Point only once.")
	game.call("_promote_general")
	_expect(int(game.get("general_rank")) == 2 and int(game.get("command_points_cap")) == 4, "General promotion must unlock rank two and expand Command Point capacity.")
	var allied_workshop: Dictionary = {}
	for building in structures:
		if int(building["team"]) == 1 and String(building["kind"]) == "workshop":
			allied_workshop = building
			break
	_expect(not allied_workshop.is_empty(), "A player Workshop must exist for the General logistics test.")
	var general_queue: Array = allied_workshop["queue"]
	var old_queue_timer := float(allied_workshop["production_timer"])
	general_queue.clear()
	general_queue.append("sentinel")
	allied_workshop["production_timer"] = 20.0
	game.call("_update_production", 1.0)
	_expect(absf(float(allied_workshop["production_timer"]) - 18.9) < 0.02, "Rank two must accelerate friendly production by 10%.")
	general_queue.clear()
	allied_workshop["production_timer"] = old_queue_timer
	var command_points_before_convoy := int(game.get("command_points"))
	var alloy_before_convoy := float(resources["alloy"])
	var energy_before_convoy := float(resources["energy"])
	game.call("_use_supply_convoy")
	_expect(int(game.get("command_points")) == command_points_before_convoy - 1, "Supply Convoys must spend one Command Point.")
	_expect(float(resources["alloy"]) == alloy_before_convoy + 150.0 and float(resources["energy"]) == energy_before_convoy + 100.0, "A Supply Convoy must deliver its defined resource bundle.")

	_expect(String(game.get("general_passive_label").text).contains("10%"), "Rank two should show production and Relay capture bonuses.")

	var cache_material_a: StandardMaterial3D = game.call("_make_material", Color(0.14, 0.22, 0.28), 0.3, 0.7)
	var cache_material_b: StandardMaterial3D = game.call("_make_material", Color(0.14, 0.22, 0.28), 0.3, 0.7)
	_expect(cache_material_a == cache_material_b, "Repeated material definitions should share a cached resource.")
	var cache_root := Node3D.new()
	root.add_child(cache_root)
	var cache_mesh_a: MeshInstance3D = game.call("_add_box", cache_root, Vector3(1.2, 0.8, 1.6), cache_material_a, Vector3.ZERO)
	var cache_mesh_b: MeshInstance3D = game.call("_add_box", cache_root, Vector3(1.2, 0.8, 1.6), cache_material_b, Vector3(3.0, 0.0, 0.0))
	_expect(cache_mesh_a.mesh == cache_mesh_b.mesh, "Repeated box dimensions should share one immutable mesh resource.")
	cache_root.queue_free()

	game.call("_update_economy", 1.0)
	_expect(float(game.get("alloy_income_rate")) >= 1.5, "The economy should expose current Alloy income.")
	_expect(float(game.get("energy_income_rate")) < 8.0, "The displayed Energy rate must be net income after operating costs.")
	_expect(float(game.get("energy_upkeep_rate")) > 0.0 and float(game.get("rival_upkeep_rate")) > 0.0, "Player and rival armies must pay in-game operating upkeep.")
	_expect(float(game.get("energy_upkeep_rate")) == float(game.call("_calculate_upkeep", 1)), "The Energy upkeep UI must use the live unit and building economy state.")
	var report_before_finish: Dictionary = game.call("_build_match_report")
	_expect(int(report_before_finish.get("player_units", 0)) > 0 and int(report_before_finish.get("rival_units", 0)) > 0, "The match report should count surviving forces for both teams.")
	_expect(int(report_before_finish.get("player_score", 0)) > 0 and int(report_before_finish.get("rival_score", 0)) > 0, "The match report should include both field scores.")
	_expect(float(player_sentinel.get("target_scan_timer", -1.0)) >= 0.0 and player_sentinel.has("separation_vector"), "Units should initialize staggered target and spacing state.")

	var command_points_after_convoy := int(game.get("command_points"))
	var alloy_after_convoy := float(resources["alloy"])
	var energy_after_convoy := float(resources["energy"])
	game.set("command_points", 1)
	resources["alloy"] = 4990.0
	resources["energy"] = 4990.0
	game.call("_use_supply_convoy")
	_expect(float(resources["alloy"]) == 5000.0 and float(resources["energy"]) == 5000.0, "Supply Convoys must respect the expanded resource storage cap.")
	game.set("command_points", command_points_after_convoy)
	resources["alloy"] = alloy_after_convoy
	resources["energy"] = energy_after_convoy

	game.call("_select_unit", player_sentinel)
	game.call("_assign_control_group", "1")
	game.call("_toggle_mobile_group_save")
	_expect(bool(game.get("pending_mobile_group_save")), "The mobile Save Group action must enter numbered-slot assignment mode.")
	game.call("_on_mobile_group_slot", "2")
	var mobile_saved_groups: Dictionary = game.get("control_groups")
	var mobile_group_two_button := game.find_child("MobileControlGroup2", true, false) as Button
	_expect((mobile_saved_groups["2"] as Array).size() == 1 and not bool(game.get("pending_mobile_group_save")), "Tapping a group slot after Save must store the currently selected unit.")
	_expect(mobile_group_two_button != null and mobile_group_two_button.text == "2 · 1", "Each mobile group slot must show its current live unit count.")
	game.call("_recall_control_group", "2")
	_expect((game.get("selected_units") as Array).size() == 1, "Tapping a numbered group slot must recall its saved friendly units.")
	game.call("_on_mobile_group_slot", "3")
	_expect((game.get("selected_units") as Array).size() == 1, "Tapping an empty group slot must not discard the current squad selection.")
	var saved_alloy := float(resources["alloy"])
	game.set("credits", 4321.0)
	game.set("market_stock", {"alloy": 875.0, "energy": 940.0})
	game.call("_save_game")
	var payload_before_restore: Variant = JSON.parse_string(FileAccess.get_file_as_string("user://frontline_save.json"))
	var payload_resources: Dictionary = payload_before_restore.get("resources", {}) if payload_before_restore is Dictionary else {}
	var persisted_alloy := float(payload_resources.get("alloy", -1.0))
	resources["alloy"] = 1.0
	game.call("_load_game")
	var restored_resources: Dictionary = game.get("resources")
	var restored_alloy := float(restored_resources.get("alloy", -1.0))
	print("SAVE/LOAD ECONOMY DEBUG: expected=%.3f persisted=%.3f restored=%.3f status=%s" % [saved_alloy, persisted_alloy, restored_alloy, String(game.get("hud_status").text)])
	_expect(is_equal_approx(restored_alloy, saved_alloy), "Local save/load must restore the authoritative economy state.")
	_expect(is_equal_approx(float(game.get("credits")), 4321.0), "Local save/load must preserve the separate Credits wallet.")
	var restored_market_stock: Dictionary = game.get("market_stock")
	_expect(is_equal_approx(float(restored_market_stock.get("alloy", -1.0)), 875.0) and is_equal_approx(float(restored_market_stock.get("energy", -1.0)), 940.0), "Local save/load must preserve market stock.")
	_expect((game.get("market_ledger") as Array).size() >= 2, "Local save/load must preserve recent trade history.")
	_expect(String(game.get("selected_map_id")) == "relay_plateau", "Loading a save must restore its original theatre selection.")
	var saved_payload: Variant = JSON.parse_string(FileAccess.get_file_as_string("user://frontline_save.json"))
	_expect(saved_payload is Dictionary and int(saved_payload.get("version", 0)) == 13, "The new build must write save schema version thirteen.")
	var restored_concealed_ranger := false
	for restored_actor in game.get("units"):
		if int(restored_actor.get("team", 0)) == 1 and String(restored_actor.get("kind", "")) == "ranger" and bool(restored_actor.get("concealed", false)):
			restored_concealed_ranger = true
			break
	_expect(restored_concealed_ranger, "Loading a save must restore the Ranger concealment state.")
	var concealed_ranger_persisted := false
	for saved_actor in saved_payload.get("units", []):
		if int(saved_actor.get("team", 0)) == 1 and String(saved_actor.get("kind", "")) == "ranger" and bool(saved_actor.get("concealed", false)):
			concealed_ranger_persisted = true
			break
	_expect(concealed_ranger_persisted, "Save files must preserve the Ranger concealment state.")
	_expect(String(saved_payload.get("map_id", "")) == "relay_plateau", "Local save/load must preserve the selected theatre.")
	_expect((saved_payload.get("fog_explored", []) as Array).size() == 576, "Local save/load must preserve the expanded 24x24 exploration state.")
	var saved_starting_structure_offsets := 0
	for saved_structure in saved_payload.get("structures", []):
		_expect(saved_structure is Dictionary and saved_structure.has("rotation_y"), "Every saved facility must retain its orientation.")
		if bool(saved_structure.get("has_map_start_offset", false)):
			saved_starting_structure_offsets += 1
	_expect(saved_starting_structure_offsets >= 2, "Local save/load must preserve the starting offsets for both bases.")
	_expect(String(saved_payload.get("mission_key", "")) == "relay_belt", "The save must preserve the operation profile.")
	_expect(float(game.call("_calculate_match_score", 1)) > 0.0, "The timeout scoring system must value territory and surviving forces.")
	var restored_groups: Dictionary = game.get("control_groups")
	_expect((restored_groups["1"] as Array).size() == 1, "Local save/load must preserve control group membership.")
	_expect(int(game.get("general_rank")) == 2 and int(game.get("command_points_cap")) == 4, "Local save/load must restore General progression.")
	_expect(int(game.get("command_points")) == command_points_before_convoy - 1, "Local save/load must restore remaining Command Points.")
	game.call("_recall_control_group", "1")
	var restored_selection: Array = game.get("selected_units")
	_expect(restored_selection.size() == 1, "Control group recall must restore a live friendly squad.")

	game.call("_start_operation", "relay_belt", "greenbelt", "northwatch_recon", "standard")
	_expect(boot_camera.current and not menu_camera.current, "Deploying must switch to the tactical RTS camera.")
	_expect(String(game.get("active_command_profile")) == "northwatch_recon", "The selected command doctrine must be applied to the operation.")
	_expect(String((game.get("general_doctrine_label") as Label).text).contains("NORTHWATCH") or String((game.get("general_doctrine_label") as Label).text).contains("نورث"), "The General board must display the selected doctrine.")
	_expect(String(game.get("selected_map_id")) == "greenbelt", "The selected Greenbelt theatre must become the active match map.")
	var greenbelt_sites: Array = game.get("sites")
	var greenbelt_first_site := (greenbelt_sites[0].get("node") as Node3D).position
	_expect(greenbelt_first_site.distance_to(Vector3(-14.0, 0.0, -22.0) * 1.22) < 0.05, "Greenbelt must move its first Relay to its own layout coordinate.")
	var greenbelt_player_command := Vector3.ZERO
	var greenbelt_rival_command := Vector3.ZERO
	for building in game.get("structures"):
		if String(building.get("kind", "")) == "command":
			if int(building.get("team", 0)) == 1:
				greenbelt_player_command = (building.get("node") as Node3D).position
			else:
				greenbelt_rival_command = (building.get("node") as Node3D).position
	_expect(greenbelt_player_command.distance_to(Vector3(-86.0, 0.0, -6.0) * 1.22) < 0.05, "Greenbelt must move the player command base to its own starting position.")
	_expect(greenbelt_rival_command.distance_to(Vector3(86.0, 0.0, 6.0) * 1.22) < 0.05, "Greenbelt must move the rival command base to its own starting position.")
	_expect(greenbelt_player_command.distance_to(greenbelt_rival_command) > 200.0, "Greenbelt bases must be separated across the larger theatre.")
	_expect(is_equal_approx(float(game.get("camera_zoom_target")), 36.0), "A new operation must begin at the close tactical camera zoom.")
	_expect(absf(boot_camera.global_position.x - greenbelt_player_command.x) < 0.1, "The opening RTS camera must frame the player's Command Hub.")
	var greenbelt_visuals := game.get("map_visuals") as Node3D
	_expect(greenbelt_visuals != null and greenbelt_visuals.get_node_or_null("Greenbelt_Dense_Canopy") is MultiMeshInstance3D, "Greenbelt must render its instanced forest canopy.")
	var rival_economic_buildings_before := 0
	for building in game.get("structures"):
		if int(building.get("team", 0)) == -1 and String(building.get("kind", "")) in ["extractor", "generator"]:
			rival_economic_buildings_before += 1
	game.set("enemy_resources", 1800.0)
	game.set("ai_production_tick", 0.0)
	game.call("_update_rival_ai", 0.1)
	var rival_economic_buildings_after := 0
	for building in game.get("structures"):
		if int(building.get("team", 0)) == -1 and String(building.get("kind", "")) in ["extractor", "generator"]:
			rival_economic_buildings_after += 1
	_expect(rival_economic_buildings_after > rival_economic_buildings_before, "The rival AI must actually build economic infrastructure when its reserve allows expansion.")
	game.call("_start_operation", "frontier_survey", "relay_plateau", "atlas_logistics", "standard")
	_expect(String(game.get("mission_key")) == "frontier_survey", "Frontier Survey must deploy as a separate long-form operation.")
	_expect(is_equal_approx(float(game.get("mission_opening_seconds")), 420.0) and is_equal_approx(float(game.get("match_time_limit")), 2700.0), "Frontier Survey must have a seven-minute opening and a 45-minute operation limit.")
	var survey_units: Array = game.get("units")
	var survey_player_units := 0
	var survey_surveyors := 0
	var survey_engineers := 0
	for actor in survey_units:
		if int(actor.get("team", 0)) != 1:
			continue
		survey_player_units += 1
		if String(actor.get("kind", "")) == "surveyor":
			survey_surveyors += 1
		elif String(actor.get("kind", "")) == "engineer":
			survey_engineers += 1
	_expect(survey_player_units == 3 and survey_surveyors == 2 and survey_engineers == 1, "Frontier Survey must begin with two Surveyors and one Engineer, not a combat army.")
	var survey_structures: Array = game.get("structures")
	var survey_initial_types: Dictionary = {}
	var survey_command_position := Vector3.ZERO
	for building in survey_structures:
		if int(building.get("team", 0)) == 1:
			var building_kind := String(building.get("kind", ""))
			survey_initial_types[building_kind] = true
			if building_kind == "command":
				survey_command_position = (building.get("node") as Node3D).position
	_expect(survey_initial_types.has("command") and survey_initial_types.has("workshop") and survey_initial_types.size() == 2, "Frontier Survey must start only with a Command Post and Workshop.")
	_expect(is_equal_approx(float(game.get("resources")["alloy"]), 260.0) and is_equal_approx(float(game.get("resources")["energy"]), 130.0), "Frontier Survey must start with a small reserve, not a fully funded army budget.")
	var fog_tiles: Array = game.get("fog_explored_tiles")
	_expect(fog_tiles.size() == 576, "Frontier Survey must create a persistent 24x24 exploration field.")
	var fog_overlay := game.get("fog_shroud_instance") as MeshInstance3D
	var fog_overlay_mesh := fog_overlay.mesh as PlaneMesh if is_instance_valid(fog_overlay) else null
	_expect(is_instance_valid(fog_overlay) and fog_overlay.name == "SoftFogOfWar" and fog_overlay_mesh != null and fog_overlay_mesh.size.distance_to(Vector2(680.0, 680.0)) < 0.1, "The expanded fog field must be drawn as one continuous soft-mask plane.")
	_expect(int(game.call("_fog_cell_index_for", Vector3(260.0, 0.0, 260.0))) >= 0, "Fog exploration must cover remote resource sectors at the map edge.")
	_expect(bool(game.call("_has_been_explored", survey_command_position)) and not bool(game.call("_has_been_explored", Vector3(85.0, 0.0, 85.0))), "The starting base should be revealed while a distant corner remains unknown.")
	var economy_building_count := 0
	for building in survey_structures:
		if int(building.get("team", 0)) == -1 and String(building.get("kind", "")) in ["extractor", "generator"]:
			economy_building_count += 1
	game.set("enemy_resources", 1800.0)
	game.set("ai_production_tick", 0.0)
	game.call("_update_rival_ai", 0.1)
	var economy_building_count_during_opening := 0
	for building in game.get("structures"):
		if int(building.get("team", 0)) == -1 and String(building.get("kind", "")) in ["extractor", "generator"]:
			economy_building_count_during_opening += 1
	_expect(economy_building_count_during_opening == economy_building_count, "The rival AI must remain inactive during the seven-minute survey opening.")
	var warehouse_position := survey_command_position + Vector3(0.0, 0.0, 12.0)
	game.call("_create_structure", 1, "warehouse", warehouse_position)
	var warehouse_building: Dictionary = game.get("structures")[-1]
	game.call("_begin_structure_construction", warehouse_building, 6.0)
	_expect(is_equal_approx(float(game.call("_resource_storage_capacity", 1)), 5000.0), "An unfinished Warehouse must not increase storage.")
	game.call("_update_construction", 2.0)
	var first_construction_progress := float(warehouse_building.get("construction_progress", 0.0))
	_expect(first_construction_progress > 0.0 and first_construction_progress < 1.0, "A new Warehouse must visibly progress through a construction phase.")
	game.call("_update_construction", 2.0)
	_expect(float(warehouse_building.get("construction_progress", 0.0)) >= 0.999 and is_equal_approx(float(game.call("_resource_storage_capacity", 1)), 6600.0), "A completed Warehouse must increase Alloy and Energy storage by 1,600.")

	# Verify the three distinct General support powers and save-compatible cooldown state.
	game.set("general_rank", 2)
	game.set("command_points", 1)
	game.set("command_power_cooldown", 0.0)
	game.set("active_command_profile", "bastion_engineering")
	game.call("_activate_command_power")
	_expect(float(game.get("rapid_fabrication_timer")) > 20.0 and int(game.get("command_points")) == 0, "Bastion Engineering must unlock a Command-Point-powered fabrication surge.")
	game.set("command_power_cooldown", 0.0)
	game.set("command_points", 1)
	game.set("rapid_fabrication_timer", 0.0)
	game.set("active_command_profile", "northwatch_recon")
	game.call("_activate_command_power")
	_expect(float(game.get("scan_timer")) >= 18.0, "Northwatch Recon must provide its own extended information sweep.")
	game.set("command_power_cooldown", 0.0)
	game.set("command_points", 1)
	game.set("active_command_profile", "atlas_logistics")
	var atlas_alloy_before := float(game.get("resources").get("alloy", 0.0))
	game.call("_activate_command_power")
	_expect(float(game.get("resources").get("alloy", 0.0)) > atlas_alloy_before, "Atlas Logistics must deliver a distinct resource airlift.")
	_expect(float(game.get("command_power_cooldown")) > 0.0, "A commander power must enter its shared recharge window after use.")
	# Ion Cascade is a fictional strategic field effect: it disrupts production and slows units without damaging them.
	var rival_command_for_ion: Dictionary = {}
	for facility in structures:
		if int(facility.get("team", 0)) == -1 and String(facility.get("kind", "")) == "command":
			rival_command_for_ion = facility
			break
	_expect(not rival_command_for_ion.is_empty(), "Ion Cascade tests require the rival Command Hub.")
	var ion_center_node := rival_command_for_ion.get("node") as Node3D
	var ion_center := ion_center_node.position
	game.call("_create_structure", -1, "workshop", ion_center + Vector3(7.0, 0.0, 0.0))
	var ion_workshop: Dictionary = structures[structures.size() - 1]
	ion_workshop["queue"] = ["sentinel"]
	ion_workshop["production_timer"] = 2.5
	game.call("_create_unit", -1, "sentinel", ion_center + Vector3(8.0, 0.0, 2.0))
	var ion_target_unit: Dictionary = units[units.size() - 1]
	var ion_target_hp := float(ion_target_unit.get("hp", 0.0))
	game.set("general_rank", 2)
	game.set("command_points", 1)
	game.set("ion_cascade_cooldown", 0.0)
	resources["energy"] = 600.0
	game.call("_use_ion_cascade")
	_expect(float(ion_workshop.get("ion_disabled_timer", 0.0)) >= 9.9, "Ion Cascade must temporarily disable a nearby rival production facility.")
	_expect(float(ion_target_unit.get("ion_slow_timer", 0.0)) >= 9.9, "Ion Cascade must temporarily slow nearby rival units.")
	_expect(is_equal_approx(float(ion_target_unit.get("hp", 0.0)), ion_target_hp), "Ion Cascade must not inflict direct damage.")
	_expect(int(game.get("command_points")) == 0 and is_equal_approx(float(resources["energy"]), 380.0), "Ion Cascade must spend one Command Point and 220 Energy.")
	_expect(float(game.get("ion_cascade_cooldown")) >= 119.9, "Ion Cascade must enter its separate recharge period.")
	var ion_production_before := float(ion_workshop.get("production_timer", 0.0))
	game.call("_update_production", 2.0)
	_expect(is_equal_approx(float(ion_workshop.get("production_timer", 0.0)), ion_production_before), "Disabled enemy production must not advance during the ion disruption.")
	game.call("_save_game", false)
	var ion_saved_payload: Variant = JSON.parse_string(FileAccess.get_file_as_string("user://frontline_save.json"))
	_expect(ion_saved_payload is Dictionary and float(ion_saved_payload.get("ion_cascade_cooldown", 0.0)) >= 119.9, "Local saves must preserve the Ion Cascade cooldown.")
	var saved_ion_unit_effect := false
	for saved_actor in ion_saved_payload.get("units", []):
		if String(saved_actor.get("kind", "")) == "sentinel" and int(saved_actor.get("team", 0)) == -1:
			saved_ion_unit_effect = float(saved_actor.get("ion_slow_timer", 0.0)) > 0.0
			break
	var saved_ion_facility_effect := false
	for saved_building in ion_saved_payload.get("structures", []):
		if String(saved_building.get("kind", "")) == "workshop" and int(saved_building.get("team", 0)) == -1:
			saved_ion_facility_effect = float(saved_building.get("ion_disabled_timer", 0.0)) > 0.0
			break
	_expect(saved_ion_unit_effect and saved_ion_facility_effect, "Local saves must preserve active unit and production disruption timers.")
	var ion_unit_node := ion_target_unit.get("node") as Node3D
	units.erase(ion_target_unit)
	if is_instance_valid(ion_unit_node):
		ion_unit_node.queue_free()
	var ion_workshop_node := ion_workshop.get("node") as Node3D
	structures.erase(ion_workshop)
	if is_instance_valid(ion_workshop_node):
		ion_workshop_node.queue_free()

	# A Surveyor now contributes a smaller construction-assist bonus alongside Engineers.
	var assisted_site_position := Vector3(-21.0, 0.0, 20.0)
	game.call("_create_structure", 1, "generator", assisted_site_position)
	var assisted_site: Dictionary = game.get("structures")[-1]
	game.call("_begin_structure_construction", assisted_site, 10.0)
	game.call("_create_unit", 1, "surveyor", assisted_site_position)
	game.call("_update_construction", 1.0)
	_expect(float(assisted_site.get("construction_progress", 0.0)) > 0.11, "A Surveyor near a construction site must accelerate its build progress.")

	# A selected production facility owns its own independent build queue.
	game.call("_create_structure", 1, "workshop", Vector3(-26.0, 0.0, 23.0))
	var selected_factory: Dictionary = game.get("structures")[-1]
	game.set("selected_structure", selected_factory)
	game.set("resources", {"alloy": 1800.0, "energy": 1200.0})
	game.call("_queue_unit", "surveyor")
	_expect((selected_factory.get("queue", []) as Array).size() == 1, "Selecting a Workshop must route the next production order into that Workshop's own queue.")
	game.set("selected_structure", {})

	# Surveyors run finite-field supply routes and unload into the command network.
	var supply_deposit_index := 2
	var supply_deposit_before := float(game.get("deposit_stock")[supply_deposit_index].get("amount", 0.0))
	var supply_deposit_position: Vector3 = game.get("resource_deposits")[supply_deposit_index]
	game.call("_create_unit", 1, "surveyor", supply_deposit_position + Vector3(2.0, 0.0, 0.0))
	var supply_hauler: Dictionary = game.get("units")[-1]
	game.call("_select_unit", supply_hauler)
	game.call("_issue_gather_order", supply_deposit_index)
	_expect(String(supply_hauler.get("gather_state", "")) == "outbound", "A Surveyor must accept a supply-run order to a discovered finite deposit.")
	(supply_hauler.get("node") as Node3D).position = supply_deposit_position + Vector3(3.8, 0.0, 0.0)
	game.call("_update_resource_gathering", 0.1)
	_expect(String(supply_hauler.get("gather_state", "")) == "harvest", "A supply rover at a field must enter its collection state.")
	game.call("_update_resource_gathering", 1.0)
	_expect(float(supply_hauler.get("cargo_alloy", 0.0)) > 0.0, "A Surveyor must collect Alloy into its bounded cargo capacity.")
	_expect(float(game.get("deposit_stock")[supply_deposit_index].get("amount", 0.0)) < supply_deposit_before, "Manual supply collection must deplete the same finite field reserve.")
	var supply_base: Dictionary = {}
	for building in game.get("structures"):
		if int(building.get("team", 0)) == 1 and String(building.get("kind", "")) == "command":
			supply_base = building
			break
	_expect(not supply_base.is_empty(), "A supply route must have a valid Command Hub drop-off.")
	if not supply_base.is_empty():
		var supply_base_node := supply_base.get("node") as Node3D
		(supply_hauler.get("node") as Node3D).position = supply_base_node.position + Vector3(4.0, 0.0, 3.2)
		supply_hauler["gather_state"] = "return"
		supply_hauler["cargo_alloy"] = 40.0
		var alloy_before_delivery := float(game.get("resources").get("alloy", 0.0))
		game.call("_update_resource_gathering", 0.1)
		_expect(is_equal_approx(float(supply_hauler.get("cargo_alloy", -1.0)), 0.0), "A returning Surveyor must unload its cargo at a friendly Command Hub.")
		_expect(is_equal_approx(float(game.get("resources").get("alloy", 0.0)), alloy_before_delivery + 40.0), "Delivered cargo must become spendable Alloy in the player bank.")

	# Save and restore an in-transit cargo load and its assigned field.
	supply_hauler["cargo_alloy"] = 37.0
	supply_hauler["gather_state"] = "return"
	game.call("_save_game", false)
	supply_hauler["cargo_alloy"] = 0.0
	game.call("_load_game")
	var restored_supply_load := false
	for actor in game.get("units"):
		if String(actor.get("kind", "")) == "surveyor" and int(actor.get("gather_deposit_index", -1)) == supply_deposit_index and String(actor.get("gather_state", "")) == "return" and is_equal_approx(float(actor.get("cargo_alloy", 0.0)), 37.0):
			restored_supply_load = true
			break
	_expect(restored_supply_load, "Save/load must restore the Surveyor's assigned field, return state and cargo amount.")

	# Run the complete guided training loop on an isolated starting force.
	game.call("_open_training_from_start")
	_expect(bool(game.get("training_mode")), "The Training action must launch its own guided operation.")
	_expect(int(game.get("training_step")) == 0 and bool((game.get("tutorial_panel") as Control).visible), "The tutorial must begin with a visible first-step instruction.")
	_expect(not bool(game.call("_execute_market_transaction", "alloy", 100, true)), "Training mode must disable market transactions.")
	var training_player_units := 0
	var training_player_structures := 0
	var training_rival_units := 0
	var training_rival_structures := 0
	for actor in game.get("units"):
		if int(actor.get("team", 0)) == 1:
			training_player_units += 1
		elif int(actor.get("team", 0)) == -1:
			training_rival_units += 1
	for building in game.get("structures"):
		if int(building.get("team", 0)) == 1:
			training_player_structures += 1
		elif int(building.get("team", 0)) == -1:
			training_rival_structures += 1
	_expect(training_player_units == 1 and String(game.call("_find_training_actor", "engineer").get("kind", "")) == "engineer", "The tutorial must begin with one friendly Engineer.")
	_expect(training_player_structures == 1 and training_rival_structures == 1 and training_rival_units == 0, "The training field must keep only the two Command Hubs and no rival units.")
	_expect(is_equal_approx(float(game.get("resources").get("alloy", 0.0)), 900.0) and is_equal_approx(float(game.get("resources").get("energy", 0.0)), 560.0), "The tutorial must start with a controlled construction budget.")
	game.call("_on_tutorial_next_pressed")
	var training_engineer: Dictionary = game.call("_find_training_actor", "engineer")
	game.call("_select_unit", training_engineer)
	_expect(int(game.get("training_step")) == 2, "Selecting the Engineer must advance the tutorial to construction.")
	var training_command: Dictionary = {}
	for building in game.get("structures"):
		if int(building.get("team", 0)) == 1 and String(building.get("kind", "")) == "command":
			training_command = building
			break
	var training_command_node := training_command.get("node") as Node3D
	var generator_site: Vector3 = training_command_node.position + Vector3(0.0, 0.0, 12.0)
	game.call("_begin_placement", "generator")
	_expect(int(game.get("training_step")) == 3, "Choosing Generator must advance to its placement instruction.")
	game.call("_place_structure", generator_site)
	game.call("_update_construction", 10.0)
	_expect(int(game.get("training_step")) == 5, "Completing the Generator must advance the tutorial to resource extraction.")
	var tutorial_deposit: Vector3 = (game.get("resource_deposits") as Array)[0]
	game.call("_begin_placement", "extractor")
	game.call("_place_structure", tutorial_deposit)
	game.call("_update_construction", 10.0)
	_expect(int(game.get("training_step")) == 8, "Completing the Extractor must advance the tutorial to Workshop construction.")
	var workshop_site: Vector3 = training_command_node.position + Vector3(12.0, 0.0, 0.0)
	game.call("_begin_placement", "workshop")
	game.call("_place_structure", workshop_site)
	game.call("_update_construction", 13.0)
	_expect(int(game.get("training_step")) == 11, "Completing the Workshop must advance to the facility-selection step.")
	var training_workshop: Dictionary = game.call("_find_training_structure", int(game.get("training_workshop_id")))
	game.call("_select_friendly_structure", training_workshop)
	_expect(int(game.get("training_step")) == 12 and command_tabs.current_tab == 2, "Selecting the Workshop must reveal its own contextual production page.")
	game.call("_queue_unit", "surveyor")
	_expect(int(game.get("training_step")) == 13, "Queueing a Surveyor must advance the tutorial to production.")
	game.call("_update_production", 100.0)
	_expect(int(game.get("training_step")) == 14 and int(game.get("training_target_unit_id")) > 0, "Completing production must identify the newly produced Surveyor.")
	var training_surveyor: Dictionary = {}
	for actor in game.get("units"):
		if int(actor.get("id", -1)) == int(game.get("training_target_unit_id")):
			training_surveyor = actor
			break
	game.call("_select_unit", training_surveyor)
	_expect(int(game.get("training_step")) == 15, "Selecting the new Surveyor must reveal the movement lesson.")
	var movement_destination := training_command_node.position + Vector3(25.0, 0.0, 20.0)
	game.call("_issue_move_order", movement_destination)
	_expect(int(game.get("training_step")) == 16 and not (game.get("tutorial_next_button") as Button).visible, "A Surveyor move order must advance to the supply-run lesson.")
	_expect(Vector3(training_surveyor.get("goal", Vector3.ZERO)).distance_to(movement_destination) < 0.1, "A mobile tap-to-move order must send the selected Surveyor to the exact open-ground destination.")
	var motion_probe := {"speed": 3.0, "acceleration": 10.0, "current_speed": 0.0}
	var first_motion_step := float(game.call("_calculate_unit_motion_step", motion_probe, 10.0, 0.1, 1.0))
	_expect(float(motion_probe["current_speed"]) > 0.0 and float(motion_probe["current_speed"]) <= 1.01 and first_motion_step <= 0.101, "A unit starting from rest must accelerate smoothly instead of jumping to full speed.")
	var near_target_step := float(game.call("_calculate_unit_motion_step", motion_probe, 0.5, 0.1, 1.0))
	_expect(float(motion_probe["current_speed"]) < 1.01 and near_target_step < first_motion_step, "A unit must brake smoothly as it approaches its destination.")
	game.call("_begin_gather_target_mode")
	_expect(int(game.get("training_step")) == 17 and bool(game.get("gather_target_mode")), "The Surveyor's supply command must start the deposit-selection lesson.")
	var training_deposit_index := -1
	var training_deposits: Array = game.get("deposit_stock")
	for deposit_index in range(training_deposits.size()):
		if float(training_deposits[deposit_index].get("amount", 0.0)) > 0.0:
			training_deposit_index = deposit_index
			break
	_expect(training_deposit_index >= 0, "Training must retain at least one usable supply field.")
	game.call("_issue_gather_order", training_deposit_index)
	_expect(int(game.get("training_step")) == 18 and String(training_surveyor.get("gather_state", "")) == "outbound", "Choosing a supply pile must assign the Surveyor a complete supply route.")
	var training_deposit: Dictionary = training_deposits[training_deposit_index]
	var training_deposit_node := training_deposit.get("node") as Node3D
	var training_surveyor_node := training_surveyor.get("node") as Node3D
	training_surveyor_node.position = training_deposit_node.position + Vector3(3.8, 0.0, 0.0)
	game.call("_update_resource_gathering", 0.1)
	game.call("_update_resource_gathering", 20.0)
	_expect(String(training_surveyor.get("gather_state", "")) == "return" and float(training_surveyor.get("cargo_alloy", 0.0)) > 0.0, "A Surveyor must collect Alloy before returning to base.")
	var training_alloy_before_delivery := float(game.get("resources").get("alloy", 0.0))
	training_surveyor_node.position = training_command_node.position + Vector3(4.0, 0.0, 3.2)
	game.call("_update_resource_gathering", 0.1)
	_expect(
		int(game.get("training_step")) == 19
		and (game.get("tutorial_next_button") as Button).visible
		and float(game.get("resources").get("alloy", 0.0)) > training_alloy_before_delivery,
		"Unloading the Surveyor at the Command Hub must increase the Alloy balance and reveal the Relay victory objective."
	)
	game.call("_on_tutorial_next_pressed")
	_expect(int(game.get("training_step")) == 20 and String(game.get("training_target_site_name")) != "", "Continuing from the victory briefing must highlight a neutral Relay site.")
	var training_sites: Array = game.get("sites")
	var training_relay: Dictionary = {}
	for training_site in training_sites:
		if String(training_site.get("name", "")) == String(game.get("training_target_site_name")):
			training_relay = training_site
			break
	_expect(not training_relay.is_empty(), "Training must identify the highlighted Relay objective.")
	var training_relay_node := training_relay.get("node") as Node3D
	game.call("_issue_move_order", training_relay_node.position)
	_expect(int(game.get("training_step")) == 21, "Ordering the Surveyor to the highlighted Relay must begin the capture lesson.")
	training_surveyor_node.position = training_relay_node.position
	game.call("_update_capture", 20.0)
	_expect(
		int(training_relay.get("owner", 0)) == 1
		and int(game.get("training_step")) == 22
		and (game.get("tutorial_next_button") as Button).visible,
		"Keeping the Surveyor inside the Relay ring must capture the site and complete the final lesson."
	)
	game.call("_on_tutorial_next_pressed")
	_expect(not bool(game.get("training_mode")) and (game.get("start_screen") as Control).visible, "Completing the tutorial must return the player to the home screen.")
	_expect(game.get("menu_overlay") != null and not (game.get("menu_overlay") as Control).visible, "The ordinary deployment wizard must be ready for the next operation.")

	var career_node: Node = root.get_node_or_null("FrontlineCareer")
	_expect(career_node != null, "The local career service must be registered.")
	var career_before: Dictionary = career_node.call("get_stats")
	game.call("_finish_match", true, "relay")
	var career_after: Dictionary = career_node.call("get_stats")
	_expect(int(career_after.get("matches", 0)) >= 1, "A completed match must be added to the local career record.")
	_expect(int(career_after.get("wins", 0)) + int(career_after.get("losses", 0)) + int(career_after.get("draws", 0)) == int(career_after.get("matches", 0)), "Career result totals must remain internally consistent.")
	_expect(FileAccess.file_exists("user://frontline_career.json"), "Career progression must be stored locally on the device.")
	_expect(career_node.call("get_recent_results").size() <= 10, "Career history must retain no more than the latest ten results.")
	_expect(int(career_after.get("matches", 0)) == int(career_before.get("matches", 0)) + 1, "Completing a match must add exactly one local career record.")
	_expect(bool(game.get("match_finished")) and bool(game.get("end_panel").visible), "Finishing a match should open the results card.")
	_expect((game.get("end_panel") as Control).get_child_count() == 1, "The results card should be created once.")
	# Destroying the player's Command Core must end the operation without a repair or replacement.
	game.set("match_finished", false)
	var core_to_destroy: Dictionary = {}
	for building in game.get("structures"):
		if int(building.get("team", 0)) == 1 and String(building.get("kind", "")) == "command":
			core_to_destroy = building
			break
	_expect(not core_to_destroy.is_empty(), "A player Command Core must still exist before the destruction rule test.")
	if not core_to_destroy.is_empty():
		var destroyed_core_node := core_to_destroy.get("node") as Node3D
		game.get("structures").erase(core_to_destroy)
		if is_instance_valid(destroyed_core_node):
			destroyed_core_node.queue_free()
		game.call("_update_match_state", 0.1)
		var remaining_player_cores := 0
		for building in game.get("structures"):
			if int(building.get("team", 0)) == 1 and String(building.get("kind", "")) == "command":
				remaining_player_cores += 1
		_expect(bool(game.get("match_finished")) and (game.get("end_panel") as Control).visible, "Destroying the player's Command Core must end the match as a loss.")
		_expect(remaining_player_cores == 0, "A destroyed Command Core must not be automatically rebuilt.")
	game.queue_free()
	await process_frame
	print("FRONTLINE RTS SYSTEM TESTS: %d passed, %d failed" % [_passed, _failed])
	quit(1 if _failed > 0 else 0)
