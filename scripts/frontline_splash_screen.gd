extends Control

signal finished

const SPLASH_DURATION := 6.4
const PANEL_MAX_SIZE := Vector2(920.0, 620.0)
const GOLD := Color(0.76, 0.56, 0.23)
const GRAPHITE := Color(0.18, 0.23, 0.21)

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
	var sound_timer := get_tree().create_timer(0.34, true, false, true)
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
	var next_phase := clampi(int(_elapsed / 1.10), 0, 4)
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
	var center := Vector2(viewport.x * 0.5, viewport.y * 0.37)
	var min_axis := minf(viewport.x, viewport.y)
	draw_rect(Rect2(Vector2.ZERO, viewport), Color("#F3EBDD"), true)

	# Soft, layered industrial horizon: warm daylight instead of a black screen.
	var far_horizon := PackedVector2Array([
		Vector2(0.0, viewport.y * 0.72), Vector2(viewport.x * 0.14, viewport.y * 0.66),
		Vector2(viewport.x * 0.28, viewport.y * 0.70), Vector2(viewport.x * 0.46, viewport.y * 0.63),
		Vector2(viewport.x * 0.65, viewport.y * 0.70), Vector2(viewport.x * 0.83, viewport.y * 0.65),
		Vector2(viewport.x, viewport.y * 0.70), Vector2(viewport.x, viewport.y),
		Vector2(0.0, viewport.y)
	])
	draw_colored_polygon(far_horizon, Color(0.83, 0.82, 0.70, 0.66))
	var near_horizon := PackedVector2Array([
		Vector2(0.0, viewport.y * 0.83), Vector2(viewport.x * 0.18, viewport.y * 0.77),
		Vector2(viewport.x * 0.38, viewport.y * 0.82), Vector2(viewport.x * 0.58, viewport.y * 0.76),
		Vector2(viewport.x * 0.79, viewport.y * 0.82), Vector2(viewport.x, viewport.y * 0.77),
		Vector2(viewport.x, viewport.y), Vector2(0.0, viewport.y)
	])
	draw_colored_polygon(near_horizon, Color(0.70, 0.73, 0.59, 0.42))

	# Quiet rings and a fine grid support the premium field-command identity.
	for ring in range(4):
		draw_arc(center, min_axis * (0.18 + float(ring) * 0.055),
			0.0, TAU, 96, Color(0.47, 0.54, 0.39, 0.10 - float(ring) * 0.015), 1.2, true)
	for index in range(16):
		var x := fposmod(float(index) * 113.0 + _elapsed * 5.0, viewport.x)
		draw_line(Vector2(x, 0.0), Vector2(x, viewport.y), Color(0.34, 0.43, 0.34, 0.035), 1.0)

	# Particle mark: an F turns through the light, then resolves into a tracked utility carrier.
	var f_points := _build_f_particle_points()
	var carrier_points := _sample_polyline(_carrier_outline(), f_points.size())
	var morph := smoothstep(2.05, 4.05, _elapsed)
	var particle_alpha := 1.0 - smoothstep(4.25, 4.95, _elapsed)
	var settle_rotation := (1.0 - smoothstep(0.30, 1.25, _elapsed)) * PI
	var mark_scale := min_axis * 0.00106
	if morph > 0.58:
		var carrier_screen := PackedVector2Array()
		for vertex in _carrier_outline():
			carrier_screen.append(center + vertex * mark_scale)
		draw_colored_polygon(carrier_screen, Color(0.30, 0.42, 0.36, 0.10 * morph))
		draw_polyline(carrier_screen, Color(0.73, 0.54, 0.25, 0.52 * morph), 1.6, true)
		draw_line(center + Vector2(-42.0, -18.0) * mark_scale,
			center + Vector2(48.0, -18.0) * mark_scale, Color(0.34, 0.47, 0.40, 0.48 * morph), 1.5, true)
		draw_line(center + Vector2(-91.0, 29.0) * mark_scale,
			center + Vector2(91.0, 29.0) * mark_scale, Color(0.78, 0.61, 0.31, 0.55 * morph), 2.0, true)
	for index in range(f_points.size()):
		var from_point: Vector2 = f_points[index]
		var to_point: Vector2 = carrier_points[index]
		var local_point := from_point.lerp(to_point, morph).rotated(settle_rotation)
		var drift := Vector2(sin(_elapsed * 1.2 + float(index)) * 1.8,
			cos(_elapsed * 1.4 + float(index) * 0.7) * 1.5)
		var point := center + local_point * mark_scale + drift
		var warm := fposmod(float(index) * 0.173, 1.0)
		var tint := Color(0.77, 0.57, 0.25, 0.82) if warm > 0.38 else Color(0.27, 0.39, 0.34, 0.72)
		tint.a *= particle_alpha
		draw_circle(point, 2.0 + (1.0 - morph) * 0.8, tint)

	# A thin gold sweep marks the final logo reveal.
	var sweep_progress := clampf((_elapsed - 3.55) / 1.0, 0.0, 1.0)
	if sweep_progress > 0.0 and sweep_progress < 1.0:
		var sweep_x := lerpf(viewport.x * 0.28, viewport.x * 0.72, sweep_progress)
		draw_line(Vector2(sweep_x, viewport.y * 0.12), Vector2(sweep_x - viewport.y * 0.12, viewport.y * 0.61),
			Color(0.81, 0.62, 0.30, 0.32), 2.0, true)


func _build_f_particle_points() -> Array[Vector2]:
	var points: Array[Vector2] = []
	for row in range(10):
		for column in range(8):
			var in_stem := column <= 1
			var in_top := row <= 1
			var in_middle := row >= 4 and row <= 5 and column <= 5
			if in_stem or in_top or in_middle:
				points.append(Vector2(-56.0 + float(column) * 16.0, -88.0 + float(row) * 19.0))
	return points


func _carrier_outline() -> PackedVector2Array:
	# A fictional, non-armed industrial carrier silhouette.
	return PackedVector2Array([
		Vector2(-126, 28), Vector2(-111, -3), Vector2(-77, -22),
		Vector2(-54, -22), Vector2(-38, -57), Vector2(38, -57),
		Vector2(62, -28), Vector2(101, -18), Vector2(126, 7),
		Vector2(112, 36), Vector2(84, 47), Vector2(-93, 47),
		Vector2(-119, 39), Vector2(-126, 28)
	])


func _sample_polyline(vertices: PackedVector2Array, count: int) -> Array[Vector2]:
	var sampled: Array[Vector2] = []
	var cumulative: Array[float] = []
	var total := 0.0
	for index in range(vertices.size() - 1):
		total += vertices[index].distance_to(vertices[index + 1])
		cumulative.append(total)
	for point_index in range(count):
		var target := total * float(point_index) / maxf(1.0, float(count - 1))
		var previous := 0.0
		for segment in range(cumulative.size()):
			if target <= cumulative[segment] or segment == cumulative.size() - 1:
				var length := cumulative[segment] - previous
				var weight := (target - previous) / maxf(0.001, length)
				sampled.append(vertices[segment].lerp(vertices[segment + 1], clampf(weight, 0.0, 1.0)))
				break
			previous = cumulative[segment]
	return sampled


func _build_splash() -> void:
	var backdrop := TextureRect.new()
	backdrop.name = "FrontlineSplashBackdrop"
	# Load the imported texture resource so Godot includes it in exported PCK/APK builds.
	var backdrop_texture := load("res://assets/branding/frontline_splash_background.jpg") as Texture2D
	if backdrop_texture != null:
		backdrop.texture = backdrop_texture
	else:
		push_warning("FRONTLINE splash backdrop resource could not be loaded.")
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	backdrop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(backdrop)

	var backdrop_wash := ColorRect.new()
	backdrop_wash.name = "FrontlineSplashBackdropWash"
	backdrop_wash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop_wash.color = Color(0.92, 0.89, 0.80, 0.52)
	backdrop_wash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(backdrop_wash)

	_panel = PanelContainer.new()
	_panel.name = "FrontlineCinematicCard"
	_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(1.0, 1.0, 1.0, 0.0)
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
	_main_row.add_theme_constant_override("separation", 10)
	center.add_child(_main_row)

	_emblem = TextureRect.new()
	_emblem.name = "FrontlineSplashEmblem"
	_emblem.texture = load("res://assets/branding/frontline_icon.png") as Texture2D
	_emblem.custom_minimum_size = Vector2(170.0, 170.0)
	_emblem.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_emblem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_emblem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_emblem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_main_row.add_child(_emblem)

	var eyebrow := _label("boot.kicker", 12, GOLD)
	eyebrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_main_row.add_child(eyebrow)

	_title = Label.new()
	_title.name = "SplashTitle"
	_title.text = "FRONTLINE"
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.add_theme_font_size_override("font_size", 68)
	_title.add_theme_color_override("font_color", Color("#946B2B"))
	_title.add_theme_color_override("font_shadow_color", Color(0.32, 0.29, 0.20, 0.12))
	_title.add_theme_constant_override("shadow_offset_x", 1)
	_title.add_theme_constant_override("shadow_offset_y", 2)
	_main_row.add_child(_title)

	var subtitle := _label("boot.subtitle", 15, Color(0.29, 0.39, 0.34))
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_main_row.add_child(subtitle)

	_status_value = _label("boot.status_1", 17, GRAPHITE)
	_status_value.name = "BootStatusValue"
	_status_value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_main_row.add_child(_status_value)

	_status_detail = _label("boot.status_detail", 12, Color(0.39, 0.43, 0.35))
	_status_detail.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_main_row.add_child(_status_detail)

	_progress = ProgressBar.new()
	_progress.name = "SplashProgress"
	_progress.custom_minimum_size = Vector2(400.0, 10.0)
	_progress.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_progress.min_value = 0.0
	_progress.max_value = 1.0
	_progress.value = 0.0
	_progress.show_percentage = false
	var track := StyleBoxFlat.new()
	track.bg_color = Color("#E0D7C5")
	track.set_corner_radius_all(5)
	_progress.add_theme_stylebox_override("background", track)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color("#C89B45")
	fill.set_corner_radius_all(5)
	_progress.add_theme_stylebox_override("fill", fill)
	_main_row.add_child(_progress)

	_skip_hint = _label("boot.footer", 10, Color(0.43, 0.47, 0.38))
	_skip_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_main_row.add_child(_skip_hint)

	_skip_button = Button.new()
	_skip_button.name = "SkipSplashButton"
	_skip_button.text = FrontlineLocale.text_for("boot.tap_continue")
	_skip_button.custom_minimum_size = Vector2(198.0, 50.0)
	_skip_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_skip_button.focus_mode = Control.FOCUS_ALL
	_skip_button.add_theme_font_size_override("font_size", 14)
	_skip_button.add_theme_color_override("font_color", GRAPHITE)
	_skip_button.add_theme_stylebox_override("normal", _button_style(Color("#E9DFC9"), Color("#C89B45")))
	_skip_button.add_theme_stylebox_override("hover", _button_style(Color("#F4E8CC"), Color("#A97A30")))
	_skip_button.pressed.connect(finish)
	_main_row.add_child(_skip_button)

	_emblem.modulate.a = 0.0
	_emblem.scale = Vector2(0.68, 0.68)
	_title.modulate.a = 0.0
	_status_value.modulate.a = 0.0
	_status_detail.modulate.a = 0.0
	_progress.modulate.a = 0.0
	_skip_hint.modulate.a = 0.0
	_skip_button.modulate.a = 1.0

	var reveal := create_tween().set_parallel(true)
	reveal.tween_property(_emblem, "modulate:a", 1.0, 0.55).set_delay(3.65)
	reveal.tween_property(_emblem, "scale", Vector2.ONE, 0.80).set_delay(3.55).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	reveal.tween_property(_title, "modulate:a", 1.0, 0.62).set_delay(4.05)
	reveal.tween_property(_status_value, "modulate:a", 1.0, 0.40).set_delay(4.45)
	reveal.tween_property(_status_detail, "modulate:a", 1.0, 0.40).set_delay(4.62)
	reveal.tween_property(_progress, "modulate:a", 1.0, 0.34).set_delay(4.72)
	reveal.tween_property(_skip_hint, "modulate:a", 1.0, 0.34).set_delay(4.85)

	var title_glow := create_tween().set_loops()
	title_glow.tween_property(_title, "modulate", Color(1.0, 0.91, 0.72, 1.0), 0.92).set_trans(Tween.TRANS_SINE)
	title_glow.tween_property(_title, "modulate", Color.WHITE, 0.92).set_trans(Tween.TRANS_SINE)


func _resize_layout() -> void:
	if not is_instance_valid(_panel) or not is_instance_valid(_main_row):
		return
	var viewport := get_viewport_rect().size
	var compact := viewport.x < 650.0 or viewport.y < 480.0
	var width := minf(PANEL_MAX_SIZE.x, maxf(290.0, viewport.x - 28.0))
	_panel.custom_minimum_size = Vector2(width, minf(PANEL_MAX_SIZE.y, viewport.y - 20.0))
	_main_row.custom_minimum_size = Vector2(minf(width - 36.0, 560.0), 0.0)
	_main_row.add_theme_constant_override("separation", 6 if compact else 10)
	if is_instance_valid(_emblem):
		var emblem_size := 112.0 if compact else 170.0
		_emblem.custom_minimum_size = Vector2.ONE * emblem_size
	if is_instance_valid(_title):
		_title.add_theme_font_size_override("font_size", 42 if compact else 68)
	if is_instance_valid(_progress):
		_progress.custom_minimum_size.x = minf(400.0, width - 80.0)


func _update_status_phase() -> void:
	if not is_instance_valid(_status_value):
		return
	var keys := ["boot.status_1", "boot.status_2", "boot.status_3", "boot.status_4", "boot.status_4"]
	var key: String = keys[clampi(_phase, 0, keys.size() - 1)]
	var tween := create_tween()
	tween.tween_property(_status_value, "modulate:a", 0.25, 0.10)
	tween.tween_callback(func():
		if is_instance_valid(_status_value):
			_status_value.text = FrontlineLocale.text_for(key)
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
	label.add_theme_font_size_override("font_size", roundi(float(size) * 1.08))
	label.add_theme_color_override("font_color", tint)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return label


func _button_style(fill_color: Color, border_color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill_color
	style.border_color = border_color
	style.set_border_width_all(1)
	style.set_corner_radius_all(12)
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
	tween.tween_property(self, "modulate:a", 0.0, 0.40).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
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
