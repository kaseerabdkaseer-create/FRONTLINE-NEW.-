extends Control

signal skirmish_requested
signal training_requested
signal sound_changed(enabled: bool)
signal ui_sound_requested
signal profile_confirmed(display_name: String)

const PROFILE_PATH := "user://frontline_player.cfg"
const MAX_PROFILE_LENGTH := 22

var _profile_name := ""
var _has_saved_profile := false
var _hero_panel: PanelContainer
var _profile_panel: PanelContainer
var _home_panel: PanelContainer
var _profile_input: LineEdit
var _profile_error: Label
var _home_greeting: Label
var _main_panel: PanelContainer
var _modal_overlay: Control
var _modal_panel: PanelContainer
var _modal_content: VBoxContainer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_load_profile()
	_build_screen()
	FrontlineLocale.language_changed.connect(_apply_language)
	_apply_language(FrontlineLocale.current_language)
	_resize_layout()
	get_viewport().size_changed.connect(_resize_layout)


func get_profile_name() -> String:
	return _profile_name


func has_saved_profile() -> bool:
	return _has_saved_profile


func is_sound_enabled() -> bool:
	return FrontlineAudio.is_enabled()


func _load_profile() -> void:
	var config := ConfigFile.new()
	if config.load(PROFILE_PATH) == OK:
		var saved := String(config.get_value("pilot", "display_name", "Commander")).strip_edges()
		if saved.length() >= 2:
			_profile_name = saved.left(MAX_PROFILE_LENGTH)
			_has_saved_profile = true


func _save_profile(value: String) -> void:
	var config := ConfigFile.new()
	config.set_value("pilot", "display_name", value)
	config.set_value("pilot", "schema_version", 1)
	config.save(PROFILE_PATH)


func _build_screen() -> void:
	var background := ColorRect.new()
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.color = Color(0.012, 0.024, 0.034, 1.0)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)

	var accent := ColorRect.new()
	accent.set_anchors_preset(Control.PRESET_TOP_WIDE)
	accent.offset_left = 24
	accent.offset_right = -24
	accent.offset_top = 17
	accent.offset_bottom = 19
	accent.color = Color(0.61, 0.47, 0.26, 0.92)
	accent.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(accent)

	var panel := PanelContainer.new()
	panel.name = "StartScreenPanel"
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.add_theme_stylebox_override("panel", _panel_style(Color(0.014, 0.034, 0.043, 0.97), 22, Color(0.19, 0.45, 0.49, 0.82)))
	add_child(panel)
	_main_panel = panel

	var scroll := ScrollContainer.new()
	scroll.name = "StartScreenScroll"
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll.follow_focus = true
	panel.add_child(scroll)

	var margins := MarginContainer.new()
	margins.add_theme_constant_override("margin_left", 24)
	margins.add_theme_constant_override("margin_right", 24)
	margins.add_theme_constant_override("margin_top", 20)
	margins.add_theme_constant_override("margin_bottom", 20)
	margins.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(margins)

	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 14)
	margins.add_child(content)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 15)
	content.add_child(header)

	var emblem := TextureRect.new()
	emblem.texture = load("res://assets/branding/frontline_icon.svg") as Texture2D
	emblem.custom_minimum_size = Vector2(68.0, 68.0)
	emblem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	emblem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	emblem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(emblem)

	var brand_column := VBoxContainer.new()
	brand_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	brand_column.alignment = BoxContainer.ALIGNMENT_CENTER
	brand_column.add_child(_label("start.title", 32, Color(0.94, 0.97, 0.92)))
	brand_column.add_child(_label("start.tagline", 13, Color(0.49, 0.77, 0.77)))
	header.add_child(brand_column)

	var local_badge := _label("start.offline_badge", 12, Color(0.83, 0.70, 0.45))
	local_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	header.add_child(local_badge)

	var divider := ColorRect.new()
	divider.custom_minimum_size = Vector2(0.0, 1.0)
	divider.color = Color(0.20, 0.43, 0.46, 0.62)
	divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(divider)

	var body := HBoxContainer.new()
	body.add_theme_constant_override("separation", 14)
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_child(body)

	_profile_panel = PanelContainer.new()
	_profile_panel.name = "LocalProfilePanel"
	_profile_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_profile_panel.size_flags_stretch_ratio = 1.0
	_profile_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.028, 0.064, 0.072, 0.98), 15, Color(0.23, 0.48, 0.48, 0.75)))
	body.add_child(_profile_panel)
	_build_profile_panel()

	_home_panel = PanelContainer.new()
	_home_panel.name = "MainHomePanel"
	_home_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_home_panel.size_flags_stretch_ratio = 1.0
	_home_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.028, 0.064, 0.072, 0.98), 15, Color(0.23, 0.48, 0.48, 0.75)))
	body.add_child(_home_panel)
	_build_home_panel()

	_hero_panel = PanelContainer.new()
	_hero_panel.name = "CommandTheatrePanel"
	var hero_panel := _hero_panel
	hero_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hero_panel.size_flags_stretch_ratio = 1.25
	hero_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.018, 0.043, 0.052, 0.98), 15, Color(0.16, 0.38, 0.42, 0.62)))
	body.add_child(hero_panel)

	var hero_column := VBoxContainer.new()
	hero_column.add_theme_constant_override("separation", 8)
	hero_panel.add_child(hero_column)
	hero_column.add_child(_label("start.theatre_heading", 14, Color(0.87, 0.69, 0.43)))

	var hero := TextureRect.new()
	hero.name = "FrontlineHeroArt"
	if ResourceLoader.exists("res://site/assets/frontline-hero.svg"):
		hero.texture = load("res://site/assets/frontline-hero.svg") as Texture2D
	hero.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hero.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hero.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hero.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hero.custom_minimum_size = Vector2(0.0, 245.0)
	hero.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hero_column.add_child(hero)

	hero_column.add_child(_label("start.theatre_caption", 13, Color(0.69, 0.82, 0.80)))
	hero_column.add_child(_label("start.build_label", 11, Color(0.43, 0.60, 0.61)))

	_build_modal()
	_profile_panel.visible = not _has_saved_profile
	_home_panel.visible = _has_saved_profile
	if _has_saved_profile:
		_home_greeting.text = FrontlineLocale.text_for("start.welcome") % _profile_name


func _build_profile_panel() -> void:
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	_profile_panel.add_child(column)

	column.add_child(_label("start.local_profile_title", 15, Color(0.87, 0.69, 0.43)))
	column.add_child(_label("start.local_profile_body", 14, Color(0.80, 0.88, 0.85)))

	var name_label := _label("start.callsign", 13, Color(0.53, 0.80, 0.79))
	column.add_child(name_label)
	_profile_input = LineEdit.new()
	_profile_input.name = "LocalProfileName"
	_profile_input.text = _profile_name
	_profile_input.set_meta("frontline_placeholder_translation_key", "start.callsign_placeholder")
	_profile_input.placeholder_text = FrontlineLocale.text_for("start.callsign_placeholder")
	_profile_input.custom_minimum_size = Vector2(0.0, 54.0)
	_profile_input.max_length = MAX_PROFILE_LENGTH
	_profile_input.clear_button_enabled = true
	_profile_input.focus_mode = Control.FOCUS_ALL
	_profile_input.add_theme_font_size_override("font_size", 18)
	_profile_input.add_theme_color_override("font_color", Color(0.94, 0.97, 0.92))
	_profile_input.add_theme_stylebox_override("normal", _panel_style(Color(0.016, 0.043, 0.052, 1.0), 9, Color(0.21, 0.51, 0.54, 0.75)))
	_profile_input.text_submitted.connect(func(_value: String): _continue_profile())
	column.add_child(_profile_input)

	_profile_error = _label("start.local_only_note", 12, Color(0.68, 0.78, 0.75))
	_profile_error.name = "ProfileFeedback"
	_profile_error.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_profile_error)

	var continue_button := _button("start.continue", true)
	continue_button.name = "ContinueLocalProfileButton"
	continue_button.pressed.connect(_continue_profile)
	column.add_child(continue_button)

	var legal_hint := _label("start.profile_legal_hint", 11, Color(0.48, 0.65, 0.66))
	legal_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(legal_hint)

	var legal_button := _button("start.privacy_terms", false)
	legal_button.pressed.connect(open_legal)
	column.add_child(legal_button)


func _build_home_panel() -> void:
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	_home_panel.add_child(column)

	column.add_child(_label("start.command_access", 14, Color(0.86, 0.68, 0.41)))
	_home_greeting = Label.new()
	_home_greeting.name = "PilotGreeting"
	_home_greeting.add_theme_font_size_override("font_size", 24)
	_home_greeting.add_theme_color_override("font_color", Color(0.94, 0.97, 0.92))
	column.add_child(_home_greeting)
	column.add_child(_label("start.home_hint", 13, Color(0.70, 0.84, 0.81)))

	var play := _button("start.new_skirmish", true)
	play.name = "NewSkirmishButton"
	play.pressed.connect(func():
		ui_sound_requested.emit()
		skirmish_requested.emit()
	)
	column.add_child(play)

	var training := _button("start.training", false)
	training.name = "TrainingButton"
	training.pressed.connect(func():
		ui_sound_requested.emit()
		training_requested.emit()
	)
	column.add_child(training)

	var settings := _button("start.settings", false)
	settings.name = "SettingsButton"
	settings.pressed.connect(func():
		ui_sound_requested.emit()
		open_settings()
	)
	column.add_child(settings)

	var legal := _button("start.privacy_terms", false)
	legal.name = "PrivacyTermsButton"
	legal.pressed.connect(func():
		ui_sound_requested.emit()
		open_legal()
	)
	column.add_child(legal)

	var utility := HBoxContainer.new()
	utility.add_theme_constant_override("separation", 7)
	column.add_child(utility)

	var switch := _button("start.switch_pilot", false)
	switch.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	switch.pressed.connect(func():
		ui_sound_requested.emit()
		_home_panel.visible = false
		_profile_panel.visible = true
		_profile_input.grab_focus()
	)
	utility.add_child(switch)

	var exit_button := _button("start.exit", false)
	exit_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	exit_button.pressed.connect(func():
		ui_sound_requested.emit()
		get_tree().quit()
	)
	utility.add_child(exit_button)


func _continue_profile() -> void:
	var value := _profile_input.text.strip_edges()
	if value.length() < 2:
		_profile_error.text = FrontlineLocale.text_for("start.profile_invalid")
		_profile_error.add_theme_color_override("font_color", Color(0.96, 0.60, 0.43))
		_profile_input.grab_focus()
		return
	_profile_name = value.left(MAX_PROFILE_LENGTH)
	_save_profile(_profile_name)
	profile_confirmed.emit(_profile_name)
	ui_sound_requested.emit()
	_profile_error.text = FrontlineLocale.text_for("start.profile_saved")
	_profile_error.add_theme_color_override("font_color", Color(0.50, 0.86, 0.69))
	_home_greeting.text = FrontlineLocale.text_for("start.welcome") % _profile_name
	_profile_panel.visible = false
	_home_panel.visible = true
	var button := find_child("NewSkirmishButton", true, false) as Button
	if is_instance_valid(button):
		button.grab_focus()


func _build_modal() -> void:
	_modal_overlay = Control.new()
	_modal_overlay.name = "StartScreenModal"
	_modal_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_modal_overlay.visible = false
	_modal_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_modal_overlay)

	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.002, 0.008, 0.014, 0.82)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	_modal_overlay.add_child(shade)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_modal_overlay.add_child(center)

	_modal_panel = PanelContainer.new()
	_modal_panel.name = "StartModalPanel"
	_modal_panel.custom_minimum_size = Vector2(0.0, 0.0)
	_modal_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.015, 0.038, 0.048, 0.995), 18, Color(0.29, 0.58, 0.56, 0.86)))
	center.add_child(_modal_panel)

	var margins := MarginContainer.new()
	for side in ["left", "right"]:
		margins.add_theme_constant_override("margin_" + side, 22)
	for side in ["top", "bottom"]:
		margins.add_theme_constant_override("margin_" + side, 18)
	_modal_panel.add_child(margins)

	_modal_content = VBoxContainer.new()
	_modal_content.add_theme_constant_override("separation", 11)
	margins.add_child(_modal_content)


func open_settings() -> void:
	_show_modal("start.settings_title")
	var volume_title := _label("start.audio_heading", 14, Color(0.87, 0.69, 0.43))
	_modal_content.add_child(volume_title)
	_add_volume_slider("start.master_volume", FrontlineAudio.get_master_volume(), FrontlineAudio.set_master_volume)
	_add_volume_slider("start.music_volume", FrontlineAudio.get_music_volume(), FrontlineAudio.set_music_volume)
	_add_volume_slider("start.effects_volume", FrontlineAudio.get_effects_volume(), FrontlineAudio.set_effects_volume)

	var sound_toggle := CheckButton.new()
	sound_toggle.set_meta("frontline_translation_key", "start.sound_enabled")
	sound_toggle.text = FrontlineLocale.text_for("start.sound_enabled")
	sound_toggle.button_pressed = FrontlineAudio.is_enabled()
	sound_toggle.focus_mode = Control.FOCUS_ALL
	sound_toggle.toggled.connect(func(enabled: bool):
		FrontlineAudio.set_enabled(enabled)
		sound_changed.emit(enabled)
	)
	_modal_content.add_child(sound_toggle)

	var language_row := HBoxContainer.new()
	language_row.add_theme_constant_override("separation", 8)
	_modal_content.add_child(language_row)
	var english := _button("language.english", false)
	english.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	english.pressed.connect(func(): FrontlineLocale.set_language("en"))
	language_row.add_child(english)
	var arabic := _button("language.arabic", false)
	arabic.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	arabic.pressed.connect(func(): FrontlineLocale.set_language("ar"))
	language_row.add_child(arabic)
	_add_modal_close()


func _add_volume_slider(key: String, current_value: float, setter: Callable) -> void:
	var row := VBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	_modal_content.add_child(row)
	var title := _label(key, 13, Color(0.76, 0.86, 0.83))
	row.add_child(title)
	var slider := HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.01
	slider.value = current_value
	slider.custom_minimum_size = Vector2(0.0, 32.0)
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.value_changed.connect(func(value: float): setter.call(value))
	row.add_child(slider)


func open_legal() -> void:
	_show_modal("start.privacy_terms")
	var tabs := TabContainer.new()
	tabs.name = "LegalTabs"
	tabs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_modal_content.add_child(tabs)

	var privacy_scroll := ScrollContainer.new()
	privacy_scroll.name = "PrivacyTab"
	privacy_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	tabs.add_child(privacy_scroll)
	tabs.set_tab_title(0, FrontlineLocale.text_for("start.privacy_tab"))
	var privacy_text := _label("start.privacy_body", 14, Color(0.83, 0.90, 0.87))
	privacy_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	privacy_text.custom_minimum_size = Vector2(0.0, 480.0)
	privacy_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	privacy_scroll.add_child(privacy_text)

	var terms_scroll := ScrollContainer.new()
	terms_scroll.name = "TermsTab"
	terms_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	tabs.add_child(terms_scroll)
	tabs.set_tab_title(1, FrontlineLocale.text_for("start.terms_tab"))
	var terms_text := _label("start.terms_body", 14, Color(0.83, 0.90, 0.87))
	terms_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	terms_text.custom_minimum_size = Vector2(0.0, 480.0)
	terms_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	terms_scroll.add_child(terms_text)

	_add_modal_close()


func _show_modal(title_key: String) -> void:
	for child in _modal_content.get_children():
		child.queue_free()
	var heading_row := HBoxContainer.new()
	_modal_content.add_child(heading_row)
	var heading := _label(title_key, 21, Color(0.94, 0.97, 0.91))
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading_row.add_child(heading)
	_modal_overlay.visible = true
	_resize_layout()


func _add_modal_close() -> void:
	var close := _button("start.close", true)
	close.pressed.connect(func():
		ui_sound_requested.emit()
		_modal_overlay.visible = false
	)
	_modal_content.add_child(close)
	close.call_deferred("grab_focus")


func close_modal() -> void:
	_modal_overlay.visible = false


func _apply_language(_language: String = "") -> void:
	layout_direction = Control.LAYOUT_DIRECTION_RTL if FrontlineLocale.current_language == "ar" else Control.LAYOUT_DIRECTION_LTR
	_apply_localized_controls(self)
	if is_instance_valid(_home_greeting) and not _profile_name.is_empty():
		_home_greeting.text = FrontlineLocale.text_for("start.welcome") % _profile_name
	var legal_tabs := find_child("LegalTabs", true, false) as TabContainer
	if is_instance_valid(legal_tabs) and legal_tabs.get_tab_count() >= 2:
		legal_tabs.set_tab_title(0, FrontlineLocale.text_for("start.privacy_tab"))
		legal_tabs.set_tab_title(1, FrontlineLocale.text_for("start.terms_tab"))


func _apply_localized_controls(parent: Node) -> void:
	for child in parent.get_children():
		if (child is Label or child is Button or child is CheckButton) and child.has_meta("frontline_translation_key"):
			child.text = FrontlineLocale.text_for(String(child.get_meta("frontline_translation_key")))
		if child is LineEdit and child.has_meta("frontline_placeholder_translation_key"):
			child.placeholder_text = FrontlineLocale.text_for(String(child.get_meta("frontline_placeholder_translation_key")))
		_apply_localized_controls(child)


func _label(key: String, size: int, tint: Color) -> Label:
	var label := Label.new()
	label.set_meta("frontline_translation_key", key)
	label.text = FrontlineLocale.text_for(key)
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", tint)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return label


func _button(key: String, primary: bool) -> Button:
	var button := Button.new()
	button.set_meta("frontline_translation_key", key)
	button.text = FrontlineLocale.text_for(key)
	button.custom_minimum_size = Vector2(0.0, 50.0)
	button.focus_mode = Control.FOCUS_ALL
	button.add_theme_font_size_override("font_size", 15 if primary else 13)
	button.add_theme_color_override("font_color", Color(0.94, 0.97, 0.92))
	button.add_theme_stylebox_override("normal", _panel_style(Color(0.08, 0.31, 0.32, 0.98) if primary else Color(0.045, 0.12, 0.14, 0.98), 9, Color(0.27, 0.56, 0.57, 0.66)))
	button.add_theme_stylebox_override("hover", _panel_style(Color(0.12, 0.43, 0.43, 1.0) if primary else Color(0.08, 0.20, 0.22, 1.0), 9, Color(0.42, 0.75, 0.72, 0.9)))
	button.add_theme_stylebox_override("pressed", _panel_style(Color(0.05, 0.24, 0.26, 1.0), 9, Color(0.35, 0.65, 0.62, 0.9)))
	button.add_theme_stylebox_override("focus", _panel_style(Color(0.075, 0.19, 0.20, 1.0), 9, Color(0.90, 0.76, 0.47, 0.95)))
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
	style.content_margin_left = 16.0
	style.content_margin_right = 16.0
	style.content_margin_top = 12.0
	style.content_margin_bottom = 12.0
	return style


func _resize_layout() -> void:
	var viewport_size := get_viewport_rect().size
	if is_instance_valid(_main_panel):
		var panel_width := maxf(320.0, minf(1160.0, viewport_size.x - 26.0))
		var panel_height := maxf(280.0, minf(660.0, viewport_size.y - 24.0))
		_main_panel.offset_left = -panel_width * 0.5
		_main_panel.offset_right = panel_width * 0.5
		_main_panel.offset_top = -panel_height * 0.5
		_main_panel.offset_bottom = panel_height * 0.5
		_main_panel.custom_minimum_size = Vector2(panel_width, panel_height)
	if is_instance_valid(_modal_panel):
		var modal_width := maxf(290.0, minf(820.0, viewport_size.x - 36.0))
		var modal_height := maxf(250.0, minf(590.0, viewport_size.y - 32.0))
		_modal_panel.custom_minimum_size = Vector2(modal_width, modal_height)
	if is_instance_valid(_hero_panel):
		_hero_panel.visible = viewport_size.x >= 900.0
	if is_instance_valid(_profile_panel):
		_profile_panel.size_flags_stretch_ratio = 1.0 if viewport_size.x < 900.0 else 1.0
	if is_instance_valid(_home_panel):
		_home_panel.size_flags_stretch_ratio = 1.0 if viewport_size.x < 900.0 else 1.0
