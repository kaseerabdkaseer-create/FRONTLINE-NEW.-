extends Control

signal finished

const WORD_FORM_SECONDS := 2.75
const HERO_REVEAL_START := 2.55
const FINAL_REVEAL_START := 4.72
const FINAL_READY_AT := 5.65
const HERO_ART_PATH := "res://assets/branding/frontline_intro_logo_scene.webp"
const TITLE_ART_PATH := "res://assets/branding/frontline_intro_title_ar.webp"
const GOLD := Color(0.96, 0.68, 0.30)

const FRONTLINE_GLYPHS := {
	"F": ["11111", "10000", "10000", "11110", "10000", "10000", "10000"],
	"R": ["11110", "10001", "10001", "11110", "10100", "10010", "10001"],
	"O": ["01110", "10001", "10001", "10001", "10001", "10001", "01110"],
	"N": ["10001", "11001", "10101", "10011", "10001", "10001", "10001"],
	"T": ["11111", "00100", "00100", "00100", "00100", "00100", "00100"],
	"L": ["10000", "10000", "10000", "10000", "10000", "10000", "11111"],
	"I": ["11111", "00100", "00100", "00100", "00100", "00100", "11111"],
	"E": ["11111", "10000", "10000", "11110", "10000", "10000", "11111"]
}

var _is_finishing := false
var _elapsed := 0.0
var _hero_artwork: TextureRect
var _title_artwork: TextureRect
var _wordmark: Label
var _particle_targets: Array[Vector2] = []
var _particle_origins: Array[Vector2] = []
var _final_ready := false
var _intro_sound_played := false
var _hero_sound_played := false
var _title_sound_played := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_splash()
	_rebuild_particle_layout()
	FrontlineLocale.language_changed.connect(_apply_language)
	_apply_language(FrontlineLocale.current_language)
	get_viewport().size_changed.connect(_on_viewport_resized)
	_on_viewport_resized()


func get_elapsed_seconds() -> float:
	return _elapsed


func get_intro_progress() -> float:
	return clampf(_elapsed / FINAL_READY_AT, 0.0, 1.0)


func get_intro_stage() -> String:
	if _final_ready:
		return "title_card"
	if _elapsed >= FINAL_REVEAL_START:
		return "arabic_title"
	if _elapsed >= HERO_REVEAL_START:
		return "logo_scene"
	return "gold_particles"


func is_ready_for_continue() -> bool:
	return _final_ready


func _process(delta: float) -> void:
	if _is_finishing:
		return
	_elapsed += delta
	if not _intro_sound_played and _elapsed >= 0.12:
		_intro_sound_played = true
		FrontlineAudio.play_splash_reveal()
	if not _hero_sound_played and _elapsed >= HERO_REVEAL_START:
		_hero_sound_played = true
		FrontlineAudio.play_splash_transition()
	if not _title_sound_played and _elapsed >= FINAL_REVEAL_START:
		_title_sound_played = true
		FrontlineAudio.play_splash_transition()

	var word_alpha := smoothstep(1.45, 2.32, _elapsed) * (1.0 - smoothstep(2.58, 3.08, _elapsed))
	if is_instance_valid(_wordmark):
		_wordmark.modulate.a = word_alpha

	if is_instance_valid(_hero_artwork):
		var hero_alpha := smoothstep(2.45, 3.12, _elapsed) * (1.0 - smoothstep(4.48, 5.18, _elapsed))
		_hero_artwork.modulate.a = clampf(hero_alpha, 0.0, 1.0)
		_hero_artwork.visible = hero_alpha > 0.002
	if is_instance_valid(_title_artwork):
		var title_alpha := smoothstep(4.62, 5.48, _elapsed)
		_title_artwork.modulate.a = clampf(title_alpha, 0.0, 1.0)
		_title_artwork.visible = title_alpha > 0.002

	_update_artwork_motion()
	if _elapsed >= FINAL_READY_AT:
		_show_final_card()
	queue_redraw()


func _draw() -> void:
	var viewport := get_viewport_rect().size
	if viewport.x <= 0.0 or viewport.y <= 0.0:
		return
	draw_rect(Rect2(Vector2.ZERO, viewport), Color("#07111B"), true)
	if _elapsed >= HERO_REVEAL_START:
		return

	var center := Vector2(viewport.x * 0.5, viewport.y * 0.43)
	var min_axis := minf(viewport.x, viewport.y)
	for ring in range(4):
		var radius := min_axis * (0.18 + float(ring) * 0.075)
		draw_arc(center, radius, 0.0, TAU, 96, Color(0.72, 0.49, 0.25, 0.075 - float(ring) * 0.012), 1.1, true)

	var formation := smoothstep(0.18, WORD_FORM_SECONDS, _elapsed)
	var particle_alpha := 1.0 - smoothstep(2.48, 3.10, _elapsed)
	for index in range(_particle_targets.size()):
		var target: Vector2 = _particle_targets[index]
		var start: Vector2 = _particle_origins[index]
		var drift := Vector2(
			sin(_elapsed * 1.8 + float(index) * 0.73) * 3.1,
			cos(_elapsed * 1.45 + float(index) * 0.51) * 2.4
		) * (1.0 - formation)
		var point := start.lerp(target, formation) + drift
		var flicker := 0.68 + 0.32 * sin(_elapsed * 4.0 + float(index) * 0.91)
		draw_circle(point, 4.2, Color(1.0, 0.57, 0.20, 0.085 * particle_alpha))
		draw_circle(point, 1.0 + fposmod(float(index) * 0.37, 1.15), Color(1.0, 0.78, 0.43, particle_alpha * flicker))

	for index in range(46):
		var angle := float(index) * 2.399963
		var orbit := min_axis * (0.12 + 0.35 * fposmod(float(index) * 0.618, 1.0))
		var drift := Vector2(cos(angle + _elapsed * 0.13), sin(angle + _elapsed * 0.13)) * orbit
		var point := center + drift
		var sparkle := 0.18 + 0.42 * absf(sin(_elapsed * 2.1 + float(index)))
		draw_circle(point, 0.8 + fposmod(float(index) * 0.19, 1.1), Color(1.0, 0.66, 0.34, sparkle * particle_alpha))

	var underline_alpha := smoothstep(1.8, 2.6, _elapsed) * particle_alpha
	if underline_alpha > 0.0:
		draw_line(
			Vector2(viewport.x * 0.34, viewport.y * 0.515),
			Vector2(viewport.x * 0.66, viewport.y * 0.515),
			Color(0.88, 0.58, 0.26, underline_alpha * 0.72),
			1.8,
			true
		)


func _build_word_particle_points() -> Array[Vector2]:
	var points: Array[Vector2] = []
	var viewport := get_viewport_rect().size
	if viewport.x <= 0.0 or viewport.y <= 0.0:
		return points
	var cell := minf(viewport.x * 0.60 / 57.0, viewport.y * 0.30 / 7.0)
	cell = maxf(4.5, cell)
	var word_width := 57.0 * cell
	var left := (viewport.x - word_width) * 0.5
	var top := viewport.y * 0.43 - 3.5 * cell
	var cursor := 0.0
	for character in "FRONT LINE":
		if character == " ":
			cursor += 3.0 * cell
			continue
		var rows: Array = FRONTLINE_GLYPHS.get(character, [])
		for row in range(rows.size()):
			var glyph_row := String(rows[row])
			for column in range(glyph_row.length()):
				if glyph_row.substr(column, 1) != "1":
					continue
				var cell_origin := Vector2(left + (cursor + float(column)) * cell, top + float(row) * cell)
				for sample in range(3):
					var horizontal := 0.22 + float(sample) * 0.28
					var vertical := 0.38 + 0.24 * sin(float(sample) * PI)
					points.append(cell_origin + Vector2(cell * horizontal, cell * vertical))
		cursor += 6.0 * cell
	return points


func _rebuild_particle_layout() -> void:
	_particle_targets = _build_word_particle_points()
	_particle_origins.clear()
	var viewport := get_viewport_rect().size
	var center := Vector2(viewport.x * 0.5, viewport.y * 0.43)
	var min_axis := minf(viewport.x, viewport.y)
	for index in range(_particle_targets.size()):
		var angle := float(index) * 2.399963 + 0.61
		var radius := min_axis * (0.12 + 0.58 * fposmod(float(index) * 0.754877, 1.0))
		_particle_origins.append(center + Vector2(cos(angle), sin(angle)) * radius)


func _build_splash() -> void:
	var base := ColorRect.new()
	base.name = "FrontlineSplashBase"
	base.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	base.color = Color("#07111B")
	base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(base)

	_hero_artwork = _make_artwork("FrontlineSplashHeroArtwork", HERO_ART_PATH)
	add_child(_hero_artwork)
	_title_artwork = _make_artwork("FrontlineSplashTitleCard", TITLE_ART_PATH)
	add_child(_title_artwork)

	var image_shade := ColorRect.new()
	image_shade.name = "FrontlineSplashImageShade"
	image_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	image_shade.color = Color(0.012, 0.018, 0.028, 0.10)
	image_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(image_shade)

	_wordmark = Label.new()
	_wordmark.name = "SplashTitle"
	_wordmark.text = "FRONT LINE"
	_wordmark.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_wordmark.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_wordmark.add_theme_color_override("font_color", Color("#E6B66C"))
	_wordmark.add_theme_color_override("font_outline_color", Color("#3C2615"))
	_wordmark.add_theme_color_override("font_shadow_color", Color(0.95, 0.47, 0.12, 0.55))
	_wordmark.add_theme_constant_override("outline_size", 2)
	_wordmark.add_theme_constant_override("shadow_offset_x", 0)
	_wordmark.add_theme_constant_override("shadow_offset_y", 4)
	_wordmark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_wordmark.modulate.a = 0.0
	add_child(_wordmark)


func _make_artwork(node_name: String, resource_path: String) -> TextureRect:
	var artwork := TextureRect.new()
	artwork.name = node_name
	artwork.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	artwork.texture = load(resource_path) as Texture2D
	if artwork.texture == null:
		push_warning("FRONTLINE cinematic artwork could not be loaded: " + resource_path)
	artwork.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	artwork.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	artwork.mouse_filter = Control.MOUSE_FILTER_IGNORE
	artwork.modulate.a = 0.0
	artwork.visible = false
	return artwork


func _on_viewport_resized() -> void:
	var viewport := get_viewport_rect().size
	if is_instance_valid(_wordmark):
		_wordmark.anchor_left = 0.5
		_wordmark.anchor_right = 0.5
		_wordmark.anchor_top = 0.43
		_wordmark.anchor_bottom = 0.43
		var word_width := minf(900.0, viewport.x - 24.0)
		_wordmark.offset_left = -word_width * 0.5
		_wordmark.offset_right = word_width * 0.5
		_wordmark.offset_top = -58.0
		_wordmark.offset_bottom = 58.0
		_wordmark.add_theme_font_size_override("font_size", clampi(roundi(viewport.x * 0.066), 42, 82))
	for artwork in [_hero_artwork, _title_artwork]:
		if is_instance_valid(artwork):
			artwork.pivot_offset = viewport * 0.5
	_rebuild_particle_layout()


func _update_artwork_motion() -> void:
	var viewport := get_viewport_rect().size
	var t := clampf((_elapsed - HERO_REVEAL_START) / 3.2, 0.0, 1.0)
	if is_instance_valid(_hero_artwork):
		_hero_artwork.pivot_offset = viewport * 0.5
		_hero_artwork.scale = Vector2.ONE * (1.055 - 0.035 * t)
	if is_instance_valid(_title_artwork):
		var final_t := clampf((_elapsed - FINAL_REVEAL_START) / 3.0, 0.0, 1.0)
		_title_artwork.pivot_offset = viewport * 0.5
		_title_artwork.scale = Vector2.ONE * (1.035 - 0.025 * final_t)


func _show_final_card() -> void:
	if _final_ready:
		return
	_final_ready = true
	if is_instance_valid(_hero_artwork):
		_hero_artwork.modulate.a = 0.0
		_hero_artwork.visible = false
	if is_instance_valid(_title_artwork):
		_title_artwork.modulate.a = 1.0
		_title_artwork.visible = true


func _gui_input(event: InputEvent) -> void:
	if not _final_ready or _is_finishing:
		return
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed:
			accept_event()
			finish()
	elif event is InputEventMouseButton:
		var mouse := event as InputEventMouseButton
		if mouse.pressed and mouse.button_index == MOUSE_BUTTON_LEFT:
			accept_event()
			finish()


func _unhandled_key_input(event: InputEvent) -> void:
	if not _final_ready or _is_finishing or not event is InputEventKey:
		return
	var key := event as InputEventKey
	if key.pressed and not key.echo and key.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
		finish()
		get_viewport().set_input_as_handled()


func _apply_language(_language: String = "") -> void:
	layout_direction = Control.LAYOUT_DIRECTION_RTL if FrontlineLocale.current_language == "ar" else Control.LAYOUT_DIRECTION_LTR


func finish() -> void:
	if _is_finishing:
		return
	_is_finishing = true
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.72).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tween.finished.connect(_complete_finish)


func finish_immediately() -> void:
	if _is_finishing:
		return
	_is_finishing = true
	_complete_finish()


func _complete_finish() -> void:
	finished.emit()
	queue_free()
