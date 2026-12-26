extends Control

signal finished

const SPLASH_DURATION := 7.0
const PANEL_MAX_SIZE := Vector2(920.0, 620.0)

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
	var sound_timer := get_tree().create_timer(0.30, true, false, true)
	sound_timer.timeout.connect(func():
		if not _is_finishing:
			FrontlineAudio.play_splash_reveal()
	)


func get_elapsed_seconds() -> float:
	return _elapsed


func get_intro_progress() -> float:
	return clampf(_elapsed / SPLASH_DURATION, 0.0, 1.0)


func _process(delta: float) -> void:
	if _is_finishing:
		return
	_elapsed += delta
	var next_phase := clampi(int(_elapsed / 1.18), 0, 4)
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
	var center := Vector2(viewport.x * 0.5, viewport.y * 0.43)
	var intro_flash := maxf(0.0, 1.0 - _elapsed / 0.72)
	draw_rect(Rect2(Vector2.ZERO, viewport), Color(0.005, 0.016, 0.026, 0.98), true)
	# Distant terrain silhouettes give the brand reveal a cinematic horizon.
	var ridge_far := PackedVector2Array([
		Vector2(0.0, viewport.y * 0.63), Vector2(viewport.x * 0.12, viewport.y * 0.51),
		Vector2(viewport.x * 0.24, viewport.y * 0.59), Vector2(viewport.x * 0.39, viewport.y * 0.47),
		Vector2(viewport.x * 0.54, viewport.y * 0.60), Vector2(viewport.x * 0.69, viewport.y * 0.49),
		Vector2(viewport.x * 0.84, viewport.y * 0.58), Vector2(viewport.x, viewport.y * 0.48),
		Vector2(viewport.x, viewport.y), Vector2(0.0, viewport.y)
	])
	draw_colored_polygon(ridge_far, Color(0.035, 0.10, 0.12, 0.78))
	var ridge_near := PackedVector2Array([
		Vector2(0.0, viewport.y * 0.78), Vector2(viewport.x * 0.18, viewport.y * 0.69),
		Vector2(viewport.x * 0.33, viewport.y * 0.76), Vector2(viewport.x * 0.50, viewport.y * 0.66),
		Vector2(viewport.x * 0.72, viewport.y * 0.75), Vector2(viewport.x * 0.89, viewport.y * 0.67),
		Vector2(viewport.x, viewport.y * 0.77), Vector2(viewport.x, viewport.y),
		Vector2(0.0, viewport.y)
	])
	draw_colored_polygon(ridge_near, Color(0.012, 0.045, 0.058, 0.88))
	# Radar rings and a slow sweep replace the default engine-letter splash.
	var pulse := 0.5 + 0.5 * sin(_elapsed * 2.0)
	var radius := minf(viewport.x, viewport.y) * (0.25 + pulse * 0.012)
	for ring in range(5):
		draw_arc(center, radius + float(ring) * 23.0, 0.0, TAU, 96,
			Color(0.40, 0.78, 0.72, 0.12 - float(ring) * 0.017), 1.2, true)
	var sweep_angle := fposmod(_elapsed * 0.72, TAU)
	draw_line(center, center + Vector2(cos(sweep_angle), sin(sweep_angle)) * (radius + 90.0),
		Color(0.72, 0.91, 0.79, 0.36), 2.0, true)
	draw_circle(center, 3.0, Color(1.0, 0.78, 0.43, 0.82))
	for index in range(22):
		var x := fposmod(float(index) * 83.0 + _elapsed * 8.0, viewport.x)
		draw_line(Vector2(x, 0.0), Vector2(x, viewport.y), Color(0.55, 0.85, 0.79, 0.025), 1.0)
	var scan_y := fposmod(_elapsed * 118.0, viewport.y)
	draw_line(Vector2(0.0, scan_y), Vector2(viewport.x, scan_y), Color(0.76, 0.90, 0.77, 0.09), 1.0, true)
	for y in range(0, int(viewport.y), 14):
		draw_line(Vector2(0.0, float(y)), Vector2(viewport.x, float(y)), Color(0.65, 0.82, 0.79, 0.018), 1.0)
	# A brief amber signal flare starts the sequence, then fades into the title.
	if intro_flash > 0.0:
		draw_rect(Rect2(Vector2.ZERO, viewport), Color(0.72, 0.18, 0.045, intro_flash * 0.16), true)
		var flare_x := lerpf(-viewport.x * 0.2, viewport.x * 1.2, clampf(_elapsed / 1.0, 0.0, 1.0))
		draw_line(Vector2(flare_x, 0.0), Vector2(flare_x - viewport.y * 0.36, viewport.y),
			Color(1.0, 0.72, 0.34, intro_flash * 0.34), 3.0, true)
	var border := Rect2(Vector2(18.0, 18.0), viewport - Vector2(36.0, 36.0))
	draw_rect(border, Color(0.74, 0.78, 0.62, 0.20), false, 1.0)
	var corner_color := Color(0.92, 0.69, 0.34, 0.62)
	for x_sign in [-1.0, 1.0]:
		for y_sign in [-1.0, 1.0]:
			var corner := Vector2(20.0 if x_sign < 0.0 else viewport.x - 20.0,
				20.0 if y_sign < 0.0 else viewport.y - 20.0)
			draw_line(corner, corner + Vector2(34.0 * x_sign, 0.0), corner_color, 2.0, true)
			draw_line(corner, corner + Vector2(0.0, 34.0 * y_sign), corner_color, 2.0, true)


func _build_splash() -> void:
	var backdrop := ColorRect.new()
	backdrop.name = "CinematicBackdrop"
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.color = Color(0.006, 0.018, 0.028, 1.0)
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(backdrop)

	_panel = PanelContainer.new()
	_panel.name = "FrontlineCinematicCard"
	_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.0, 0.0, 0.0, 0.0)
	panel_style.set_border_width_all(0)
	panel_style.set_corner_radius_all(0)
	panel_style.content_margin_left = 0.0
	panel_style.content_margin_right = 0.0
	panel_style.content_margin_top = 0.0
	panel_style.content_margin_bottom = 0.0
	_panel.add_theme_stylebox_override("panel", panel_style)
	add_child(_panel)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(center)

	_main_row = VBoxContainer.new()
	_main_row.name = "SplashMainRow"
	_main_row.custom_minimum_size = Vector2(600.0, 0.0)
	_main_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_main_row.add_theme_constant_override("separation", 13)
	center.add_child(_main_row)

	_emblem = TextureRect.new()
	_emblem.name = "FrontlineSplashEmblem"
	_emblem.texture = load("res://assets/branding/frontline_icon_192.jpg") as Texture2D
	_emblem.custom_minimum_size = Vector2(224.0, 224.0)
	_emblem.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_emblem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_emblem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_emblem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_main_row.add_child(_emblem)

	var eyebrow := _label("boot.kicker", 12, Color(0.92, 0.68, 0.36))
	eyebrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_main_row.add_child(eyebrow)

	_title = Label.new()
	_title.name = "SplashTitle"
	_title.text = "FRONTLINE"
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.add_theme_font_size_override("font_size", 62)
	_title.add_theme_color_override("font_color", Color(0.98, 0.98, 0.92))
	_title.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.9))
	_title.add_theme_constant_override("shadow_offset_x", 1)
	_title.add_theme_constant_override("shadow_offset_y", 5)
	_main_row.add_child(_title)

	var subtitle := _label("boot.subtitle", 15, Color(0.60, 0.86, 0.80))
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_main_row.add_child(subtitle)

	_status_value = _label("boot.status_1", 18, Color(0.95, 0.93, 0.84))
	_status_value.name = "BootStatusValue"
	_status_value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_main_row.add_child(_status_value)

	_status_detail = _label("boot.status_detail", 12, Color(0.59, 0.75, 0.73))
	_status_detail.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_main_row.add_child(_status_detail)

	_progress = ProgressBar.new()
	_progress.name = "SplashProgress"
	_progress.custom_minimum_size = Vector2(400.0, 11.0)
	_progress.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_progress.min_value = 0.0
	_progress.max_value = 1.0
	_progress.value = 0.0
	_progress.show_percentage = false
	var track := StyleBoxFlat.new()
	track.bg_color = Color(0.035, 0.095, 0.11, 0.96)
	track.set_corner_radius_all(5)
	_progress.add_theme_stylebox_override("background", track)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.91, 0.63, 0.30, 1.0)
	fill.set_corner_radius_all(5)
	_progress.add_theme_stylebox_override("fill", fill)
	_main_row.add_child(_progress)

	_skip_hint = _label("boot.footer", 10, Color(0.57, 0.71, 0.68))
	_skip_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_main_row.add_child(_skip_hint)

	_skip_button = Button.new()
	_skip_button.name = "SkipSplashButton"
	_skip_button.text = FrontlineLocale.text_for("boot.tap_continue")
	_skip_button.custom_minimum_size = Vector2(198.0, 52.0)
	_skip_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_skip_button.focus_mode = Control.FOCUS_ALL
	_skip_button.add_theme_font_size_override("font_size", 14)
	_skip_button.add_theme_color_override("font_color", Color(0.97, 0.98, 0.92))
	_skip_button.add_theme_stylebox_override("normal", _button_style(Color(0.10, 0.25, 0.25, 0.94), Color(0.79, 0.60, 0.30, 0.88)))
	_skip_button.add_theme_stylebox_override("hover", _button_style(Color(0.14, 0.34, 0.31, 1.0), Color(0.98, 0.78, 0.45, 1.0)))
	_skip_button.pressed.connect(finish)
	_main_row.add_child(_skip_button)

	_emblem.modulate.a = 0.0
	_emblem.scale = Vector2(0.70, 0.70)
	_title.modulate.a = 0.0
	_status_value.modulate.a = 0.0
	_status_detail.modulate.a = 0.0
	_progress.modulate.a = 0.0
	_skip_hint.modulate.a = 0.0
	_skip_button.modulate.a = 0.0

	var reveal := create_tween().set_parallel(true)
	reveal.tween_property(_emblem, "modulate:a", 1.0, 0.72).set_delay(0.62)
	reveal.tween_property(_emblem, "scale", Vector2.ONE, 1.12).set_delay(0.55).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	reveal.tween_property(_title, "modulate:a", 1.0, 0.72).set_delay(1.45)
	reveal.tween_property(_status_value, "modulate:a", 1.0, 0.48).set_delay(2.15)
	reveal.tween_property(_status_detail, "modulate:a", 1.0, 0.48).set_delay(2.42)
	reveal.tween_property(_progress, "modulate:a", 1.0, 0.38).set_delay(2.65)
	reveal.tween_property(_skip_hint, "modulate:a", 1.0, 0.38).set_delay(3.0)
	reveal.tween_property(_skip_button, "modulate:a", 1.0, 0.42).set_delay(3.10)

	var title_glow := create_tween().set_loops()
	title_glow.tween_property(_title, "modulate", Color(1.0, 0.92, 0.76, 1.0), 0.95).set_trans(Tween.TRANS_SINE)
	title_glow.tween_property(_title, "modulate", Color.WHITE, 0.95).set_trans(Tween.TRANS_SINE)


func _resize_layout() -> void:
	if not is_instance_valid(_panel) or not is_instance_valid(_main_row):
		return
	var viewport := get_viewport_rect().size
	var compact := viewport.x < 650.0 or viewport.y < 480.0
	var width := minf(PANEL_MAX_SIZE.x, maxf(290.0, viewport.x - 28.0))
	_panel.custom_minimum_size = Vector2(width, minf(PANEL_MAX_SIZE.y, viewport.y - 20.0))
	_main_row.custom_minimum_size = Vector2(minf(width - 36.0, 560.0), 0.0)
	_main_row.add_theme_constant_override("separation", 7 if compact else 13)
	if is_instance_valid(_emblem):
		var emblem_size := 150.0 if compact else 224.0
		_emblem.custom_minimum_size = Vector2.ONE * emblem_size
	if is_instance_valid(_title):
		_title.add_theme_font_size_override("font_size", 44 if compact else 70)
	if is_instance_valid(_progress):
		_progress.custom_minimum_size.x = minf(400.0, width - 80.0)


func _update_status_phase() -> void:
	if not is_instance_valid(_status_value):
		return
	var keys := ["boot.status_1", "boot.status_2", "boot.status_3", "boot.status_4", "boot.status_4"]
	_status_value.text = FrontlineLocale.text_for(keys[clampi(_phase, 0, keys.size() - 1)])
	var tween := create_tween()
	tween.tween_property(_status_value, "modulate:a", 0.28, 0.10)
	tween.tween_callback(func():
		if is_instance_valid(_status_value):
			_status_value.text = FrontlineLocale.text_for(keys[clampi(_phase, 0, keys.size() - 1)])
	)
	tween.tween_property(_status_value, "modulate:a", 1.0, 0.24)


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
	label.add_theme_font_size_override("font_size", roundi(float(size) * 1.08))
	label.add_theme_color_override("font_color", tint)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return label


func _button_style(fill_color: Color, border_color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill_color
	style.border_color = border_color
	style.set_border_width_all(1)
	style.set_corner_radius_all(10)
	style.content_margin_left = 18.0
	style.content_margin_right = 18.0
	style.content_margin_top = 10.0
	style.content_margin_bottom = 10.0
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
