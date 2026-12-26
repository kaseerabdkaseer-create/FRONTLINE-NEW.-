extends Control

signal closed
signal legal_requested
signal sound_requested

const PANEL_FILL := Color(0.035, 0.085, 0.080, 0.985)
const PANEL_BORDER := Color(0.28, 0.51, 0.53, 0.72)
const TEXT_MAIN := Color(0.91, 0.95, 0.92)
const TEXT_MUTED := Color(0.60, 0.72, 0.71)
const ACCENT := Color(0.39, 0.83, 0.80)
const AMBER := Color(0.85, 0.67, 0.42)

var _frame: PanelContainer
var _page_host: Control
var _page_title: Label
var _page_description: Label
var _pages: Dictionary = {}
var _nav_buttons: Dictionary = {}
var _active_page := "audio"
var _is_rebuilding := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_shell()
	_build_pages()
	_show_page("audio")
	visible = false
	get_viewport().size_changed.connect(resize_to_viewport)
	FrontlineLocale.language_changed.connect(_on_language_changed)


func open_screen() -> void:
	visible = true
	_show_page(_active_page)
	resize_to_viewport()
	modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 1.0, 0.18)
	_focus_active_navigation()


func close_screen() -> void:
	if not visible:
		return
	sound_requested.emit()
	visible = false
	closed.emit()


func _build_shell() -> void:
	var shade := ColorRect.new()
	shade.name = "SettingsShade"
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.020, 0.052, 0.047, 0.76)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(shade)

	_frame = PanelContainer.new()
	_frame.name = "SettingsFrame"
	_frame.set_anchors_preset(Control.PRESET_CENTER)
	_frame.add_theme_stylebox_override("panel", _panel_style(PANEL_FILL, 18, PANEL_BORDER))
	add_child(_frame)

	var outer := MarginContainer.new()
	for side in ["left", "right"]:
		outer.add_theme_constant_override("margin_" + side, 22)
	for side in ["top", "bottom"]:
		outer.add_theme_constant_override("margin_" + side, 18)
	_frame.add_child(outer)

	var root_column := VBoxContainer.new()
	root_column.add_theme_constant_override("separation", 13)
	outer.add_child(root_column)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	root_column.add_child(header)

	var brand := VBoxContainer.new()
	brand.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	brand.add_child(_label("settings.title", 24, TEXT_MAIN))
	brand.add_child(_label("settings.subtitle", 10, ACCENT))
	header.add_child(brand)

	var commander := _label("settings.local_profile", 11, AMBER)
	commander.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	header.add_child(commander)

	var close := _button("settings.close", true)
	close.name = "SettingsCloseButton"
	close.custom_minimum_size = Vector2(116.0, 44.0)
	close.pressed.connect(close_screen)
	header.add_child(close)

	var rule := ColorRect.new()
	rule.custom_minimum_size = Vector2(0.0, 1.0)
	rule.color = Color(0.31, 0.58, 0.58, 0.48)
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_column.add_child(rule)

	var body := HBoxContainer.new()
	body.name = "SettingsBody"
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 16)
	root_column.add_child(body)

	var sidebar := PanelContainer.new()
	sidebar.name = "SettingsSidebar"
	sidebar.custom_minimum_size = Vector2(176.0, 0.0)
	sidebar.add_theme_stylebox_override("panel", _panel_style(Color(0.055, 0.105, 0.098, 0.96), 12, Color(0.19, 0.39, 0.42, 0.55)))
	body.add_child(sidebar)

	var sidebar_column := VBoxContainer.new()
	sidebar_column.add_theme_constant_override("separation", 8)
	sidebar.add_child(sidebar_column)
	sidebar_column.add_child(_label("settings.categories", 11, AMBER))
	_add_navigation(sidebar_column, "audio", "settings.tab_audio")
	_add_navigation(sidebar_column, "display", "settings.tab_display")
	_add_navigation(sidebar_column, "controls", "settings.tab_controls")
	_add_navigation(sidebar_column, "language", "settings.tab_language")
	var sidebar_spacer := Control.new()
	sidebar_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sidebar_column.add_child(sidebar_spacer)
	var reset := _button("settings.restore", false)
	reset.name = "RestoreSettingsButton"
	reset.custom_minimum_size.y = 46.0
	reset.pressed.connect(_restore_defaults)
	sidebar_column.add_child(reset)

	var detail := VBoxContainer.new()
	detail.name = "SettingsDetail"
	detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail.size_flags_vertical = Control.SIZE_EXPAND_FILL
	detail.add_theme_constant_override("separation", 10)
	body.add_child(detail)

	_page_title = _label("settings.tab_audio", 19, TEXT_MAIN)
	detail.add_child(_page_title)
	_page_description = _label("settings.audio_description", 12, TEXT_MUTED)
	_page_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail.add_child(_page_description)

	var detail_rule := ColorRect.new()
	detail_rule.custom_minimum_size = Vector2(0.0, 1.0)
	detail_rule.color = Color(0.25, 0.45, 0.47, 0.42)
	detail_rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	detail.add_child(detail_rule)

	_page_host = Control.new()
	_page_host.name = "SettingsPages"
	_page_host.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_page_host.size_flags_vertical = Control.SIZE_EXPAND_FILL
	detail.add_child(_page_host)

	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 10)
	root_column.add_child(footer)
	var footer_note := _label("settings.saved_automatically", 10, TEXT_MUTED)
	footer_note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(footer_note)
	var legal := _button("settings.privacy_terms", false)
	legal.custom_minimum_size = Vector2(190.0, 42.0)
	legal.pressed.connect(legal_requested.emit)
	footer.add_child(legal)
	var done := _button("settings.done", true)
	done.custom_minimum_size = Vector2(128.0, 42.0)
	done.pressed.connect(close_screen)
	footer.add_child(done)


func _add_navigation(parent: VBoxContainer, page_key: String, translation_key: String) -> void:
	var button := _button(translation_key, false)
	button.name = "SettingsNav_" + page_key.capitalize()
	button.toggle_mode = true
	button.custom_minimum_size = Vector2(0.0, 48.0)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.pressed.connect(func(): _show_page(page_key))
	parent.add_child(button)
	_nav_buttons[page_key] = button


func _build_pages() -> void:
	if _is_rebuilding:
		return
	_is_rebuilding = true
	for child in _page_host.get_children():
		child.queue_free()
	_pages.clear()
	_build_audio_page()
	_build_display_page()
	_build_controls_page()
	_build_language_page()
	_is_rebuilding = false


func _new_page(page_key: String) -> VBoxContainer:
	var scroll := ScrollContainer.new()
	scroll.name = "SettingsPage" + page_key.capitalize()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_page_host.add_child(scroll)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 13)
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(content)
	_pages[page_key] = scroll
	return content


func _build_audio_page() -> void:
	var page := _new_page("audio")
	page.add_child(_section_heading("settings.audio_mix"))
	_add_audio_slider(page, "settings.master_volume", FrontlineAudio.get_master_volume(), FrontlineAudio.set_master_volume)
	_add_audio_slider(page, "settings.music_volume", FrontlineAudio.get_music_volume(), FrontlineAudio.set_music_volume)
	_add_audio_slider(page, "settings.effects_volume", FrontlineAudio.get_effects_volume(), FrontlineAudio.set_effects_volume)
	var enabled := _toggle("settings.sound_enabled", FrontlineAudio.is_enabled())
	enabled.name = "AudioEnabledToggle"
	enabled.toggled.connect(func(value: bool):
		FrontlineAudio.set_enabled(value)
		sound_requested.emit()
	)
	page.add_child(enabled)
	var test_button := _button("settings.test_sound", false)
	test_button.custom_minimum_size = Vector2(0.0, 48.0)
	test_button.pressed.connect(func():
		FrontlineAudio.play_ui_confirm()
	)
	page.add_child(test_button)
	page.add_child(_label("settings.audio_note", 11, TEXT_MUTED))


func _build_display_page() -> void:
	var page := _new_page("display")
	page.add_child(_section_heading("settings.graphics_quality"))
	var quality_row := HBoxContainer.new()
	quality_row.add_theme_constant_override("separation", 8)
	page.add_child(quality_row)
	var quality_options := [
		["settings.quality_low", "low"],
		["settings.quality_medium", "medium"],
		["settings.quality_high", "high"]
	]
	var current_quality := String(FrontlinePreferences.get_setting("graphics_quality", "medium"))
	for option in quality_options:
		var button := _button(String(option[0]), current_quality == String(option[1]))
		button.toggle_mode = true
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.custom_minimum_size.y = 52.0
		button.set_meta("quality_value", String(option[1]))
		button.pressed.connect(_on_quality_selected.bind(String(option[1])))
		quality_row.add_child(button)

	page.add_child(_label("settings.graphics_note", 11, TEXT_MUTED))
	if FrontlinePreferences.is_mobile_platform():
		page.add_child(_info_card("settings.mobile_display", "settings.mobile_display_note"))
	else:
		page.add_child(_section_heading("settings.window_options"))
		var fullscreen := _toggle("settings.fullscreen", bool(FrontlinePreferences.get_setting("fullscreen", false)))
		fullscreen.name = "FullscreenToggle"
		fullscreen.toggled.connect(func(value: bool): FrontlinePreferences.set_setting("fullscreen", value))
		page.add_child(fullscreen)
		var vsync := _toggle("settings.vsync", bool(FrontlinePreferences.get_setting("vsync", true)))
		vsync.name = "VSyncToggle"
		vsync.toggled.connect(func(value: bool): FrontlinePreferences.set_setting("vsync", value))
		page.add_child(vsync)


func _build_controls_page() -> void:
	var page := _new_page("controls")
	page.add_child(_section_heading("settings.camera"))
	var speed_setter := func(value: float) -> void:
		FrontlinePreferences.set_setting("camera_speed", value)
	_add_preference_slider(page, "settings.camera_speed", 0.5, 2.0, 0.1, float(FrontlinePreferences.get_setting("camera_speed", 1.0)), speed_setter, true)
	var edge := _toggle("settings.edge_scroll", bool(FrontlinePreferences.get_setting("edge_scroll", true)))
	edge.name = "EdgeScrollToggle"
	edge.toggled.connect(func(value: bool): FrontlinePreferences.set_setting("edge_scroll", value))
	edge.disabled = FrontlinePreferences.is_mobile_platform()
	page.add_child(edge)
	page.add_child(_section_heading("settings.keyboard_controls"))
	page.add_child(_info_card("settings.select_units", "settings.select_units_note"))
	page.add_child(_info_card("settings.issue_orders", "settings.issue_orders_note"))
	page.add_child(_info_card("settings.camera_controls", "settings.camera_controls_note"))
	page.add_child(_section_heading("settings.touch_controls"))
	page.add_child(_info_card("settings.touch_select", "settings.touch_select_note"))
	page.add_child(_info_card("settings.touch_camera", "settings.touch_camera_note"))


func _build_language_page() -> void:
	var page := _new_page("language")
	page.add_child(_section_heading("settings.language"))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	page.add_child(row)
	var english := _button("language.english", FrontlineLocale.current_language == "en")
	english.toggle_mode = true
	english.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	english.custom_minimum_size.y = 54.0
	english.pressed.connect(func(): FrontlineLocale.set_language("en"))
	row.add_child(english)
	var arabic := _button("language.arabic", FrontlineLocale.current_language == "ar")
	arabic.toggle_mode = true
	arabic.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	arabic.custom_minimum_size.y = 54.0
	arabic.pressed.connect(func(): FrontlineLocale.set_language("ar"))
	row.add_child(arabic)
	page.add_child(_info_card("settings.local_profile", "settings.local_profile_note"))
	var legal := _button("settings.privacy_terms", false)
	legal.custom_minimum_size.y = 48.0
	legal.pressed.connect(legal_requested.emit)
	page.add_child(legal)


func _add_audio_slider(parent: VBoxContainer, title_key: String, current_value: float, setter: Callable) -> void:
	_add_preference_slider(parent, title_key, 0.0, 1.0, 0.01, current_value, setter, false)


func _add_preference_slider(parent: VBoxContainer, title_key: String, minimum: float, maximum: float, step: float, current: float, setter: Callable, show_multiplier: bool) -> void:
	var row := VBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	parent.add_child(row)
	var heading := HBoxContainer.new()
	heading.add_theme_constant_override("separation", 8)
	row.add_child(heading)
	var label := _label(title_key, 12, TEXT_MAIN)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_child(label)
	var value_label := Label.new()
	value_label.name = "Value_" + title_key.get_file().replace(".", "_")
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	value_label.add_theme_font_size_override("font_size", 11)
	value_label.add_theme_color_override("font_color", ACCENT)
	heading.add_child(value_label)
	var slider := HSlider.new()
	slider.name = "Slider_" + title_key.get_file().replace(".", "_")
	slider.min_value = minimum
	slider.max_value = maximum
	slider.step = step
	slider.value = current
	slider.custom_minimum_size = Vector2(0.0, 38.0)
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.focus_mode = Control.FOCUS_ALL
	_update_slider_label(value_label, current, show_multiplier)
	slider.value_changed.connect(func(value: float):
		setter.call(value)
		_update_slider_label(value_label, value, show_multiplier)
	)
	row.add_child(slider)


func _update_slider_label(label: Label, value: float, show_multiplier: bool) -> void:
	label.text = "%.1fx" % value if show_multiplier else "%d%%" % int(round(value * 100.0))


func _section_heading(key: String) -> Label:
	var heading := _label(key, 14, AMBER)
	heading.custom_minimum_size.y = 32.0
	return heading


func _info_card(title_key: String, description_key: String) -> PanelContainer:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", _panel_style(Color(0.024, 0.054, 0.063, 0.96), 10, Color(0.19, 0.37, 0.40, 0.48)))
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 2)
	card.add_child(column)
	column.add_child(_label(title_key, 12, TEXT_MAIN))
	var detail := _label(description_key, 11, TEXT_MUTED)
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(detail)
	return card


func _toggle(key: String, current_value: bool) -> CheckButton:
	var toggle := CheckButton.new()
	toggle.set_meta("frontline_translation_key", key)
	toggle.text = FrontlineLocale.text_for(key)
	toggle.button_pressed = current_value
	toggle.focus_mode = Control.FOCUS_ALL
	toggle.custom_minimum_size.y = 44.0
	toggle.add_theme_color_override("font_color", TEXT_MAIN)
	toggle.add_theme_font_size_override("font_size", 13)
	return toggle


func _button(key: String, primary: bool) -> Button:
	var button := Button.new()
	button.set_meta("frontline_translation_key", key)
	button.text = FrontlineLocale.text_for(key)
	button.custom_minimum_size = Vector2(0.0, 46.0)
	button.focus_mode = Control.FOCUS_ALL
	button.add_theme_font_size_override("font_size", 12)
	button.add_theme_color_override("font_color", TEXT_MAIN)
	button.add_theme_stylebox_override("normal", _panel_style(Color(0.07, 0.20, 0.21, 0.98) if primary else Color(0.035, 0.085, 0.097, 0.98), 9, Color(0.28, 0.55, 0.55, 0.66)))
	button.add_theme_stylebox_override("hover", _panel_style(Color(0.11, 0.31, 0.31, 1.0), 9, ACCENT))
	button.add_theme_stylebox_override("pressed", _panel_style(Color(0.04, 0.16, 0.18, 1.0), 9, AMBER))
	button.add_theme_stylebox_override("focus", _panel_style(Color(0.05, 0.17, 0.18, 1.0), 9, AMBER))
	return button


func _label(key: String, font_size: int, tint: Color) -> Label:
	var label := Label.new()
	label.set_meta("frontline_translation_key", key)
	label.text = FrontlineLocale.text_for(key)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", tint)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return label


func _show_page(key: String) -> void:
	if not _pages.has(key):
		return
	_active_page = key
	for page_key in _pages:
		(_pages[page_key] as Control).visible = page_key == key
	for page_key in _nav_buttons:
		(_nav_buttons[page_key] as Button).button_pressed = page_key == key
	var title_key := "settings.tab_" + key
	var description_key := "settings." + key + "_description"
	_page_title.text = FrontlineLocale.text_for(title_key)
	_page_description.text = FrontlineLocale.text_for(description_key)
	_focus_active_navigation()


func _on_quality_selected(quality: String) -> void:
	FrontlinePreferences.set_setting("graphics_quality", quality)
	_sync_quality_buttons()


func _sync_quality_buttons() -> void:
	var selected := String(FrontlinePreferences.get_setting("graphics_quality", "medium"))
	for node in find_children("*", "Button", true, false):
		var button := node as Button
		if button.has_meta("quality_value"):
			button.button_pressed = String(button.get_meta("quality_value")) == selected


func _restore_defaults() -> void:
	FrontlinePreferences.reset_to_defaults()
	FrontlineAudio.set_master_volume(0.82)
	FrontlineAudio.set_music_volume(0.34)
	FrontlineAudio.set_effects_volume(0.58)
	FrontlineAudio.set_enabled(true)
	_build_pages()
	_show_page(_active_page)
	sound_requested.emit()


func _focus_active_navigation() -> void:
	var button: Button = _nav_buttons.get(_active_page) as Button
	if is_instance_valid(button):
		button.call_deferred("grab_focus")


func _on_language_changed(_language: String = "") -> void:
	layout_direction = Control.LAYOUT_DIRECTION_RTL if FrontlineLocale.current_language == "ar" else Control.LAYOUT_DIRECTION_LTR
	_apply_localized_controls(self)
	_build_pages()
	_show_page(_active_page)


func _apply_localized_controls(parent: Node) -> void:
	for child in parent.get_children():
		if (child is Label or child is Button or child is CheckButton) and child.has_meta("frontline_translation_key"):
			child.text = FrontlineLocale.text_for(String(child.get_meta("frontline_translation_key")))
		_apply_localized_controls(child)


func resize_to_viewport() -> void:
	if not is_instance_valid(_frame):
		return
	var viewport_size := get_viewport_rect().size
	var width := minf(1220.0, maxf(320.0, viewport_size.x - 24.0))
	var height := minf(690.0, maxf(280.0, viewport_size.y - 24.0))
	_frame.custom_minimum_size = Vector2(width, height)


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
	style.shadow_color = Color(0.0, 0.012, 0.016, 0.30)
	style.shadow_size = 5
	style.shadow_offset = Vector2(0.0, 2.0)
	style.content_margin_left = 12.0
	style.content_margin_right = 12.0
	style.content_margin_top = 9.0
	style.content_margin_bottom = 9.0
	return style
