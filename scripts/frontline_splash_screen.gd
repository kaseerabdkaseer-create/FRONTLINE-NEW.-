extends Control

signal finished

var _is_finishing := false
var _timer: Timer
var _skip_button: Button


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_splash()
	_timer = Timer.new()
	_timer.name = "SplashDuration"
	_timer.one_shot = true
	_timer.wait_time = 3.6
	_timer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_timer)
	_timer.timeout.connect(finish)
	_timer.start()


func _build_splash() -> void:
	var backdrop := ColorRect.new()
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.color = Color(0.025, 0.075, 0.085, 0.58)
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(backdrop)

	var glow := ColorRect.new()
	glow.set_anchors_preset(Control.PRESET_CENTER)
	glow.offset_left = -370.0
	glow.offset_right = 370.0
	glow.offset_top = -220.0
	glow.offset_bottom = 220.0
	glow.color = Color(0.08, 0.28, 0.29, 0.18)
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(glow)

	var frame := PanelContainer.new()
	frame.set_anchors_preset(Control.PRESET_CENTER)
	frame.offset_left = -330.0
	frame.offset_right = 330.0
	frame.offset_top = -190.0
	frame.offset_bottom = 190.0
	var frame_style := StyleBoxFlat.new()
	frame_style.bg_color = Color(0.035, 0.095, 0.105, 0.78)
	frame_style.border_color = Color(0.42, 0.72, 0.67, 0.56)
	frame_style.set_border_width_all(1)
	frame_style.set_corner_radius_all(20)
	frame_style.content_margin_left = 30.0
	frame_style.content_margin_right = 30.0
	frame_style.content_margin_top = 25.0
	frame_style.content_margin_bottom = 24.0
	frame.add_theme_stylebox_override("panel", frame_style)
	add_child(frame)

	var column := VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 12)
	frame.add_child(column)

	var emblem := TextureRect.new()
	emblem.name = "FrontlineSplashEmblem"
	emblem.texture = load("res://assets/branding/frontline_icon.svg") as Texture2D
	emblem.custom_minimum_size = Vector2(118.0, 118.0)
	emblem.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	emblem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	emblem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	emblem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(emblem)

	var eyebrow := Label.new()
	eyebrow.text = "FIELD COMMAND  /  EST. 2049"
	eyebrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	eyebrow.add_theme_font_size_override("font_size", 14)
	eyebrow.add_theme_color_override("font_color", Color(0.78, 0.68, 0.47))
	column.add_child(eyebrow)

	var title := Label.new()
	title.text = "FRONTLINE"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 46)
	title.add_theme_color_override("font_color", Color(0.96, 0.98, 0.93))
	title.add_theme_color_override("font_shadow_color", Color(0.02, 0.09, 0.10, 0.8))
	title.add_theme_constant_override("shadow_offset_x", 1)
	title.add_theme_constant_override("shadow_offset_y", 3)
	column.add_child(title)

	var subtitle := Label.new()
	subtitle.text = FrontlineLocale.text_for("boot.subtitle")
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 16)
	subtitle.add_theme_color_override("font_color", Color(0.61, 0.85, 0.81))
	column.add_child(subtitle)

	var progress := ProgressBar.new()
	progress.name = "SplashProgress"
	progress.custom_minimum_size = Vector2(260.0, 7.0)
	progress.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	progress.min_value = 0.0
	progress.max_value = 1.0
	progress.value = 0.0
	progress.show_percentage = false
	var track := StyleBoxFlat.new()
	track.bg_color = Color(0.10, 0.19, 0.19, 0.9)
	track.set_corner_radius_all(4)
	progress.add_theme_stylebox_override("background", track)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.48, 0.78, 0.66, 0.98)
	fill.set_corner_radius_all(4)
	progress.add_theme_stylebox_override("fill", fill)
	column.add_child(progress)

	var build := Label.new()
	build.text = "GODOT 4.8  •  ANDROID / DESKTOP"
	build.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	build.add_theme_font_size_override("font_size", 12)
	build.add_theme_color_override("font_color", Color(0.68, 0.79, 0.76))
	column.add_child(build)

	_skip_button = Button.new()
	_skip_button.name = "SkipSplashButton"
	_skip_button.text = FrontlineLocale.text_for("boot.tap_continue")
	_skip_button.custom_minimum_size = Vector2(190.0, 46.0)
	_skip_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_skip_button.add_theme_font_size_override("font_size", 15)
	_skip_button.add_theme_color_override("font_color", Color(0.95, 0.98, 0.93))
	_skip_button.add_theme_stylebox_override("normal", _button_style(Color(0.09, 0.24, 0.23, 0.95), Color(0.40, 0.70, 0.63, 0.75)))
	_skip_button.add_theme_stylebox_override("hover", _button_style(Color(0.13, 0.36, 0.33, 1.0), Color(0.65, 0.88, 0.77, 0.98)))
	_skip_button.pressed.connect(finish)
	column.add_child(_skip_button)

	var progress_tween := create_tween()
	progress_tween.tween_property(progress, "value", 1.0, 3.35)
	var pulse := create_tween().set_loops()
	pulse.tween_property(emblem, "modulate", Color(1.0, 1.12, 1.04, 1.0), 0.85)
	pulse.tween_property(emblem, "modulate", Color.WHITE, 0.85)

	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.55)


func _button_style(fill: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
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
	tween.tween_property(self, "modulate:a", 0.0, 0.34)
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
