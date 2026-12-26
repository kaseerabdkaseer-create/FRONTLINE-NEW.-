extends Control

signal deploy_requested(mission_id: String, map_id: String, doctrine_id: String, difficulty_id: String)
signal training_requested
signal sound_changed(enabled: bool)
signal ui_sound_requested

const SETTINGS_PATH := "user://frontline_settings.cfg"

var _pilot_name := ""
var _step := 0
var _selected_map_id := "relay_plateau"
var _selected_mission_id := "frontier_survey"
var _selected_doctrine_id := "atlas_logistics"
var _difficulty_id := "easy"
var _map_ids := ["relay_plateau", "frostline", "redstone", "greenbelt", "harbor_district"]
var _mission_ids := ["frontier_survey", "relay_belt", "blackout_protocol", "supply_line", "frontier_hold"]
var _doctrine_ids := ["atlas_logistics", "northwatch_recon", "bastion_engineering"]
var _difficulty_ids := ["easy", "standard", "advanced"]
var _pages: Array[Control] = []
var _step_label: Label
var _step_progress: ProgressBar
var _pilot_label: Label
var _map_name_label: Label
var _map_description: Label
var _map_preview: Control
var _mission_selector: OptionButton
var _difficulty_selector: OptionButton
var _mission_briefing: Label
var _mission_objective: Label
var _doctrine_buttons: Dictionary = {}
var _back_button: Button
var _next_button: Button
var _panel: PanelContainer


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_load_settings()
	_build_screen()
	FrontlineLocale.language_changed.connect(_apply_language)
	get_viewport().size_changed.connect(_resize_layout)
	_apply_language(FrontlineLocale.current_language)
	_resize_layout()


func is_sound_enabled() -> bool:
	return FrontlineAudio.is_enabled()


func set_pilot_name(value: String) -> void:
	_pilot_name = value.strip_edges().left(22)
	if is_instance_valid(_pilot_label):
		_pilot_label.text = FrontlineLocale.text_for("menu.pilot_name") % _pilot_name if not _pilot_name.is_empty() else FrontlineLocale.text_for("menu.pilot_default")


func open_manual() -> void:
	var manual := find_child("ManualPanel", true, false) as Control
	if is_instance_valid(manual):
		manual.visible = true


func _load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) == OK:
		var saved_map := String(config.get_value("gameplay", "map", _selected_map_id))
		var saved_mission := String(config.get_value("gameplay", "mission", _selected_mission_id))
		var saved_doctrine := String(config.get_value("gameplay", "doctrine", _selected_doctrine_id))
		var saved_difficulty := String(config.get_value("gameplay", "difficulty", _difficulty_id))
		if _map_ids.has(saved_map):
			_selected_map_id = saved_map
		if _mission_ids.has(saved_mission):
			_selected_mission_id = saved_mission
		if _doctrine_ids.has(saved_doctrine):
			_selected_doctrine_id = saved_doctrine
		if _difficulty_ids.has(saved_difficulty):
			_difficulty_id = saved_difficulty


func _save_settings() -> void:
	var config := ConfigFile.new()
	config.load(SETTINGS_PATH)
	config.set_value("gameplay", "map", _selected_map_id)
	config.set_value("gameplay", "mission", _selected_mission_id)
	config.set_value("gameplay", "doctrine", _selected_doctrine_id)
	config.set_value("gameplay", "difficulty", _difficulty_id)
	config.save(SETTINGS_PATH)


func _build_screen() -> void:
	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.035, 0.075, 0.076, 0.45)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(shade)

	_panel = PanelContainer.new()
	_panel.name = "DeploymentWizardPanel"
	_panel.set_anchors_preset(Control.PRESET_CENTER)
	_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.05, 0.12, 0.12, 0.94), 20, Color(0.44, 0.72, 0.67, 0.76)))
	add_child(_panel)

	var outer := MarginContainer.new()
	for side in ["left", "right"]:
		outer.add_theme_constant_override("margin_" + side, 22)
	for side in ["top", "bottom"]:
		outer.add_theme_constant_override("margin_" + side, 18)
	_panel.add_child(outer)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 12)
	outer.add_child(content)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 14)
	content.add_child(header)
	var brand := VBoxContainer.new()
	brand.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(brand)
	brand.add_child(_label("menu.title", 32, Color(0.97, 0.98, 0.94)))
	_pilot_label = _label("menu.pilot_default", 14, Color(0.86, 0.75, 0.52))
	brand.add_child(_pilot_label)
	var step_column := VBoxContainer.new()
	step_column.custom_minimum_size = Vector2(190.0, 0.0)
	step_column.add_theme_constant_override("separation", 4)
	header.add_child(step_column)
	_step_label = _label("menu.step_region", 14, Color(0.72, 0.90, 0.82))
	step_column.add_child(_step_label)
	_step_progress = ProgressBar.new()
	_step_progress.custom_minimum_size = Vector2(0.0, 8.0)
	_step_progress.max_value = 3
	_step_progress.show_percentage = false
	step_column.add_child(_step_progress)

	var separator := ColorRect.new()
	separator.custom_minimum_size = Vector2(0.0, 1.0)
	separator.color = Color(0.35, 0.62, 0.58, 0.55)
	content.add_child(separator)

	content.add_child(_label("menu.step_intro", 22, Color(0.96, 0.97, 0.92)))
	var subheading := _label("menu.step_region_title", 18, Color(0.96, 0.84, 0.63))
	subheading.name = "WizardSubheading"
	content.add_child(subheading)

	var region_page := BoxContainer.new()
	region_page.name = "RegionPage"
	region_page.add_theme_constant_override("separation", 18)
	region_page.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(region_page)
	var preview_column := VBoxContainer.new()
	preview_column.custom_minimum_size = Vector2(280.0, 0.0)
	region_page.add_child(preview_column)
	var preview_script := load("res://scripts/frontline_map_preview.gd")
	_map_preview = preview_script.new() as Control
	_map_preview.name = "MapPreview"
	_map_preview.custom_minimum_size = Vector2(0.0, 178.0)
	_map_preview.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	preview_column.add_child(_map_preview)
	var map_controls := HBoxContainer.new()
	map_controls.add_theme_constant_override("separation", 8)
	preview_column.add_child(map_controls)
	var previous_map := _button("menu.previous_region", false)
	previous_map.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	previous_map.pressed.connect(func(): _cycle_map(-1))
	map_controls.add_child(previous_map)
	var next_map := _button("menu.next_region", false)
	next_map.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	next_map.pressed.connect(func(): _cycle_map(1))
	map_controls.add_child(next_map)

	var map_copy := VBoxContainer.new()
	map_copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_copy.alignment = BoxContainer.ALIGNMENT_CENTER
	map_copy.add_theme_constant_override("separation", 9)
	region_page.add_child(map_copy)
	_map_name_label = _label("map.relay_plateau.title", 23, Color(0.94, 0.82, 0.57))
	map_copy.add_child(_map_name_label)
	_map_description = _label("map.relay_plateau.description", 16, Color(0.87, 0.92, 0.88))
	_map_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	map_copy.add_child(_map_description)
	map_copy.add_child(_label("menu.region_hint", 14, Color(0.62, 0.81, 0.77)))

	var command_page := VBoxContainer.new()
	command_page.name = "CommandPage"
	command_page.add_theme_constant_override("separation", 12)
	content.add_child(command_page)
	command_page.add_child(_label("menu.command_intro", 16, Color(0.76, 0.88, 0.82)))
	var doctrine_row := HBoxContainer.new()
	doctrine_row.add_theme_constant_override("separation", 10)
	command_page.add_child(doctrine_row)
	for doctrine_id in _doctrine_ids:
		var card := Button.new()
		card.name = "Doctrine_" + doctrine_id
		card.toggle_mode = true
		card.custom_minimum_size = Vector2(0.0, 112.0)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_font_size_override("font_size", 17)
		card.add_theme_color_override("font_color", Color(0.96, 0.98, 0.94))
		card.add_theme_stylebox_override("normal", _panel_style(Color(0.08, 0.18, 0.18, 0.98), 12, Color(0.31, 0.54, 0.51, 0.72)))
		card.add_theme_stylebox_override("hover", _panel_style(Color(0.11, 0.27, 0.25, 1.0), 12, Color(0.54, 0.80, 0.70, 0.96)))
		card.add_theme_stylebox_override("pressed", _panel_style(Color(0.13, 0.32, 0.29, 1.0), 12, Color(0.75, 0.87, 0.69, 1.0)))
		card.pressed.connect(_select_doctrine.bind(doctrine_id))
		doctrine_row.add_child(card)
		_doctrine_buttons[doctrine_id] = card
	var doctrine_description := _label("doctrine.atlas_logistics.description", 15, Color(0.82, 0.91, 0.85))
	doctrine_description.name = "DoctrineDescription"
	doctrine_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	command_page.add_child(doctrine_description)

	var operation_page := VBoxContainer.new()
	operation_page.name = "OperationPage"
	operation_page.add_theme_constant_override("separation", 10)
	content.add_child(operation_page)
	var selectors := HBoxContainer.new()
	selectors.add_theme_constant_override("separation", 12)
	operation_page.add_child(selectors)
	var mission_column := VBoxContainer.new()
	mission_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	selectors.add_child(mission_column)
	mission_column.add_child(_label("menu.operation_select", 14, Color(0.80, 0.90, 0.84)))
	_mission_selector = OptionButton.new()
	_mission_selector.name = "MissionSelector"
	_mission_selector.custom_minimum_size = Vector2(0.0, 52.0)
	_mission_selector.add_theme_font_size_override("font_size", 16)
	for id in _mission_ids:
		_mission_selector.add_item(FrontlineLocale.text_for("mission." + id + ".title"))
	_mission_selector.item_selected.connect(_mission_changed)
	_mission_selector.select(_mission_ids.find(_selected_mission_id))
	mission_column.add_child(_mission_selector)

	var difficulty_column := VBoxContainer.new()
	difficulty_column.custom_minimum_size = Vector2(185.0, 0.0)
	selectors.add_child(difficulty_column)
	difficulty_column.add_child(_label("menu.ai_difficulty", 14, Color(0.80, 0.90, 0.84)))
	_difficulty_selector = OptionButton.new()
	_difficulty_selector.name = "AIDifficultySelector"
	_difficulty_selector.custom_minimum_size = Vector2(0.0, 52.0)
	_difficulty_selector.add_theme_font_size_override("font_size", 16)
	for id in _difficulty_ids:
		_difficulty_selector.add_item(FrontlineLocale.text_for("difficulty." + id))
	_difficulty_selector.item_selected.connect(func(index: int):
		_difficulty_id = _difficulty_ids[clampi(index, 0, _difficulty_ids.size() - 1)]
		_save_settings()
	)
	_difficulty_selector.select(_difficulty_ids.find(_difficulty_id))
	difficulty_column.add_child(_difficulty_selector)

	_mission_briefing = _label("mission.frontier_survey.briefing", 16, Color(0.88, 0.93, 0.88))
	_mission_briefing.name = "MissionBriefing"
	_mission_briefing.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	operation_page.add_child(_mission_briefing)
	_mission_objective = _label("mission.frontier_survey.objective", 15, Color(0.92, 0.82, 0.59))
	_mission_objective.name = "MissionObjective"
	_mission_objective.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	operation_page.add_child(_mission_objective)

	_pages = [region_page, command_page, operation_page]
	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 10)
	content.add_child(footer)
	var manual := _button("menu.manual", false)
	manual.custom_minimum_size = Vector2(140.0, 48.0)
	manual.pressed.connect(open_manual)
	footer.add_child(manual)
	var training := _button("menu.training", false)
	training.name = "InteractiveTrainingButton"
	training.custom_minimum_size = Vector2(170.0, 48.0)
	training.pressed.connect(func():
		ui_sound_requested.emit()
		training_requested.emit()
	)
	footer.add_child(training)
	var sound := _button("menu.sound_on", false)
	sound.name = "SoundButton"
	sound.pressed.connect(func():
		var enabled := not FrontlineAudio.is_enabled()
		sound_changed.emit(enabled)
		sound.text = FrontlineLocale.text_for("menu.sound_on" if enabled else "menu.sound_off")
		ui_sound_requested.emit()
	)
	footer.add_child(sound)
	_back_button = _button("menu.step_back", false)
	_back_button.name = "WizardBackButton"
	_back_button.custom_minimum_size = Vector2(120.0, 48.0)
	_back_button.pressed.connect(_go_back)
	footer.add_child(_back_button)
	_next_button = _button("menu.step_next", true)
	_next_button.name = "WizardNextButton"
	_next_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_next_button.custom_minimum_size = Vector2(0.0, 54.0)
	_next_button.pressed.connect(_advance)
	footer.add_child(_next_button)
	var close := _button("menu.return_home", false)
	close.custom_minimum_size = Vector2(132.0, 48.0)
	close.pressed.connect(func(): visible = false)
	footer.add_child(close)

	var legal_note := _label("menu.offline_note", 12, Color(0.62, 0.78, 0.73))
	legal_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(legal_note)

	var manual_panel := _build_manual_panel()
	manual_panel.name = "ManualPanel"
	add_child(manual_panel)
	manual_panel.visible = false
	_refresh_copy()
	_update_step()
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.25)


func _build_manual_panel() -> PanelContainer:
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -320.0
	panel.offset_right = 320.0
	panel.offset_top = -190.0
	panel.offset_bottom = 190.0
	panel.add_theme_stylebox_override("panel", _panel_style(Color(0.06, 0.13, 0.13, 0.99), 16, Color(0.48, 0.73, 0.66, 0.9)))
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	panel.add_child(column)
	column.add_child(_label("menu.manual_title", 24, Color(0.95, 0.80, 0.56)))
	var help := _label("menu.manual_body", 16, Color(0.91, 0.94, 0.89))
	help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(help)
	var close := _button("menu.close", true)
	close.pressed.connect(func(): panel.visible = false)
	column.add_child(close)
	return panel


func _cycle_map(direction: int) -> void:
	var index := _map_ids.find(_selected_map_id)
	index = (index + direction + _map_ids.size()) % _map_ids.size()
	_selected_map_id = _map_ids[index]
	_save_settings()
	_refresh_copy()


func _select_doctrine(doctrine_id: String) -> void:
	_selected_doctrine_id = doctrine_id
	_save_settings()
	_refresh_copy()


func _mission_changed(index: int) -> void:
	_selected_mission_id = _mission_ids[clampi(index, 0, _mission_ids.size() - 1)]
	_save_settings()
	_refresh_copy()


func _advance() -> void:
	ui_sound_requested.emit()
	if _step < 2:
		_step += 1
		_update_step()
		return
	_save_settings()
	deploy_requested.emit(_selected_mission_id, _selected_map_id, _selected_doctrine_id, _difficulty_id)


func _go_back() -> void:
	if _step > 0:
		_step -= 1
		_update_step()
	else:
		visible = false


func _update_step() -> void:
	for i in range(_pages.size()):
		_pages[i].visible = i == _step
	_step_label.text = FrontlineLocale.text_for(["menu.step_region", "menu.step_command", "menu.step_operation"][_step])
	_step_progress.value = float(_step + 1)
	var subheading := find_child("WizardSubheading", true, false) as Label
	var keys := ["menu.step_region_title", "menu.step_command_title", "menu.step_operation_title"]
	if is_instance_valid(subheading):
		subheading.text = FrontlineLocale.text_for(keys[_step])
	_back_button.visible = _step > 0
	_next_button.text = FrontlineLocale.text_for("menu.step_deploy" if _step == 2 else "menu.step_next")


func _refresh_copy() -> void:
	if is_instance_valid(_map_name_label):
		_map_name_label.text = FrontlineLocale.text_for("map." + _selected_map_id + ".title")
	if is_instance_valid(_map_description):
		_map_description.text = FrontlineLocale.text_for("map." + _selected_map_id + ".description")
	if is_instance_valid(_map_preview):
		_map_preview.call("set_map", _selected_map_id)
	for id in _doctrine_ids:
		var card := _doctrine_buttons.get(id) as Button
		if is_instance_valid(card):
			card.text = FrontlineLocale.text_for("doctrine." + id + ".card")
			card.button_pressed = id == _selected_doctrine_id
	var description := find_child("DoctrineDescription", true, false) as Label
	if is_instance_valid(description):
		description.text = FrontlineLocale.text_for("doctrine." + _selected_doctrine_id + ".description")
	if is_instance_valid(_mission_selector):
		for index in range(_mission_ids.size()):
			_mission_selector.set_item_text(index, FrontlineLocale.text_for("mission." + _mission_ids[index] + ".title"))
		if is_instance_valid(_mission_briefing):
			_mission_briefing.text = FrontlineLocale.text_for("mission." + _selected_mission_id + ".briefing")
		if is_instance_valid(_mission_objective):
			_mission_objective.text = FrontlineLocale.text_for("mission." + _selected_mission_id + ".objective")
	if is_instance_valid(_difficulty_selector):
		for index in range(_difficulty_ids.size()):
			_difficulty_selector.set_item_text(index, FrontlineLocale.text_for("difficulty." + _difficulty_ids[index]))
	if is_instance_valid(_pilot_label):
		_pilot_label.text = FrontlineLocale.text_for("menu.pilot_name") % _pilot_name if not _pilot_name.is_empty() else FrontlineLocale.text_for("menu.pilot_default")


func _apply_language(language: String = "") -> void:
	layout_direction = Control.LAYOUT_DIRECTION_RTL if FrontlineLocale.current_language == "ar" else Control.LAYOUT_DIRECTION_LTR
	_apply_localized_controls(self)
	_refresh_copy()
	_update_step()


func _apply_localized_controls(parent: Node) -> void:
	for child in parent.get_children():
		if (child is Label or child is Button) and child.has_meta("frontline_translation_key"):
			child.text = FrontlineLocale.text_for(String(child.get_meta("frontline_translation_key")))
		_apply_localized_controls(child)


func _resize_layout() -> void:
	var viewport := get_viewport_rect().size
	if is_instance_valid(_panel):
		var width := minf(1220.0, maxf(320.0, viewport.x - 24.0))
		var height := minf(740.0, maxf(260.0, viewport.y - 24.0))
		_panel.offset_left = -width * 0.5
		_panel.offset_right = width * 0.5
		_panel.offset_top = -height * 0.5
		_panel.offset_bottom = height * 0.5
		_panel.custom_minimum_size = Vector2(width, height)
	var region_page := find_child("RegionPage", true, false) as BoxContainer
	if is_instance_valid(region_page):
		region_page.vertical = viewport.x < 700.0
	var preview := find_child("MapPreview", true, false) as Control
	if is_instance_valid(preview):
		preview.custom_minimum_size.y = 164.0 if viewport.y < 480.0 else 210.0


func _label(key: String, size: int, tint: Color) -> Label:
	var label := Label.new()
	label.set_meta("frontline_translation_key", key)
	label.text = FrontlineLocale.text_for(key)
	label.add_theme_font_size_override("font_size", roundi(float(size) * 1.10))
	label.add_theme_color_override("font_color", tint)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return label


func _button(key: String, primary: bool) -> Button:
	var button := Button.new()
	button.set_meta("frontline_translation_key", key)
	button.text = FrontlineLocale.text_for(key)
	button.custom_minimum_size = Vector2(0.0, 54.0)
	button.focus_mode = Control.FOCUS_ALL
	button.add_theme_font_size_override("font_size", 17 if primary else 16)
	button.add_theme_color_override("font_color", Color(0.95, 0.98, 0.93))
	button.add_theme_stylebox_override("normal", _panel_style(Color(0.10, 0.34, 0.31, 0.97) if primary else Color(0.07, 0.17, 0.17, 0.98), 10, Color(0.36, 0.64, 0.57, 0.75)))
	button.add_theme_stylebox_override("hover", _panel_style(Color(0.14, 0.43, 0.37, 1.0) if primary else Color(0.10, 0.25, 0.23, 1.0), 10, Color(0.59, 0.82, 0.71, 0.95)))
	button.add_theme_stylebox_override("pressed", _panel_style(Color(0.07, 0.25, 0.24, 1.0), 10, Color(0.84, 0.68, 0.40, 0.95)))
	button.add_theme_stylebox_override("focus", _panel_style(Color(0.08, 0.23, 0.22, 1.0), 10, Color(0.95, 0.72, 0.39, 1.0)))
	return button


func _panel_style(fill: Color, radius: int, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(radius)
	style.shadow_color = Color(0.0, 0.012, 0.016, 0.36)
	style.shadow_size = 7
	style.shadow_offset = Vector2(0.0, 3.0)
	style.content_margin_left = 14.0
	style.content_margin_right = 14.0
	style.content_margin_top = 9.0
	style.content_margin_bottom = 9.0
	return style
