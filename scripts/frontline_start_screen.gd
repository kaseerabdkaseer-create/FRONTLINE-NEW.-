extends Control

signal skirmish_requested
signal continue_requested
signal training_requested
signal sound_changed(enabled: bool)
signal ui_sound_requested
signal profile_confirmed(display_name: String)

const PROFILE_PATH := "user://frontline_player.cfg"
const SAVE_PATH := "user://frontline_save.json"
const MAX_PROFILE_LENGTH := 22

var _profile_name := "Commander"
var _profile_input: LineEdit
var _continue_button: Button
var _feedback: Label
var _settings_screen: Control
var _panel: PanelContainer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_load_profile()
	_build_screen()
	FrontlineLocale.language_changed.connect(_apply_language)
	_apply_language(FrontlineLocale.current_language)
	get_viewport().size_changed.connect(_resize_layout)
	_resize_layout()
	_refresh_continue_availability()


func get_profile_name() -> String:
	return _profile_name


func has_saved_profile() -> bool:
	return not _profile_name.is_empty()


func is_sound_enabled() -> bool:
	return FrontlineAudio.is_enabled()


func _load_profile() -> void:
	var config := ConfigFile.new()
	if config.load(PROFILE_PATH) == OK:
		var saved := String(config.get_value("pilot", "display_name", "Commander")).strip_edges()
		if saved.length() >= 2:
			_profile_name = saved.left(MAX_PROFILE_LENGTH)


func _save_profile() -> bool:
	if not is_instance_valid(_profile_input):
		return false
	var candidate := _profile_input.text.strip_edges()
	if candidate.length() < 2:
		_feedback.text = FrontlineLocale.text_for("start.profile_invalid")
		_feedback.modulate = Color(1.0, 0.68, 0.51)
		return false
	_profile_name = candidate.left(MAX_PROFILE_LENGTH)
	var config := ConfigFile.new()
	config.set_value("pilot", "display_name", _profile_name)
	config.set_value("pilot", "schema_version", 3)
	config.save(PROFILE_PATH)
	_profile_input.text = _profile_name
	_feedback.text = FrontlineLocale.text_for("start.profile_saved")
	_feedback.modulate = Color(0.58, 0.88, 0.71)
	profile_confirmed.emit(_profile_name)
	return true


func _has_saved_progress() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	if not parsed is Dictionary:
		return false
	var version := int(parsed.get("version", 0))
	return version >= 1 and version <= 12 and String(parsed.get("mission_key", "")).length() > 0


func _refresh_continue_availability() -> void:
	if is_instance_valid(_continue_button):
		_continue_button.visible = _has_saved_progress()


func _build_screen() -> void:
	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.93, 0.89, 0.79, 0.20)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)

	var top_rule := ColorRect.new()
	top_rule.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_rule.offset_left = 30.0
	top_rule.offset_right = -30.0
	top_rule.offset_top = 20.0
	top_rule.offset_bottom = 22.0
	top_rule.color = Color(0.78, 0.61, 0.30, 0.92)
	top_rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(top_rule)

	_panel = PanelContainer.new()
	_panel.name = "FrontlineHomePanel"
	_panel.set_anchors_preset(Control.PRESET_CENTER)
	_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.975, 0.958, 0.916, 0.97), 22, Color(0.78, 0.63, 0.36, 0.90)))
	add_child(_panel)

	var scroll := ScrollContainer.new()
	scroll.name = "HomeScroll"
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_panel.add_child(scroll)

	var margins := MarginContainer.new()
	for side in ["left", "right"]:
		margins.add_theme_constant_override("margin_" + side, 26)
	for side in ["top", "bottom"]:
		margins.add_theme_constant_override("margin_" + side, 22)
	margins.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(margins)

	var body := BoxContainer.new()
	body.name = "HomeBody"
	body.add_theme_constant_override("separation", 24)
	margins.add_child(body)

	var brand_column := VBoxContainer.new()
	brand_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	brand_column.alignment = BoxContainer.ALIGNMENT_CENTER
	brand_column.add_theme_constant_override("separation", 12)
	body.add_child(brand_column)

	var icon := TextureRect.new()
	icon.name = "FrontlineHomeIcon"
	icon.texture = load("res://assets/branding/frontline_icon.png") as Texture2D
	icon.custom_minimum_size = Vector2(96.0, 96.0)
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	brand_column.add_child(icon)

	var guide := TextureRect.new()
	guide.name = "FrontlineGuideCharacter"
	guide.texture = load("res://assets/branding/frontline_guide_character.jpg") as Texture2D
	guide.custom_minimum_size = Vector2(250.0, 228.0)
	guide.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	guide.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	guide.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	guide.mouse_filter = Control.MOUSE_FILTER_IGNORE
	brand_column.add_child(guide)

	var guide_caption := _label("start.guide_caption", 12, Color(0.43, 0.48, 0.37))
	guide_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	brand_column.add_child(guide_caption)

	var title := _label("start.title", 42, Color(0.18, 0.23, 0.21))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	brand_column.add_child(title)
	var tagline := _label("start.tagline", 16, Color(0.29, 0.39, 0.34))
	tagline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	brand_column.add_child(tagline)

	var edition := Label.new()
	edition.text = "FIELD COMMAND  •  ANDROID / DESKTOP"
	edition.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	edition.add_theme_font_size_override("font_size", 13)
	edition.add_theme_color_override("font_color", Color(0.64, 0.48, 0.22))
	brand_column.add_child(edition)

	var action_column := VBoxContainer.new()
	action_column.custom_minimum_size = Vector2(330.0, 0.0)
	action_column.add_theme_constant_override("separation", 11)
	body.add_child(action_column)

	var greeting := _label("start.local_profile_title", 17, Color(0.49, 0.39, 0.22))
	action_column.add_child(greeting)

	_profile_input = LineEdit.new()
	_profile_input.name = "LocalProfileName"
	_profile_input.text = _profile_name
	_profile_input.placeholder_text = FrontlineLocale.text_for("start.callsign_placeholder")
	_profile_input.max_length = MAX_PROFILE_LENGTH
	_profile_input.clear_button_enabled = true
	_profile_input.custom_minimum_size = Vector2(0.0, 52.0)
	_profile_input.add_theme_font_size_override("font_size", 18)
	_profile_input.add_theme_color_override("font_color", Color(0.18, 0.23, 0.21))
	_profile_input.add_theme_stylebox_override("normal", _panel_style(Color(0.995, 0.989, 0.965, 1.0), 9, Color(0.78, 0.68, 0.48, 0.84)))
	_profile_input.text_submitted.connect(func(_value: String): _save_profile())
	action_column.add_child(_profile_input)

	var profile_note := _label("start.profile_local_note", 13, Color(0.39, 0.45, 0.39))
	profile_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	action_column.add_child(profile_note)

	var save_profile := _button("start.profile_save", false)
	save_profile.pressed.connect(func():
		ui_sound_requested.emit()
		_save_profile()
	)
	action_column.add_child(save_profile)

	var divider := ColorRect.new()
	divider.custom_minimum_size = Vector2(0.0, 1.0)
	divider.color = Color(0.34, 0.59, 0.52, 0.60)
	action_column.add_child(divider)

	var new_operation := _button("start.new_operation", true)
	new_operation.name = "NewOperationButton"
	new_operation.custom_minimum_size = Vector2(0.0, 72.0)
	new_operation.pressed.connect(func():
		ui_sound_requested.emit()
		if _save_profile():
			skirmish_requested.emit()
	)
	action_column.add_child(new_operation)

	_continue_button = _button("start.continue_game", true)
	_continue_button.name = "ContinueSavedOperationButton"
	_continue_button.custom_minimum_size = Vector2(0.0, 66.0)
	_continue_button.pressed.connect(func():
		ui_sound_requested.emit()
		if _save_profile():
			continue_requested.emit()
	)
	action_column.add_child(_continue_button)

	var lower_row := HBoxContainer.new()
	lower_row.add_theme_constant_override("separation", 8)
	action_column.add_child(lower_row)

	var manual := _button("start.training", false)
	manual.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	manual.pressed.connect(func():
		ui_sound_requested.emit()
		training_requested.emit()
	)
	lower_row.add_child(manual)

	var settings := _button("start.settings", false)
	settings.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	settings.pressed.connect(open_settings)
	lower_row.add_child(settings)

	var language_row := HBoxContainer.new()
	language_row.alignment = BoxContainer.ALIGNMENT_CENTER
	language_row.add_theme_constant_override("separation", 8)
	action_column.add_child(language_row)
	var english := _button("language.english", false)
	english.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	english.pressed.connect(func(): FrontlineLocale.set_language("en"))
	language_row.add_child(english)
	var arabic := _button("language.arabic", false)
	arabic.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	arabic.pressed.connect(func(): FrontlineLocale.set_language("ar"))
	language_row.add_child(arabic)

	_feedback = Label.new()
	_feedback.name = "ProfileFeedback"
	_feedback.text = FrontlineLocale.text_for("start.profile_saved")
	_feedback.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_feedback.add_theme_font_size_override("font_size", 12)
	_feedback.add_theme_color_override("font_color", Color(0.27, 0.43, 0.34))
	action_column.add_child(_feedback)

	var exit_button := _button("start.exit", false)
	exit_button.pressed.connect(func(): get_tree().quit())
	action_column.add_child(exit_button)

	_settings_screen = load("res://scripts/frontline_settings_screen.gd").new() as Control
	_settings_screen.name = "FrontlineSettingsScreen"
	add_child(_settings_screen)
	_settings_screen.connect("sound_requested", func(): ui_sound_requested.emit())

	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.30)


func open_settings() -> void:
	ui_sound_requested.emit()
	if is_instance_valid(_settings_screen):
		_settings_screen.call("open_screen")


func open_legal() -> void:
	_feedback.text = FrontlineLocale.text_for("start.profile_local_note")
	_feedback.modulate = Color(0.34, 0.43, 0.36)


func close_modal() -> void:
	if is_instance_valid(_settings_screen) and _settings_screen.visible:
		_settings_screen.call("close_screen")


func _apply_language(_language: String = "") -> void:
	layout_direction = Control.LAYOUT_DIRECTION_RTL if FrontlineLocale.current_language == "ar" else Control.LAYOUT_DIRECTION_LTR
	_apply_localized_controls(self)
	_refresh_continue_availability()


func _apply_localized_controls(parent: Node) -> void:
	for child in parent.get_children():
		if (child is Label or child is Button) and child.has_meta("frontline_translation_key"):
			child.text = FrontlineLocale.text_for(String(child.get_meta("frontline_translation_key")))
		_apply_localized_controls(child)


func _resize_layout() -> void:
	var viewport := get_viewport_rect().size
	if is_instance_valid(_panel):
		var panel_width := minf(1120.0, maxf(320.0, viewport.x - 26.0))
		var panel_height := minf(620.0, maxf(260.0, viewport.y - 28.0))
		_panel.offset_left = -panel_width * 0.5
		_panel.offset_right = panel_width * 0.5
		_panel.offset_top = -panel_height * 0.5
		_panel.offset_bottom = panel_height * 0.5
		_panel.custom_minimum_size = Vector2(panel_width, panel_height)
	var body := find_child("HomeBody", true, false) as BoxContainer
	if is_instance_valid(body):
		body.vertical = viewport.x < 700.0
		body.add_theme_constant_override("separation", 12 if viewport.x < 700.0 else 24)
	var guide_image := find_child("FrontlineGuideCharacter", true, false) as TextureRect
	if is_instance_valid(guide_image):
		var guide_height := 178.0 if viewport.x < 700.0 else 228.0
		guide_image.custom_minimum_size = Vector2(guide_height * 1.05, guide_height)
	if is_instance_valid(_settings_screen) and _settings_screen.visible:
		_settings_screen.call("resize_to_viewport")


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
	button.add_theme_font_size_override("font_size", 18 if primary else 16)
	button.add_theme_color_override("font_color", Color(0.18, 0.23, 0.21))
	button.add_theme_stylebox_override("normal", _panel_style(Color(0.83, 0.68, 0.39, 1.0) if primary else Color(0.92, 0.89, 0.81, 1.0), 10, Color(0.72, 0.57, 0.30, 0.82)))
	button.add_theme_stylebox_override("hover", _panel_style(Color(0.91, 0.76, 0.46, 1.0) if primary else Color(0.98, 0.96, 0.90, 1.0), 10, Color(0.69, 0.50, 0.22, 1.0)))
	button.add_theme_stylebox_override("pressed", _panel_style(Color(0.77, 0.62, 0.33, 1.0), 10, Color(0.55, 0.40, 0.19, 0.95)))
	button.add_theme_stylebox_override("focus", _panel_style(Color(0.98, 0.95, 0.84, 1.0), 10, Color(0.72, 0.49, 0.19, 1.0)))
	return button


func _panel_style(fill: Color, radius: int, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(radius)
	style.shadow_color = Color(0.24, 0.20, 0.12, 0.16)
	style.shadow_size = 8
	style.shadow_offset = Vector2(0.0, 3.0)
	style.content_margin_left = 15.0
	style.content_margin_right = 15.0
	style.content_margin_top = 10.0
	style.content_margin_bottom = 10.0
	return style
