extends Control

signal finished

const SPLASH_DURATION := 5.8
const PANEL_MAX_SIZE := Vector2(940.0, 460.0)

var _is_finishing := false
var _elapsed := 0.0
var _timer: Timer
var _skip_button: Button
var _panel: PanelContainer
var _main_row: BoxContainer
var _emblem: TextureRect
var _title: Label
var _progress: ProgressBar
var _status_value: Label
var _status_detail: Label
var _skip_hint: Label
var _phase := -1


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_splash()
	FrontlineLocale.language_changed.connect(_apply_language)
	_apply_language(FrontlineLocale.current_language)
	get_viewport().size_changed.connect(_resize_layout)
	_resize_layout()
	_timer = Timer.new()
	_timer.name = "SplashDuration"
	_timer.one_shot = true
	_timer.wait_time = SPLASH_DURATION
	_timer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_timer)
	_timer.timeout.connect(finish)
	_timer.start()


func get_elapsed_seconds() -> float:
	return _elapsed


func get_intro_progress() -> float:
	return clampf(_elapsed / SPLASH_DURATION, 0.0, 1.0)


func _process(delta: float) -> void:
	if _is_finishing:
		return
	_elapsed += delta
	var next_phase := mini(3, int(_elapsed / 1.15))
	if next_phase != _phase:
		_phase = next_phase
		_update_status_phase()
	if is_instance_valid(_progress):
		_progress.value = get_intro_progress()
	queue_redraw()


func _draw() -> void:
	var viewport := get_viewport_rect().size
	if viewport.x <= 0.0 or viewport.y <= 0.0:
		return
	var center := viewport * 0.5
	var pulse := 0.5 + 0.5 * sin(_elapsed * 2.1)
	var radius := minf(viewport.x, viewport.y) * (0.18 + pulse * 0.018)
	for ring in range(3):
		var ring_radius := radius + float(ring) * 24.0
		draw_arc(center, ring_radius, 0.0, TAU, 96, Color(0.33, 0.74, 0.69, 0.075 - float(ring) * 0.014), 1.0, true)
	var sweep_angle := fposmod(_elapsed * 0.64, TAU)
	draw_line(center, center + Vector2(cos(sweep_angle), sin(sweep_angle)) * (radius + 48.0), Color(0.55, 0.82, 0.73, 0.23), 1.4, true)
	draw_circle(center, 2.5, Color(0.92, 0.73, 0.44, 0.7))
	for index in range(18):
		var x := fmod(float(index) * 97.0 + _elapsed * 11.0, viewport.x)
		draw_line(Vector2(x, 0.0), Vector2(x, viewport.y), Color(0.42, 0.74, 0.70, 0.018), 1.0)
	var scan_y := fposmod(_elapsed * 92.0, viewport.y)
	draw_line(Vector2(0.0, scan_y), Vector2(viewport.x, scan_y), Color(0.52, 0.83, 0.76, 0.085), 1.0, true)
	for y in range(0, int(viewport.y), 13):
		draw_line(Vector2(0.0, float(y)), Vector2(viewport.x, float(y)), Color(0.68, 0.88, 0.81, 0.018), 1.0)
	draw_rect(Rect2(Vector2(20.0, 20.0), viewport - Vector2(40.0, 40.0)), Color(0.66, 0.77, 0.62, 0.12), false, 1.0)
	var corner_size := 28.0
	var corner_color := Color(0.76, 0.62, 0.37, 0.46)
	for x_sign in [-1.0, 1.0]:
		for y_sign in [-1.0, 1.0]:
			var corner := Vector2(22.0 if x_sign < 0.0 else viewport.x - 22.0, 22.0 if y_sign < 0.0 else viewport.y - 22.0)
			draw_line(corner, corner + Vector2(corner_size * x_sign, 0.0), corner_color, 2.0, true)
			draw_line(corner, corner + Vector2(0.0, corner_size * y_sign), corner_color, 2.0, true)


func _build_splash() -> void:
	var backdrop := ColorRect.new()
	backdrop.name = "CinematicBackdrop"
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.color = Color(0.008, 0.025, 0.032, 0.70)
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(backdrop)

	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.012, 0.035, 0.042, 0.22)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)

	_panel = PanelContainer.new()
	_panel.name = "FrontlineCinematicCard"
	_panel.set_anchors_preset(Control.PRESET_CENTER)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.012, 0.045, 0.052, 0.91)
	panel_style.border_color = Color(0.37, 0.69, 0.63, 0.72)
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(15)
	panel_style.shadow_color = Color(0.0, 0.0, 0.0, 0.48)
	panel_style.shadow_size = 24
	panel_style.shadow_offset = Vector2(0.0, 10.0)
	panel_style.content_margin_left = 34.0
	panel_style.content_margin_right = 34.0
	panel_style.content_margin_top = 30.0
	panel_style.content_margin_bottom = 26.0
	_panel.add_theme_stylebox_override("panel", panel_style)
	add_child(_panel)

	var outer := VBoxContainer.new()
	outer.name = "SplashOuter"
	outer.add_theme_constant_override("separation", 20)
	_panel.add_child(outer)

	_main_row = HBoxContainer.new()
	_main_row.name = "SplashMainRow"
	_main_row.add_theme_constant_override("separation", 34)
	outer.add_child(_main_row)

	var brand := VBoxContainer.new()
	brand.name = "SplashBrandColumn"
	brand.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	brand.alignment = BoxContainer.ALIGNMENT_CENTER
	brand.add_theme_constant_override("separation", 9)
	_main_row.add_child(brand)

	_emblem = TextureRect.new()
	_emblem.name = "FrontlineSplashEmblem"
	_emblem.texture = load("res://assets/branding/frontline_icon.svg") as Texture2D
	_emblem.custom_minimum_size = Vector2(112.0, 112.0)
	_emblem.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_emblem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_emblem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_emblem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	brand.add_child(_emblem)

	var eyebrow := _label("boot.kicker", 12, Color(0.83, 0.67, 0.42))
	eyebrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	brand.add_child(eyebrow)

	_title = Label.new()
	_title.name = "SplashTitle"
	_title.text = "FRONTLINE"
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.add_theme_font_size_override("font_size", 48)
	_title.add_theme_color_override("font_color", Color(0.97, 0.98, 0.93))
	_title.add_theme_color_override("font_shadow_color", Color(0.02, 0.08, 0.09, 0.9))
	_title.add_theme_constant_override("shadow_offset_x", 1)
	_title.add_theme_constant_override("shadow_offset_y", 4)
	brand.add_child(_title)

	var subtitle := _label("boot.subtitle", 14, Color(0.62, 0.87, 0.81))
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	brand.add_child(subtitle)

	var vertical_rule := ColorRect.new()
	vertical_rule.custom_minimum_size = Vector2(1.0, 238.0)
	vertical_rule.color = Color(0.47, 0.70, 0.62, 0.28)
	vertical_rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_main_row.add_child(vertical_rule)

	var intel := VBoxContainer.new()
	intel.name = "SplashIntelColumn"
	intel.custom_minimum_size = Vector2(280.0, 0.0)
	intel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	intel.alignment = BoxContainer.ALIGNMENT_CENTER
	intel.add_theme_constant_override("separation", 12)
	_main_row.add_child(intel)

	var section := _label("boot.status_label", 12, Color(0.80, 0.67, 0.44))
	intel.add_child(section)
	_status_value = _label("boot.status_1", 19, Color(0.93, 0.97, 0.91))
	_status_value.name = "BootStatusValue"
	_status_value.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	intel.add_child(_status_value)
	_status_detail = _label("boot.status_detail", 12, Color(0.60, 0.76, 0.72))
	_status_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	intel.add_child(_status_detail)

	var divider := ColorRect.new()
	divider.custom_minimum_size = Vector2(0.0, 1.0)
	divider.color = Color(0.39, 0.64, 0.59, 0.36)
	intel.add_child(divider)

	var progress_caption := _label("boot.loading", 11, Color(0.73, 0.82, 0.76))
	intel.add_child(progress_caption)
	_progress = ProgressBar.new()
	_progress.name = "SplashProgress"
	_progress.custom_minimum_size = Vector2(0.0, 9.0)
	_progress.min_value = 0.0
	_progress.max_value = 1.0
	_progress.value = 0.0
	_progress.show_percentage = false
	var track := StyleBoxFlat.new()
	track.bg_color = Color(0.07, 0.14, 0.15, 0.98)
	track.set_corner_radius_all(5)
	_progress.add_theme_stylebox_override("background", track)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.61, 0.80, 0.63, 1.0)
	fill.set_corner_radius_all(5)
	_progress.add_theme_stylebox_override("fill", fill)
	intel.add_child(_progress)

	var build := _label("boot.build_info", 10, Color(0.53, 0.69, 0.68))
	intel.add_child(build)

	var footer := HBoxContainer.new()
	footer.name = "SplashFooter"
	footer.add_theme_constant_override("separation", 14)
	footer.alignment = BoxContainer.ALIGNMENT_CENTER
	outer.add_child(footer)

	_skip_hint = _label("boot.footer", 10, Color(0.54, 0.69, 0.65))
	_skip_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(_skip_hint)

	_skip_button = Button.new()
	_skip_button.name = "SkipSplashButton"
	_skip_button.text = FrontlineLocale.text_for("boot.tap_continue")
	_skip_button.custom_minimum_size = Vector2(166.0, 42.0)
	_skip_button.focus_mode = Control.FOCUS_ALL
	_skip_button.add_theme_font_size_override("font_size", 13)
	_skip_button.add_theme_color_override("font_color", Color(0.95, 0.98, 0.93))
	_skip_button.add_theme_stylebox_override("normal", _button_style(Color(0.09, 0.25, 0.23, 0.96), Color(0.47, 0.76, 0.65, 0.82)))
	_skip_button.add_theme_stylebox_override("hover", _button_style(Color(0.13, 0.36, 0.32, 1.0), Color(0.71, 0.88, 0.70, 1.0)))
	_skip_button.pressed.connect(finish)
	footer.add_child(_skip_button)

	_panel.modulate.a = 0.0
	_panel.scale = Vector2(0.965, 0.965)
	_panel.pivot_offset = PANEL_MAX_SIZE * 0.5
	_emblem.modulate.a = 0.0
	_emblem.scale = Vector2(0.72, 0.72)
	_title.modulate.a = 0.0
	_status_value.modulate.a = 0.0
	_status_detail.modulate.a = 0.0
	_skip_button.modulate.a = 0.0

	var reveal := create_tween().set_parallel(true)
	reveal.tween_property(_panel, "modulate:a", 1.0, 0.72).set_delay(0.08)
	reveal.tween_property(_panel, "scale", Vector2.ONE, 0.82).set_delay(0.08).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	reveal.tween_property(_emblem, "modulate:a", 1.0, 0.62).set_delay(0.42)
	reveal.tween_property(_emblem, "scale", Vector2.ONE, 0.82).set_delay(0.38).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	reveal.tween_property(_title, "modulate:a", 1.0, 0.62).set_delay(0.82)
	reveal.tween_property(_status_value, "modulate:a", 1.0, 0.45).set_delay(1.12)
	reveal.tween_property(_status_detail, "modulate:a", 1.0, 0.45).set_delay(1.28)
	reveal.tween_property(_skip_button, "modulate:a", 1.0, 0.42).set_delay(1.4)

	var emblem_pulse := create_tween().set_loops()
	emblem_pulse.tween_property(_emblem, "modulate", Color(1.0, 1.10, 1.06, 1.0), 1.1).set_trans(Tween.TRANS_SINE)
	emblem_pulse.tween_property(_emblem, "modulate", Color.WHITE, 1.1).set_trans(Tween.TRANS_SINE)


func _resize_layout() -> void:
	if not is_instance_valid(_panel) or not is_instance_valid(_main_row):
		return
	var viewport := get_viewport_rect().size
	var compact := viewport.x < 780.0 or viewport.y < 540.0
	var width := minf(PANEL_MAX_SIZE.x, maxf(300.0, viewport.x - 28.0))
	var height := minf(PANEL_MAX_SIZE.y, maxf(250.0, viewport.y - 28.0))
	_panel.offset_left = -width * 0.5
	_panel.offset_right = width * 0.5
	_panel.offset_top = -height * 0.5
	_panel.offset_bottom = height * 0.5
	_panel.custom_minimum_size = Vector2(width, height)
	_main_row.vertical = compact
	_main_row.add_theme_constant_override("separation", 12 if compact else 34)
	_panel.pivot_offset = Vector2(width * 0.5, height * 0.5)
	if is_instance_valid(_emblem):
		var emblem_size := 76.0 if compact else 112.0
		_emblem.custom_minimum_size = Vector2.ONE * emblem_size
	if is_instance_valid(_title):
		_title.add_theme_font_size_override("font_size", 36 if compact else 48)


func _update_status_phase() -> void:
	if not is_instance_valid(_status_value):
		return
	var keys := ["boot.status_1", "boot.status_2", "boot.status_3", "boot.status_4"]
	_status_value.text = FrontlineLocale.text_for(keys[clampi(_phase, 0, keys.size() - 1)])
	var tween := create_tween()
	tween.tween_property(_status_value, "modulate:a", 0.35, 0.10)
	tween.tween_callback(func():
		if is_instance_valid(_status_value):
			_status_value.text = FrontlineLocale.text_for(keys[clampi(_phase, 0, keys.size() - 1)])
	)
	tween.tween_property(_status_value, "modulate:a", 1.0, 0.22)


func _apply_language(_language: String = "") -> void:
	layout_direction = Control.LAYOUT_DIRECTION_RTL if FrontlineLocale.current_language == "ar" else Control.LAYOUT_DIRECTION_LTR
	_apply_localized_controls(self)
	if is_instance_valid(_skip_button):
		_skip_button.text = FrontlineLocale.text_for("boot.tap_continue")
	_update_status_phase()


func _apply_localized_controls(parent: Node) -> void:
	for child in parent.get_children():
		if (child is Label or child is Button) and child.has_meta("frontline_translation_key"):
			child.text = FrontlineLocale.text_for(String(child.get_meta("frontline_translation_key")))
		_apply_localized_controls(child)


func _label(key: String, size: int, tint: Color) -> Label:
	var label := Label.new()
	label.set_meta("frontline_translation_key", key)
	label.text = FrontlineLocale.text_for(key)
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", tint)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return label


func _button_style(fill: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(9)
	style.content_margin_left = 16.0
	style.content_margin_right = 16.0
	style.content_margin_top = 9.0
	style.content_margin_bottom = 9.0
	return style


func finish() -> void:
	if _is_finishing:
		return
	_is_finishing = true
	if is_instance_valid(_timer):
		_timer.stop()
	if is_instance_valid(_skip_button):
		_skip_button.disabled = true
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.42).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tween.finished.connect(_complete_finish)


func finish_immediately() -> void:
	if _is_finishing:
		return
	_is_finishing = true
	if is_instance_valid(_timer):
		_timer.stop()
	_complete_finish()


func _complete_finish() -> void:
	finished.emit()
	queue_free()
