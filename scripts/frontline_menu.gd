extends Control

signal deploy_requested(mission_id: String, map_id: String, doctrine_id: String, difficulty_id: String)
signal sound_changed(enabled: bool)
signal ui_sound_requested

const SETTINGS_PATH := "user://frontline_settings.cfg"

var _sound_enabled := true
var _pilot_name := ""
var _pilot_label: Label
var _manual_panel: PanelContainer
var _main_panel: PanelContainer
var _main_row: BoxContainer
var _mission_selector: OptionButton
var _map_selector: OptionButton
var _map_description: Label
var _map_preview: Control
var _mission_briefing: Label
var _doctrine_button_group: ButtonGroup
var _doctrine_cards: Dictionary = {}
var _doctrine_description: Label
var _difficulty_selector: OptionButton
var _difficulty_selector_index := 1
var _selected_doctrine_id := "atlas_logistics"
var _difficulty_ids := ["easy", "standard", "advanced"]
var _mission_objective: Label
var _status_dot: ColorRect
var _mission_ids := ["frontier_survey", "relay_belt", "blackout_protocol", "supply_line", "frontier_hold"]
var _map_ids := ["relay_plateau", "frostline", "redstone", "greenbelt", "harbor_district"]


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
	if not is_instance_valid(_manual_panel):
		return
	_manual_panel.visible = true
	var close_button := _manual_panel.find_child("ManualCloseButton", true, false) as Button
	if is_instance_valid(close_button):
		close_button.grab_focus()


func _load_settings() -> void:
	var settings := ConfigFile.new()
	_sound_enabled = FrontlineAudio.is_enabled()
	if settings.load(SETTINGS_PATH) == OK:
		var saved_doctrine := String(settings.get_value("gameplay", "doctrine", "atlas_logistics"))
		_selected_doctrine_id = saved_doctrine if ["atlas_logistics", "northwatch_recon", "bastion_engineering"].has(saved_doctrine) else "atlas_logistics"
		var saved_difficulty := String(settings.get_value("gameplay", "difficulty", "standard"))
		if _difficulty_ids.has(saved_difficulty):
			_difficulty_selector_index = _difficulty_ids.find(saved_difficulty)


func _save_sound_setting() -> void:
	var settings := ConfigFile.new()
	settings.load(SETTINGS_PATH)
	settings.set_value("display", "sound", _sound_enabled)
	settings.save(SETTINGS_PATH)


func _save_gameplay_settings() -> void:
	var settings := ConfigFile.new()
	settings.load(SETTINGS_PATH)
	settings.set_value("gameplay", "doctrine", _selected_doctrine_id)
	settings.set_value("gameplay", "difficulty", _selected_difficulty_id())
	settings.save(SETTINGS_PATH)


func _build_screen() -> void:
	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.004, 0.012, 0.020, 0.78)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(shade)

	var top_line := ColorRect.new()
	top_line.color = Color(0.20, 0.83, 0.87, 0.78)
	top_line.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_line.offset_left = 22.0
	top_line.offset_right = -22.0
	top_line.offset_top = 18.0
	top_line.offset_bottom = 20.0
	top_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(top_line)

	var corner_left := _make_corner_mark(Control.PRESET_TOP_LEFT, 24.0, 25.0)
	var corner_right := _make_corner_mark(Control.PRESET_TOP_RIGHT, -24.0, 25.0)
	add_child(corner_left)
	add_child(corner_right)

	_main_panel = PanelContainer.new()
	_main_panel.name = "MainPanel"
	_main_panel.set_anchors_preset(Control.PRESET_CENTER)
	_main_panel.add_theme_stylebox_override(
		"panel",
		_panel_style(Color(0.012, 0.028, 0.038, 0.975), 24, Color(0.20, 0.60, 0.65, 0.92))
	)
	add_child(_main_panel)

	var main_scroll := ScrollContainer.new()
	main_scroll.name = "MainMenuScroll"
	main_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	main_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	main_scroll.follow_focus = true
	_main_panel.add_child(main_scroll)

	var margins := MarginContainer.new()
	margins.add_theme_constant_override("margin_left", 34)
	margins.add_theme_constant_override("margin_right", 34)
	margins.add_theme_constant_override("margin_top", 26)
	margins.add_theme_constant_override("margin_bottom", 24)
	margins.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main_scroll.add_child(margins)

	var content := VBoxContainer.new()
	content.name = "MenuContent"
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 17)
	margins.add_child(content)

	# Brand header
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 18)
	content.add_child(header)

	var brand_column := VBoxContainer.new()
	brand_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	brand_column.add_theme_constant_override("separation", 1)
	header.add_child(brand_column)

	var eyebrow := _label("menu.eyebrow", 14, Color(0.43, 0.82, 0.83))
	brand_column.add_child(eyebrow)

	var title := _label("menu.title", 64, Color(0.92, 0.97, 0.95))
	title.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.65))
	title.add_theme_constant_override("shadow_offset_x", 2)
	title.add_theme_constant_override("shadow_offset_y", 3)
	brand_column.add_child(title)

	var subtitle := _label("menu.subtitle", 16, Color(0.65, 0.83, 0.82))
	brand_column.add_child(subtitle)
	_pilot_label = _label("menu.pilot_default", 12, Color(0.85, 0.70, 0.44))
	brand_column.add_child(_pilot_label)

	var signal_card := PanelContainer.new()
	signal_card.custom_minimum_size = Vector2(210.0, 72.0)
	signal_card.add_theme_stylebox_override(
		"panel", _panel_style(Color(0.025, 0.075, 0.080, 0.96), 12, Color(0.16, 0.48, 0.50, 0.65))
	)
	header.add_child(signal_card)

	var signal_row := HBoxContainer.new()
	signal_row.add_theme_constant_override("separation", 10)
	signal_row.alignment = BoxContainer.ALIGNMENT_CENTER
	signal_card.add_child(signal_row)

	_status_dot = ColorRect.new()
	_status_dot.custom_minimum_size = Vector2(9.0, 9.0)
	_status_dot.color = Color(0.36, 0.94, 0.74)
	_status_dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	signal_row.add_child(_status_dot)

	var status_label := _label("menu.network_status", 13, Color(0.73, 0.91, 0.85))
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_label.custom_minimum_size = Vector2(138.0, 34.0)
	signal_row.add_child(status_label)

	var pulse := create_tween().set_loops()
	pulse.tween_property(_status_dot, "modulate:a", 0.42, 0.85)
	pulse.tween_property(_status_dot, "modulate:a", 1.0, 0.85)

	var divider := ColorRect.new()
	divider.custom_minimum_size = Vector2(0.0, 1.0)
	divider.color = Color(0.18, 0.46, 0.49, 0.65)
	divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(divider)

	# Mission briefing column and tactical intelligence column.
	_main_row = BoxContainer.new()
	_main_row.vertical = false
	_main_row.add_theme_constant_override("separation", 14)
	_main_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_child(_main_row)

	var mission_panel := PanelContainer.new()
	mission_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mission_panel.size_flags_stretch_ratio = 1.25
	mission_panel.add_theme_stylebox_override(
		"panel", _panel_style(Color(0.025, 0.055, 0.064, 0.98), 15, Color(0.20, 0.48, 0.51, 0.74))
	)
	_main_row.add_child(mission_panel)

	var mission_column := VBoxContainer.new()
	mission_column.add_theme_constant_override("separation", 9)
	mission_panel.add_child(mission_column)

	var mission_heading := _label("menu.operation_select", 15, Color(0.44, 0.85, 0.84))
	mission_column.add_child(mission_heading)

	_mission_selector = OptionButton.new()
	_mission_selector.name = "MissionSelector"
	_mission_selector.custom_minimum_size = Vector2(0.0, 54.0)
	_mission_selector.focus_mode = Control.FOCUS_ALL
	_mission_selector.add_theme_font_size_override("font_size", 15)
	_mission_selector.add_theme_color_override("font_color", Color(0.94, 0.98, 0.96))
	_mission_selector.add_theme_stylebox_override(
		"normal", _panel_style(Color(0.045, 0.14, 0.15, 0.99), 10, Color(0.22, 0.63, 0.64, 0.82))
	)
	_mission_selector.add_theme_stylebox_override(
		"hover", _panel_style(Color(0.065, 0.19, 0.20, 1.0), 10, Color(0.34, 0.76, 0.75, 0.92))
	)
	for mission_id in _mission_ids:
		_mission_selector.add_item(FrontlineLocale.text_for("mission." + mission_id + ".title"))
	_mission_selector.select(0)
	_mission_selector.item_selected.connect(_on_mission_selected)
	mission_column.add_child(_mission_selector)

	var map_heading := _label("menu.map_select", 15, Color(0.44, 0.85, 0.84))
	mission_column.add_child(map_heading)
	_map_selector = OptionButton.new()
	_map_selector.name = "MapSelector"
	_map_selector.custom_minimum_size = Vector2(0.0, 54.0)
	_map_selector.focus_mode = Control.FOCUS_ALL
	_map_selector.add_theme_font_size_override("font_size", 17)
	_map_selector.add_theme_color_override("font_color", Color(0.94, 0.98, 0.96))
	_map_selector.add_theme_stylebox_override("normal", _panel_style(Color(0.045, 0.12, 0.15, 0.99), 10, Color(0.22, 0.63, 0.64, 0.82)))
	_map_selector.add_theme_stylebox_override("hover", _panel_style(Color(0.065, 0.19, 0.20, 1.0), 10, Color(0.34, 0.76, 0.75, 0.92)))
	for map_id in _map_ids:
		_map_selector.add_item(FrontlineLocale.text_for("map." + map_id + ".title"))
	_map_selector.select(0)
	_map_selector.item_selected.connect(_on_map_selected)
	mission_column.add_child(_map_selector)

	_map_description = _label("map.relay_plateau.description", 14, Color(0.73, 0.84, 0.82))
	_map_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_map_description.custom_minimum_size = Vector2(0.0, 42.0)
	mission_column.add_child(_map_description)

	var doctrine_heading := _label("menu.commander_select", 15, Color(0.90, 0.68, 0.40))
	mission_column.add_child(doctrine_heading)

	var doctrine_row := HBoxContainer.new()
	doctrine_row.add_theme_constant_override("separation", 7)
	mission_column.add_child(doctrine_row)
	_doctrine_button_group = ButtonGroup.new()
	_doctrine_button_group.allow_unpress = false
	for doctrine_id in ["atlas_logistics", "northwatch_recon", "bastion_engineering"]:
		var card := Button.new()
		card.name = "Doctrine_" + doctrine_id
		card.toggle_mode = true
		card.button_group = _doctrine_button_group
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.custom_minimum_size = Vector2(0.0, 76.0)
		card.add_theme_font_size_override("font_size", 13)
		card.add_theme_color_override("font_color", Color(0.94, 0.97, 0.93))
		card.add_theme_stylebox_override("normal", _panel_style(Color(0.035, 0.082, 0.095, 0.98), 10, Color(0.18, 0.40, 0.46, 0.82)))
		card.add_theme_stylebox_override("hover", _panel_style(Color(0.075, 0.15, 0.16, 0.99), 10, Color(0.30, 0.64, 0.64, 0.92)))
		card.add_theme_stylebox_override("pressed", _panel_style(Color(0.25, 0.13, 0.075, 0.98), 10, Color(0.90, 0.62, 0.28, 0.98)))
		card.add_theme_stylebox_override("focus", _panel_style(Color(0.07, 0.17, 0.18, 1.0), 10, Color(0.64, 0.88, 0.84, 0.98)))
		card.pressed.connect(_on_doctrine_selected.bind(doctrine_id))
		doctrine_row.add_child(card)
		_doctrine_cards[doctrine_id] = card

	_doctrine_description = _label("doctrine.atlas_logistics.description", 13, Color(0.78, 0.88, 0.83))
	_doctrine_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_doctrine_description.custom_minimum_size = Vector2(0.0, 34.0)
	mission_column.add_child(_doctrine_description)

	var difficulty_row := HBoxContainer.new()
	difficulty_row.add_theme_constant_override("separation", 9)
	mission_column.add_child(difficulty_row)
	var difficulty_heading := _label("menu.ai_difficulty", 14, Color(0.75, 0.86, 0.82))
	difficulty_heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	difficulty_row.add_child(difficulty_heading)
	_difficulty_selector = OptionButton.new()
	_difficulty_selector.name = "AIDifficultySelector"
	_difficulty_selector.custom_minimum_size = Vector2(210.0, 48.0)
	_difficulty_selector.add_theme_font_size_override("font_size", 14)
	_difficulty_selector.add_theme_color_override("font_color", Color(0.94, 0.98, 0.96))
	_difficulty_selector.add_theme_stylebox_override("normal", _panel_style(Color(0.045, 0.12, 0.15, 0.99), 10, Color(0.22, 0.63, 0.64, 0.82)))
	for difficulty_id in _difficulty_ids:
		_difficulty_selector.add_item(FrontlineLocale.text_for("difficulty." + difficulty_id))
	_difficulty_selector.select(_difficulty_selector_index)
	_difficulty_selector.item_selected.connect(_on_difficulty_selected)
	difficulty_row.add_child(_difficulty_selector)

	_mission_briefing = _label("menu.briefing", 16, Color(0.86, 0.92, 0.89))
	_mission_briefing.name = "MissionBriefing"
	_mission_briefing.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_mission_briefing.custom_minimum_size = Vector2(0.0, 72.0)
	mission_column.add_child(_mission_briefing)

	var objective_card := PanelContainer.new()
	objective_card.add_theme_stylebox_override(
		"panel", _panel_style(Color(0.050, 0.085, 0.082, 0.98), 10, Color(0.48, 0.36, 0.20, 0.70))
	)
	mission_column.add_child(objective_card)

	var objective_column := VBoxContainer.new()
	objective_column.add_theme_constant_override("separation", 4)
	objective_card.add_child(objective_column)

	var objective_heading := _label("menu.objective_heading", 13, Color(0.90, 0.68, 0.40))
	objective_column.add_child(objective_heading)

	_mission_objective = _label("menu.objective", 15, Color(0.94, 0.90, 0.79))
	_mission_objective.name = "MissionObjective"
	_mission_objective.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	objective_column.add_child(_mission_objective)

	var stats := HBoxContainer.new()
	stats.add_theme_constant_override("separation", 7)
	mission_column.add_child(stats)
	_add_stat_card(stats, "03", "menu.stat_relays")
	_add_stat_card(stats, "08", "menu.stat_units")
	_add_stat_card(stats, "02", "menu.stat_network")

	var intelligence_panel := PanelContainer.new()
	intelligence_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	intelligence_panel.size_flags_stretch_ratio = 0.82
	intelligence_panel.add_theme_stylebox_override(
		"panel", _panel_style(Color(0.016, 0.041, 0.051, 0.98), 15, Color(0.12, 0.37, 0.43, 0.70))
	)
	_main_row.add_child(intelligence_panel)

	var intel_column := VBoxContainer.new()
	intel_column.add_theme_constant_override("separation", 9)
	intelligence_panel.add_child(intel_column)

	var intel_heading := _label("menu.map_overview", 15, Color(0.43, 0.82, 0.86))
	intel_column.add_child(intel_heading)

	var preview_script = load("res://scripts/frontline_map_preview.gd")
	_map_preview = preview_script.new() as Control
	_map_preview.name = "MapPreview"
	_map_preview.custom_minimum_size = Vector2(0.0, 194.0)
	_map_preview.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	intel_column.add_child(_map_preview)

	var intel_body := _label("menu.map_preview_hint", 14, Color(0.76, 0.87, 0.86))
	intel_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	intel_column.add_child(intel_body)

	var intel_rule := ColorRect.new()
	intel_rule.custom_minimum_size = Vector2(0.0, 1.0)
	intel_rule.color = Color(0.15, 0.40, 0.45, 0.60)
	intel_rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	intel_column.add_child(intel_rule)

	_add_intel_row(intel_column, "menu.intel_one")
	_add_intel_row(intel_column, "menu.intel_two")
	_add_intel_row(intel_column, "menu.intel_three")

	var footer_hint := _label("menu.theatre", 13, Color(0.47, 0.69, 0.69))
	footer_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	intel_column.add_child(footer_hint)

	# Primary deployment action
	var deploy := _button("menu.deploy", true)
	deploy.name = "DeployButton"
	deploy.custom_minimum_size = Vector2(0.0, 56.0)
	deploy.pressed.connect(func():
		ui_sound_requested.emit()
		_save_gameplay_settings()
		deploy_requested.emit(_selected_mission_id(), _selected_map_id(), _selected_doctrine_id, _selected_difficulty_id())
	)
	content.add_child(deploy)

	var utility_row := HBoxContainer.new()
	utility_row.add_theme_constant_override("separation", 8)
	content.add_child(utility_row)

	var manual := _button("menu.manual", false)
	manual.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	manual.pressed.connect(func():
		ui_sound_requested.emit()
		_manual_panel.visible = true
		var close_button := _manual_panel.find_child("ManualCloseButton", true, false) as Button
		if is_instance_valid(close_button):
			close_button.grab_focus()
	)
	utility_row.add_child(manual)

	var sound := _button("menu.sound_on" if _sound_enabled else "menu.sound_off", false)
	sound.name = "SoundButton"
	sound.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sound.pressed.connect(func():
		_sound_enabled = not _sound_enabled
		var sound_key := "menu.sound_on" if _sound_enabled else "menu.sound_off"
		sound.set_meta("frontline_translation_key", sound_key)
		sound.text = FrontlineLocale.text_for(sound_key)
		_save_sound_setting()
		sound_changed.emit(_sound_enabled)
		if _sound_enabled:
			ui_sound_requested.emit()
	)
	utility_row.add_child(sound)

	var english_button := _button("language.english", false)
	english_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	english_button.pressed.connect(func(): FrontlineLocale.set_language("en"))
	utility_row.add_child(english_button)

	var arabic_button := _button("language.arabic", false)
	arabic_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	arabic_button.pressed.connect(func(): FrontlineLocale.set_language("ar"))
	utility_row.add_child(arabic_button)

	var exit_button := _button("menu.exit", false)
	exit_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	exit_button.pressed.connect(func(): get_tree().quit())
	utility_row.add_child(exit_button)

	var build_label := _label("menu.preview", 12, Color(0.43, 0.62, 0.63))
	build_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(build_label)

	_build_manual()
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.32)
	deploy.call_deferred("grab_focus")


func _make_corner_mark(anchor: int, horizontal_offset: float, vertical_offset: float) -> Control:
	var mark := Control.new()
	mark.set_anchors_preset(anchor)
	mark.offset_left = horizontal_offset
	mark.offset_top = vertical_offset
	mark.offset_right = horizontal_offset + 28.0
	mark.offset_bottom = vertical_offset + 28.0
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var line_a := ColorRect.new()
	line_a.color = Color(0.24, 0.72, 0.76, 0.72)
	line_a.position = Vector2.ZERO
	line_a.size = Vector2(28.0, 2.0)
	line_a.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mark.add_child(line_a)
	var line_b := ColorRect.new()
	line_b.color = Color(0.24, 0.72, 0.76, 0.72)
	line_b.position = Vector2.ZERO
	line_b.size = Vector2(2.0, 28.0)
	line_b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mark.add_child(line_b)
	return mark


func _add_stat_card(parent: Container, value: String, key: String) -> void:
	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override(
		"panel", _panel_style(Color(0.027, 0.072, 0.078, 0.96), 9, Color(0.13, 0.39, 0.42, 0.58))
	)
	parent.add_child(card)
	var column := VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 1)
	card.add_child(column)
	var metric := _label(value, 23, Color(0.88, 0.96, 0.92))
	metric.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(metric)
	var caption := _label(key, 12, Color(0.52, 0.74, 0.73))
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(caption)


func _add_intel_row(parent: Container, key: String) -> void:
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", 8)
	parent.add_child(line)
	var marker := ColorRect.new()
	marker.custom_minimum_size = Vector2(4.0, 27.0)
	marker.color = Color(0.28, 0.79, 0.79)
	marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_child(marker)
	var copy := _label(key, 13, Color(0.79, 0.88, 0.85))
	copy.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(copy)


func _build_manual() -> void:
	_manual_panel = PanelContainer.new()
	_manual_panel.name = "ManualPanel"
	_manual_panel.set_anchors_preset(Control.PRESET_CENTER)
	_manual_panel.visible = false
	_manual_panel.add_theme_stylebox_override(
		"panel", _panel_style(Color(0.012, 0.035, 0.045, 0.995), 18, Color(0.20, 0.58, 0.61, 0.92))
	)
	add_child(_manual_panel)

	var manual_scroll := ScrollContainer.new()
	manual_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	manual_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	manual_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	manual_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	manual_scroll.follow_focus = true
	_manual_panel.add_child(manual_scroll)

	var margins := MarginContainer.new()
	margins.add_theme_constant_override("margin_left", 24)
	margins.add_theme_constant_override("margin_right", 24)
	margins.add_theme_constant_override("margin_top", 18)
	margins.add_theme_constant_override("margin_bottom", 18)
	margins.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	manual_scroll.add_child(margins)

	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 13)
	margins.add_child(column)

	var heading := _label("menu.manual", 32, Color(0.45, 0.85, 0.86))
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(heading)

	var body := _label("menu.manual_body", 16, Color(0.85, 0.92, 0.90))
	body.name = "ManualBody"
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_child(body)

	var close := _button("menu.manual.close", true)
	close.name = "ManualCloseButton"
	close.pressed.connect(func():
		ui_sound_requested.emit()
		_manual_panel.visible = false
		var deploy_button := find_child("DeployButton", true, false) as Button
		if is_instance_valid(deploy_button):
			deploy_button.grab_focus()
	)
	column.add_child(close)


func _on_doctrine_selected(doctrine_id: String) -> void:
	_selected_doctrine_id = doctrine_id
	_save_gameplay_settings()
	_refresh_doctrine_copy()


func _on_difficulty_selected(index: int) -> void:
	_difficulty_selector_index = clampi(index, 0, _difficulty_ids.size() - 1)
	_save_gameplay_settings()


func _selected_difficulty_id() -> String:
	return _difficulty_ids[clampi(_difficulty_selector_index, 0, _difficulty_ids.size() - 1)]


func _refresh_doctrine_copy() -> void:
	for doctrine_id in ["atlas_logistics", "northwatch_recon", "bastion_engineering"]:
		var card := _doctrine_cards.get(doctrine_id) as Button
		if is_instance_valid(card):
			card.text = FrontlineLocale.text_for("doctrine." + doctrine_id + ".card")
			card.button_pressed = doctrine_id == _selected_doctrine_id
	if is_instance_valid(_doctrine_description):
		_doctrine_description.text = FrontlineLocale.text_for("doctrine." + _selected_doctrine_id + ".description")
	if is_instance_valid(_difficulty_selector):
		for index in range(_difficulty_ids.size()):
			_difficulty_selector.set_item_text(index, FrontlineLocale.text_for("difficulty." + _difficulty_ids[index]))
	if is_instance_valid(_pilot_label):
		_pilot_label.text = FrontlineLocale.text_for("menu.pilot_name") % _pilot_name if not _pilot_name.is_empty() else FrontlineLocale.text_for("menu.pilot_default")


func _selected_mission_id() -> String:
	if _mission_ids.is_empty() or not is_instance_valid(_mission_selector):
		return "relay_belt"
	return _mission_ids[clampi(_mission_selector.selected, 0, _mission_ids.size() - 1)]


func _selected_map_id() -> String:
	if _map_ids.is_empty() or not is_instance_valid(_map_selector):
		return "relay_plateau"
	return _map_ids[clampi(_map_selector.selected, 0, _map_ids.size() - 1)]


func _on_map_selected(_index: int) -> void:
	_refresh_map_copy()


func _refresh_map_copy() -> void:
	if not is_instance_valid(_map_selector):
		return
	var selected_id := _selected_map_id()
	for index in range(_map_ids.size()):
		_map_selector.set_item_text(index, FrontlineLocale.text_for("map." + _map_ids[index] + ".title"))
	if is_instance_valid(_map_description):
		_map_description.text = FrontlineLocale.text_for("map." + selected_id + ".description")
	if is_instance_valid(_map_preview):
		_map_preview.call("set_map", selected_id)


func _on_mission_selected(_index: int) -> void:
	_refresh_mission_copy()


func _refresh_mission_copy() -> void:
	if not is_instance_valid(_mission_selector):
		return
	var selected_id := _selected_mission_id()
	for index in range(_mission_ids.size()):
		_mission_selector.set_item_text(index, FrontlineLocale.text_for("mission." + _mission_ids[index] + ".title"))
	if is_instance_valid(_mission_briefing):
		_mission_briefing.text = FrontlineLocale.text_for("mission." + selected_id + ".briefing")
	if is_instance_valid(_mission_objective):
		_mission_objective.text = FrontlineLocale.text_for("mission." + selected_id + ".objective")


func _label(value: String, size: int, tint: Color) -> Label:
	var label := Label.new()
	if value.contains("."):
		label.set_meta("frontline_translation_key", value)
		label.text = FrontlineLocale.text_for(value)
	else:
		label.text = value
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", tint)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return label


func _button(value: String, primary: bool) -> Button:
	var button := Button.new()
	if value.contains("."):
		button.set_meta("frontline_translation_key", value)
		button.text = FrontlineLocale.text_for(value)
	else:
		button.text = value
	button.focus_mode = Control.FOCUS_ALL
	button.custom_minimum_size = Vector2(0.0, 52.0)
	button.add_theme_font_size_override("font_size", 17 if primary else 14)
	button.add_theme_color_override("font_color", Color(0.94, 0.98, 0.96))
	button.add_theme_stylebox_override(
		"normal",
		_panel_style(Color(0.05, 0.37, 0.40, 0.98) if primary else Color(0.055, 0.13, 0.15, 0.98), 10, Color(0.21, 0.62, 0.64, 0.74))
	)
	button.add_theme_stylebox_override(
		"hover",
		_panel_style(Color(0.08, 0.48, 0.51, 1.0) if primary else Color(0.08, 0.22, 0.24, 1.0), 10, Color(0.34, 0.78, 0.79, 0.92))
	)
	button.add_theme_stylebox_override(
		"pressed",
		_panel_style(Color(0.03, 0.25, 0.28, 1.0), 10, Color(0.28, 0.67, 0.68, 0.9))
	)
	button.add_theme_stylebox_override(
		"focus",
		_panel_style(Color(0.055, 0.30, 0.32, 1.0), 10, Color(0.74, 0.95, 0.88, 1.0))
	)
	return button


func _panel_style(fill: Color, radius: int, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.border_width_left = 1
	style.border_width_right = 1
	style.border_width_top = 1
	style.border_width_bottom = 1
	style.corner_radius_top_left = radius
	style.corner_radius_top_right = radius
	style.corner_radius_bottom_left = radius
	style.corner_radius_bottom_right = radius
	style.content_margin_left = 17.0
	style.content_margin_right = 17.0
	style.content_margin_top = 12.0
	style.content_margin_bottom = 12.0
	return style


func _resize_layout() -> void:
	var viewport_size := get_viewport_rect().size
	if is_instance_valid(_main_row):
		# Stack briefing cards on narrow landscape phones; keep the two-column command room on desktop.
		_main_row.vertical = viewport_size.x < 900.0
		_main_row.add_theme_constant_override("separation", 10 if viewport_size.x < 900.0 else 14)
	if is_instance_valid(_main_panel):
		var main_width := maxf(320.0, minf(1160.0, viewport_size.x - 32.0))
		var main_height := maxf(300.0, minf(700.0, viewport_size.y - 28.0))
		_main_panel.offset_left = -main_width * 0.5
		_main_panel.offset_right = main_width * 0.5
		_main_panel.offset_top = -main_height * 0.5
		_main_panel.offset_bottom = main_height * 0.5
		_main_panel.custom_minimum_size = Vector2(main_width, main_height)
	if is_instance_valid(_manual_panel):
		var manual_width := maxf(280.0, minf(780.0, viewport_size.x - 36.0))
		var manual_height := maxf(250.0, minf(640.0, viewport_size.y - 36.0))
		_manual_panel.offset_left = -manual_width * 0.5
		_manual_panel.offset_right = manual_width * 0.5
		_manual_panel.offset_top = -manual_height * 0.5
		_manual_panel.offset_bottom = manual_height * 0.5
		_manual_panel.custom_minimum_size = Vector2(manual_width, manual_height)


func _apply_language(_language: String = "") -> void:
	layout_direction = Control.LAYOUT_DIRECTION_RTL if FrontlineLocale.current_language == "ar" else Control.LAYOUT_DIRECTION_LTR
	_apply_localized_controls(self)
	_refresh_mission_copy()
	_refresh_map_copy()
	_refresh_doctrine_copy()


func _apply_localized_controls(parent: Node) -> void:
	for child in parent.get_children():
		if child is Label or child is Button:
			if child.has_meta("frontline_translation_key"):
				child.text = FrontlineLocale.text_for(String(child.get_meta("frontline_translation_key")))
		_apply_localized_controls(child)
