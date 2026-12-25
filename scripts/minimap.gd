extends Control

func _ready() -> void:
	FrontlineLocale.language_changed.connect(_on_language_changed)


func _on_language_changed(_language: String) -> void:
	queue_redraw()


var unit_points: Array = []
var structure_points: Array = []
var site_points: Array = []

const LIMIT := 48.0
const PLAYER := Color(0.12, 0.76, 0.92)
const RIVAL := Color(0.96, 0.38, 0.24)
const NEUTRAL := Color(0.72, 0.75, 0.70)

func set_world_state(units: Array, structures: Array, sites: Array) -> void:
	unit_points = units
	structure_points = structures
	site_points = sites
	queue_redraw()


func _draw() -> void:
	var bounds := Rect2(Vector2.ZERO, size)
	draw_rect(bounds, Color(0.018, 0.035, 0.042, 0.96), true)
	draw_rect(bounds, Color(0.28, 0.48, 0.51, 0.95), false, 1.5)

	var inner := Rect2(Vector2(10.0, 10.0), size - Vector2(20.0, 20.0))
	draw_rect(inner, Color(0.12, 0.18, 0.17, 0.86), true)
	for i in range(1, 4):
		var x := inner.position.x + inner.size.x * float(i) / 4.0
		var y := inner.position.y + inner.size.y * float(i) / 4.0
		draw_line(Vector2(x, inner.position.y), Vector2(x, inner.end.y), Color(0.45, 0.56, 0.51, 0.18), 1.0)
		draw_line(Vector2(inner.position.x, y), Vector2(inner.end.x, y), Color(0.45, 0.56, 0.51, 0.18), 1.0)

	draw_line(_map(Vector2(-24.0, 0.0)), _map(Vector2(24.0, 0.0)), Color(0.65, 0.70, 0.62, 0.22), 2.0)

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
		draw_circle(point, 2.0, tint)

	draw_string(get_theme_default_font(), Vector2(9.0, 19.0), FrontlineLocale.text_for("minimap.field_map"), HORIZONTAL_ALIGNMENT_LEFT, -1.0, 13, Color(0.83, 0.90, 0.87))


func _map(world_point: Vector2) -> Vector2:
	var margin := Vector2(10.0, 10.0)
	var usable := size - margin * 2.0
	var normalized := (world_point + Vector2(LIMIT, LIMIT)) / (LIMIT * 2.0)
	return margin + Vector2(normalized.x * usable.x, normalized.y * usable.y)
