extends Control

signal finished

var _is_finishing := false
var _timer: Timer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_splash()
	_timer = Timer.new()
	_timer.name = "SplashDuration"
	_timer.one_shot = true
	_timer.wait_time = 2.8
	_timer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_timer)
	_timer.timeout.connect(finish)
	_timer.start()


func _build_splash() -> void:
	var background := ColorRect.new()
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.color = Color(0.006, 0.014, 0.021, 0.52)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)

	for index in range(12):
		var line := ColorRect.new()
		line.color = Color(0.22, 0.43, 0.47, 0.075)
		line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		line.anchor_left = float(index + 1) / 13.0
		line.anchor_right = line.anchor_left
		line.anchor_top = 0.0
		line.anchor_bottom = 1.0
		line.offset_left = 0.0
		line.offset_right = 1.0
		add_child(line)

	var top_rule := ColorRect.new()
	top_rule.color = Color(0.70, 0.53, 0.30, 0.85)
	top_rule.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_rule.offset_left = 26.0
	top_rule.offset_right = -26.0
	top_rule.offset_top = 20.0
	top_rule.offset_bottom = 22.0
	top_rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(top_rule)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	var column := VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 13)
	column.custom_minimum_size = Vector2(400.0, 0.0)
	center.add_child(column)

	var emblem := TextureRect.new()
	emblem.texture = load("res://assets/branding/frontline_icon.svg") as Texture2D
	emblem.custom_minimum_size = Vector2(112.0, 112.0)
	emblem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	emblem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	emblem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(emblem)

	var title := Label.new()
	title.text = "FRONTLINE"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 42)
	title.add_theme_color_override("font_color", Color(0.93, 0.96, 0.91))
	column.add_child(title)

	var line := ColorRect.new()
	line.custom_minimum_size = Vector2(170.0, 2.0)
	line.color = Color(0.80, 0.60, 0.31, 0.86)
	line.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	column.add_child(line)

	var subtitle := Label.new()
	subtitle.text = FrontlineLocale.text_for("boot.subtitle")
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 13)
	subtitle.add_theme_color_override("font_color", Color(0.50, 0.75, 0.77))
	column.add_child(subtitle)

	var status := Label.new()
	status.text = FrontlineLocale.text_for("boot.local_build")
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status.add_theme_font_size_override("font_size", 11)
	status.add_theme_color_override("font_color", Color(0.42, 0.56, 0.60))
	column.add_child(status)

	var signal_rule := ColorRect.new()
	signal_rule.custom_minimum_size = Vector2(240.0, 2.0)
	signal_rule.color = Color(0.22, 0.63, 0.62, 0.86)
	signal_rule.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	signal_rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(signal_rule)
	var signal_tween := create_tween().set_loops()
	signal_tween.tween_property(signal_rule, "modulate:a", 0.38, 0.75)
	signal_tween.tween_property(signal_rule, "modulate:a", 1.0, 0.75)

	var skip := Button.new()
	skip.text = FrontlineLocale.text_for("boot.tap_continue")
	skip.focus_mode = Control.FOCUS_ALL
	skip.custom_minimum_size = Vector2(180.0, 42.0)
	skip.add_theme_font_size_override("font_size", 12)
	skip.add_theme_color_override("font_color", Color(0.78, 0.88, 0.85))
	skip.add_theme_stylebox_override("normal", _flat_style(Color(0.03, 0.08, 0.09, 0.74), 8))
	skip.add_theme_stylebox_override("hover", _flat_style(Color(0.07, 0.16, 0.17, 0.96), 8))
	skip.pressed.connect(finish)
	column.add_child(skip)

	var enter_tween := create_tween()
	enter_tween.set_parallel(true)
	enter_tween.tween_property(emblem, "scale", Vector2.ONE, 0.65).from(Vector2(0.88, 0.88))
	enter_tween.tween_property(column, "modulate:a", 1.0, 0.55).from(0.0)


func _flat_style(fill: Color, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.corner_radius_top_left = radius
	style.corner_radius_top_right = radius
	style.corner_radius_bottom_left = radius
	style.corner_radius_bottom_right = radius
	style.border_color = Color(0.30, 0.60, 0.59, 0.34)
	style.border_width_left = 1
	style.border_width_right = 1
	style.border_width_top = 1
	style.border_width_bottom = 1
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	return style


func finish() -> void:
	if _is_finishing:
		return
	_is_finishing = true
	if is_instance_valid(_timer):
		_timer.stop()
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
