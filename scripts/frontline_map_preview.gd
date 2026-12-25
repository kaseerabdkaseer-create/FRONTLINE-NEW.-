extends Control

var map_id := "relay_plateau"

func set_map(value: String) -> void:
	map_id = value
	queue_redraw()

func _draw() -> void:
	var rect := Rect2(Vector2.ZERO, size)
	var background := Color(0.055, 0.095, 0.095)
	var land := Color(0.20, 0.28, 0.26)
	var accent := Color(0.82, 0.58, 0.25)
	var water := Color(0.10, 0.34, 0.39)
	if map_id == "frostline":
		background = Color(0.055, 0.105, 0.15)
		land = Color(0.39, 0.49, 0.53)
		accent = Color(0.67, 0.85, 0.90)
		water = Color(0.15, 0.38, 0.57)
	elif map_id == "redstone":
		background = Color(0.16, 0.085, 0.055)
		land = Color(0.43, 0.25, 0.16)
		accent = Color(0.95, 0.64, 0.31)
		water = Color(0.26, 0.22, 0.18)
	elif map_id == "greenbelt":
		background = Color(0.025, 0.085, 0.065)
		land = Color(0.15, 0.31, 0.18)
		accent = Color(0.55, 0.78, 0.38)
		water = Color(0.08, 0.38, 0.39)
	elif map_id == "harbor_district":
		background = Color(0.045, 0.12, 0.16)
		land = Color(0.28, 0.37, 0.38)
		accent = Color(0.38, 0.84, 0.84)
		water = Color(0.06, 0.30, 0.42)
	elif map_id == "pine_valley":
		background = Color(0.025, 0.12, 0.08)
		land = Color(0.12, 0.28, 0.18)
		accent = Color(0.72, 0.82, 0.44)
		water = Color(0.12, 0.34, 0.26)
	draw_rect(rect, background, true)
	var field := rect.grow(-14.0)
	draw_rect(field, land, true)
	for i in range(5):
		var inset := float(i) * 11.0
		var contour := Rect2(field.position + Vector2(16.0 + inset, 9.0 + inset), field.size - Vector2(32.0 + inset * 2.0, 18.0 + inset * 2.0))
		if contour.size.x > 12.0 and contour.size.y > 12.0:
			draw_rect(contour, Color(accent.r, accent.g, accent.b, 0.09 + float(i) * 0.015), false, 1.2)
	for x in range(1, 6):
		var px := field.position.x + field.size.x * float(x) / 6.0
		draw_line(Vector2(px, field.position.y), Vector2(px, field.end.y), Color(0.78, 0.88, 0.84, 0.10), 1.0)
	for y in range(1, 4):
		var py := field.position.y + field.size.y * float(y) / 4.0
		draw_line(Vector2(field.position.x, py), Vector2(field.end.x, py), Color(0.78, 0.88, 0.84, 0.10), 1.0)
	if map_id == "harbor_district":
		for index in range(4):
			var x := field.position.x + field.size.x * (0.16 + 0.68 * float(index) / 3.0)
			draw_rect(Rect2(Vector2(x - 9.0, field.position.y + 10.0), Vector2(18.0, field.size.y - 20.0)), Color(0.04, 0.24, 0.31, 0.48), true)
		for row in range(3):
			var py := field.position.y + field.size.y * (0.22 + 0.28 * float(row))
			draw_line(Vector2(field.position.x + 8.0, py), Vector2(field.end.x - 8.0, py), water, 7.0)
	elif map_id == "pine_valley":
		for side in [-1.0, 1.0]:
			for row in range(3):
				var x := field.position.x + field.size.x * (0.12 if side < 0.0 else 0.88)
				var y := field.position.y + field.size.y * (0.22 + 0.27 * float(row))
				for tree_index in range(4):
					draw_circle(Vector2(x + float(tree_index) * side * 4.5, y + float(tree_index % 2) * 4.0), 4.2, Color(0.06, 0.18, 0.11, 0.88))
			var y_mid := field.position.y + field.size.y * 0.50
			draw_line(Vector2(field.position.x + field.size.x * 0.18, y_mid), Vector2(field.position.x + field.size.x * 0.82, y_mid), water, 8.0)
	elif map_id == "frostline":
		var river := PackedVector2Array([
			Vector2(field.position.x + field.size.x * 0.28, field.position.y),
			Vector2(field.position.x + field.size.x * 0.43, field.position.y + field.size.y * 0.30),
			Vector2(field.position.x + field.size.x * 0.34, field.position.y + field.size.y * 0.58),
			Vector2(field.position.x + field.size.x * 0.55, field.end.y)
		])
		draw_polyline(river, water, 18.0, true)
	elif map_id == "redstone":
		for i in range(4):
			var x := field.position.x + field.size.x * (0.16 + 0.21 * float(i))
			draw_arc(Vector2(x, field.position.y + field.size.y * 0.50), 22.0 + float(i) * 4.0, 0.2, 2.8, 24, Color(accent.r, accent.g, accent.b, 0.32), 2.2, true)
	elif map_id == "greenbelt":
		var river := PackedVector2Array([
			Vector2(field.position.x + field.size.x * 0.70, field.position.y),
			Vector2(field.position.x + field.size.x * 0.62, field.position.y + field.size.y * 0.22),
			Vector2(field.position.x + field.size.x * 0.76, field.position.y + field.size.y * 0.43),
			Vector2(field.position.x + field.size.x * 0.64, field.position.y + field.size.y * 0.66),
			Vector2(field.position.x + field.size.x * 0.72, field.end.y)
		])
		draw_polyline(river, water, 16.0, true)
		draw_line(river[1] + Vector2(-14.0, 0.0), river[1] + Vector2(14.0, 0.0), accent, 3.0)
		draw_line(river[3] + Vector2(-14.0, 0.0), river[3] + Vector2(14.0, 0.0), accent, 3.0)
	else:
		draw_line(Vector2(field.position.x + 8.0, field.position.y + field.size.y * 0.50), Vector2(field.end.x - 8.0, field.position.y + field.size.y * 0.50), water, 13.0)
		draw_line(Vector2(field.position.x + 8.0, field.position.y + field.size.y * 0.50), Vector2(field.end.x - 8.0, field.position.y + field.size.y * 0.50), accent, 1.3)
	# Forest belts and natural landmarks make each theatre readable before deployment.
	var tree_tint := Color(0.10, 0.24, 0.16, 0.82)
	if map_id == "frostline":
		tree_tint = Color(0.42, 0.67, 0.75, 0.86)
	elif map_id == "redstone":
		tree_tint = Color(0.49, 0.31, 0.15, 0.88)
	elif map_id == "greenbelt":
		tree_tint = Color(0.065, 0.23, 0.12, 0.92)
	var grove_points: Array[Vector2] = [
		Vector2(field.position.x + field.size.x * 0.14, field.position.y + field.size.y * 0.16),
		Vector2(field.position.x + field.size.x * 0.86, field.position.y + field.size.y * 0.16),
		Vector2(field.position.x + field.size.x * 0.14, field.position.y + field.size.y * 0.84),
		Vector2(field.position.x + field.size.x * 0.86, field.position.y + field.size.y * 0.84)
	]
	for grove_value in grove_points:
		var grove: Vector2 = grove_value
		for tree_index in range(5):
			var offset: Vector2 = Vector2(float(tree_index % 3) * 4.0 - 4.0, float(tree_index / 3) * 4.0 - 2.0)
			var canopy_point: Vector2 = grove + offset
			draw_circle(canopy_point, 3.2, tree_tint)
			draw_arc(canopy_point, 3.2, 0.0, TAU, 12, Color(0.78, 0.88, 0.78, 0.40), 0.7, true)

	# Command bases, neutral relays and the route are shown with separate symbols.
	for base_side in [-1.0, 1.0]:
		var base_point := Vector2(field.position.x + field.size.x * (0.22 if base_side < 0.0 else 0.78), field.position.y + field.size.y * 0.50)
		draw_rect(Rect2(base_point - Vector2(8.0, 6.0), Vector2(16.0, 12.0)), Color(0.055, 0.095, 0.11, 0.92), true)
		draw_rect(Rect2(base_point - Vector2(8.0, 6.0), Vector2(16.0, 12.0)), accent, false, 1.2)
	for i in range(7):
		var px := field.position.x + field.size.x * (0.12 + float(i % 4) * 0.24)
		var py := field.position.y + field.size.y * (0.22 + float(i / 4) * 0.48)
		draw_circle(Vector2(px, py), 4.0, Color(0.88, 0.93, 0.88, 0.78))
		draw_arc(Vector2(px, py), 8.0, 0.0, TAU, 24, accent, 1.2, true)
	draw_rect(rect, Color(0.45, 0.75, 0.74, 0.75), false, 1.5)
