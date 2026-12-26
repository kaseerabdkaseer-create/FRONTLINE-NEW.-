extends Control

signal location_requested(position: Vector2)

var unit_points: Array = []
var structure_points: Array = []
var site_points: Array = []
var camera_focus := Vector2.ZERO
var camera_half_extents := Vector2(12.0, 8.0)
var explored_cells: Array = []
var resource_points: Array = []
var _mouse_dragging := false
var _drag_touch_index := -1

const LIMIT := 340.0
const FOG_GRID_COUNT := 24
const FOG_CELL_SIZE := 28.333333
const PLAYER := Color(0.12, 0.76, 0.92)
const RIVAL := Color(0.96, 0.38, 0.24)
const NEUTRAL := Color(0.72, 0.75, 0.70)

func _ready() -> void:
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FrontlineLocale.language_changed.connect(_on_language_changed)
	_on_language_changed(FrontlineLocale.current_language)


func _on_language_changed(_language: String) -> void:
	tooltip_text = FrontlineLocale.text_for("minimap.drag_hint")
	queue_redraw()


func set_world_state(units: Array, structures: Array, sites: Array, focus: Vector2 = Vector2.ZERO, half_extents: Vector2 = Vector2(12.0, 8.0), fog_mask: Array = [], discovered_resources: Array = []) -> void:
	unit_points = units
	structure_points = structures
	site_points = sites
	camera_focus = focus
	camera_half_extents = half_extents
	explored_cells = fog_mask
	resource_points = discovered_resources
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mouse_event := event as InputEventMouseButton
		if mouse_event.button_index == MOUSE_BUTTON_LEFT:
			if mouse_event.pressed:
				_mouse_dragging = true
				_request_location(mouse_event.position)
			else:
				_mouse_dragging = false
			accept_event()
	elif event is InputEventMouseMotion:
		var mouse_motion := event as InputEventMouseMotion
		if _mouse_dragging and (mouse_motion.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
			_request_location(mouse_motion.position)
			accept_event()
	elif event is InputEventScreenTouch:
		var touch_event := event as InputEventScreenTouch
		if touch_event.pressed:
			if _drag_touch_index == -1:
				_drag_touch_index = touch_event.index
				_request_location(touch_event.position)
				accept_event()
		elif touch_event.index == _drag_touch_index:
			_drag_touch_index = -1
			accept_event()
	elif event is InputEventScreenDrag:
		var drag_event := event as InputEventScreenDrag
		if drag_event.index == _drag_touch_index:
			_request_location(drag_event.position)
			accept_event()


func _request_location(local_position: Vector2) -> void:
	location_requested.emit(_world_from_local(local_position))


func _world_from_local(local_position: Vector2) -> Vector2:
	var margin := Vector2(10.0, 10.0)
	var usable := size - margin * 2.0
	if usable.x <= 1.0 or usable.y <= 1.0:
		return Vector2.ZERO
	var normalized := (local_position - margin) / usable
	normalized.x = clampf(normalized.x, 0.0, 1.0)
	normalized.y = clampf(normalized.y, 0.0, 1.0)
	return (normalized * 2.0 - Vector2.ONE) * LIMIT


func _draw() -> void:
	var bounds := Rect2(Vector2.ZERO, size)
	draw_rect(bounds, Color(0.045, 0.085, 0.082, 0.96), true)
	draw_rect(bounds, Color(0.28, 0.48, 0.51, 0.95), false, 1.5)

	var inner := Rect2(Vector2(10.0, 10.0), size - Vector2(20.0, 20.0))
	draw_rect(inner, Color(0.16, 0.23, 0.19, 0.90), true)
	for i in range(1, 4):
		var x := inner.position.x + inner.size.x * float(i) / 4.0
		var y := inner.position.y + inner.size.y * float(i) / 4.0
		draw_line(Vector2(x, inner.position.y), Vector2(x, inner.end.y), Color(0.45, 0.56, 0.51, 0.18), 1.0)
		draw_line(Vector2(inner.position.x, y), Vector2(inner.end.x, y), Color(0.45, 0.56, 0.51, 0.18), 1.0)

	# Readable terrain landmarks: forest belts and a clear service route.
	var grove_color := Color(0.14, 0.37, 0.22, 0.50)
	for grove in [Vector2(-49.0, -44.0), Vector2(49.0, -44.0), Vector2(-49.0, 44.0), Vector2(49.0, 44.0), Vector2(-224.0, -218.0), Vector2(-224.0, 0.0), Vector2(-224.0, 218.0), Vector2(224.0, -218.0), Vector2(224.0, 0.0), Vector2(224.0, 218.0), Vector2(0.0, -226.0), Vector2(0.0, 226.0)]:
		var point := _map(grove)
		draw_circle(point, 11.0, Color(grove_color.r, grove_color.g, grove_color.b, 0.18))
		for tree_index in range(4):
			var offset := Vector2(float(tree_index % 2) * 7.0 - 3.5, float(tree_index / 2) * 7.0 - 3.5)
			draw_circle(point + offset, 2.7, grove_color)
	draw_line(_map(Vector2(-27.0, 0.0)), _map(Vector2(27.0, 0.0)), Color(0.76, 0.72, 0.58, 0.42), 3.0)
	draw_line(_map(Vector2(-24.0, 0.0)), _map(Vector2(24.0, 0.0)), Color(0.65, 0.70, 0.62, 0.22), 1.2)

	# Hide undiscovered sectors on the tactical map as well as on the battlefield.
	if explored_cells.size() == FOG_GRID_COUNT * FOG_GRID_COUNT:
		for cell_x in range(FOG_GRID_COUNT):
			for cell_z in range(FOG_GRID_COUNT):
				var fog_index := cell_x * FOG_GRID_COUNT + cell_z
				if bool(explored_cells[fog_index]):
					continue
				var world_top_left := Vector2(-LIMIT + float(cell_x) * FOG_CELL_SIZE, -LIMIT + float(cell_z) * FOG_CELL_SIZE)
				var world_bottom_right := world_top_left + Vector2(FOG_CELL_SIZE, FOG_CELL_SIZE)
				var screen_top_left := _map(world_top_left)
				var screen_bottom_right := _map(world_bottom_right)
				draw_rect(Rect2(screen_top_left, screen_bottom_right - screen_top_left), Color(0.028, 0.046, 0.055, 0.88), true)

	for resource in resource_points:
		var point := _map(Vector2(float(resource.get("x", 0.0)), float(resource.get("z", 0.0))))
		draw_circle(point, 5.2, Color(0.91, 0.72, 0.34, 0.96))
		draw_arc(point, 5.2, 0.0, TAU, 18, Color(0.98, 0.90, 0.64, 0.95), 1.1, true)

	for site in site_points:
		var point := _map(Vector2(float(site.get("x", 0.0)), float(site.get("z", 0.0))))
		var owner := int(site.get("owner", 0))
		var tint := PLAYER if owner == 1 else (RIVAL if owner == -1 else NEUTRAL)
		draw_circle(point, 5.2, Color(tint.r, tint.g, tint.b, 0.18))
		draw_arc(point, 5.2, 0.0, TAU, 24, tint, 1.5, true)

	for building in structure_points:
		var point := _map(Vector2(float(building.get("x", 0.0)), float(building.get("z", 0.0))))
		var tint := PLAYER if int(building.get("team", 1)) == 1 else RIVAL
		draw_rect(Rect2(point - Vector2(3.3, 2.7), Vector2(6.6, 5.4)), tint, true)

	for unit in unit_points:
		var point := _map(Vector2(float(unit.get("x", 0.0)), float(unit.get("z", 0.0))))
		var tint := PLAYER if int(unit.get("team", 1)) == 1 else RIVAL
		draw_circle(point, 2.8 if int(unit.get("team", 1)) == 1 else 2.2, tint)

	var viewport_min := _map(camera_focus - camera_half_extents)
	var viewport_max := _map(camera_focus + camera_half_extents)
	var viewport_rect := Rect2(viewport_min, viewport_max - viewport_min)
	draw_rect(viewport_rect, Color(0.75, 0.95, 0.88, 0.06), true)
	draw_rect(viewport_rect, Color(0.86, 0.96, 0.91, 0.90), false, 1.8)
	draw_string(get_theme_default_font(), Vector2(9.0, 19.0), FrontlineLocale.text_for("minimap.field_map"), HORIZONTAL_ALIGNMENT_LEFT, -1.0, 13, Color(0.83, 0.90, 0.87))


func _map(world_point: Vector2) -> Vector2:
	var margin := Vector2(10.0, 10.0)
	var usable := size - margin * 2.0
	var normalized := (world_point + Vector2(LIMIT, LIMIT)) / (LIMIT * 2.0)
	return margin + Vector2(normalized.x * usable.x, normalized.y * usable.y)
