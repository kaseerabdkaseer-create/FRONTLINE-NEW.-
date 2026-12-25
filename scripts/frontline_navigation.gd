extends RefCounted

const MAP_LIMIT := 276.0
const CELL_SIZE := 2.5
const GRID_CELLS := 221

var _grid: AStarGrid2D
var revision := 0

func _init() -> void:
	_rebuild_grid([])

func get_revision() -> int:
	return revision

func _world_to_cell(point: Vector2) -> Vector2i:
	var relative: Vector2 = (point - _grid.offset) / _grid.cell_size
	return Vector2i(roundi(relative.x), roundi(relative.y))

func rebuild(blockers: Array[Dictionary]) -> void:
	_rebuild_grid(blockers)
	revision += 1

func _rebuild_grid(blockers: Array[Dictionary]) -> void:
	_grid = AStarGrid2D.new()
	_grid.region = Rect2i(Vector2i.ZERO, Vector2i(GRID_CELLS, GRID_CELLS))
	_grid.cell_size = Vector2(CELL_SIZE, CELL_SIZE)
	_grid.offset = Vector2(-MAP_LIMIT, -MAP_LIMIT)
	_grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	_grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_grid.update()
	for blocker in blockers:
		var center: Vector2 = blocker.get("center", Vector2.ZERO)
		var half_size: Vector2 = blocker.get("half", Vector2.ONE)
		var extent := half_size + Vector2.ONE * float(blocker.get("clearance", 0.72))
		var min_cell: Vector2i = _world_to_cell(center - extent)
		var max_cell: Vector2i = _world_to_cell(center + extent)
		min_cell.x = clampi(min_cell.x, 0, GRID_CELLS - 1)
		min_cell.y = clampi(min_cell.y, 0, GRID_CELLS - 1)
		max_cell.x = clampi(max_cell.x, 0, GRID_CELLS - 1)
		max_cell.y = clampi(max_cell.y, 0, GRID_CELLS - 1)
		for x in range(min_cell.x, max_cell.x + 1):
			for z in range(min_cell.y, max_cell.y + 1):
				_grid.set_point_solid(Vector2i(x, z), true)

func find_path(from_world: Vector3, to_world: Vector3) -> Array[Vector3]:
	var result: Array[Vector3] = []
	if _grid == null:
		return result
	var start_point := Vector2(clampf(from_world.x, -MAP_LIMIT, MAP_LIMIT), clampf(from_world.z, -MAP_LIMIT, MAP_LIMIT))
	var end_point := Vector2(clampf(to_world.x, -MAP_LIMIT, MAP_LIMIT), clampf(to_world.z, -MAP_LIMIT, MAP_LIMIT))
	var start_id := _nearest_open_cell(start_point)
	var end_id := _nearest_open_cell(end_point)
	if start_id.x < 0 or end_id.x < 0:
		return result
	var raw_path: PackedVector2Array = _grid.get_point_path(start_id, end_id)
	if raw_path.is_empty():
		return result
	for point in _smooth_path(raw_path):
		result.append(Vector3(point.x, 0.0, point.y))
	if result.is_empty():
		var final_cell: Vector2 = _grid.get_point_position(end_id)
		result.append(Vector3(final_cell.x, 0.0, final_cell.y))
	var end_cell: Vector2i = _world_to_cell(end_point)
	if end_cell.x >= 0 and end_cell.y >= 0 and end_cell.x < GRID_CELLS and end_cell.y < GRID_CELLS and not _grid.is_point_solid(end_cell):
		var last_point: Vector3 = result[result.size() - 1]
		var last_distance := Vector2(last_point.x - end_point.x, last_point.z - end_point.y).length()
		if last_distance > 0.28 and _line_is_clear(Vector2(last_point.x, last_point.z), end_point):
			result.append(Vector3(end_point.x, 0.0, end_point.y))
	return result

func is_segment_walkable(from_point: Vector2, to_point: Vector2) -> bool:
	return _line_is_clear(from_point, to_point)

func _nearest_open_cell(point: Vector2) -> Vector2i:
	var seed: Vector2i = _world_to_cell(point)
	seed.x = clampi(seed.x, 0, GRID_CELLS - 1)
	seed.y = clampi(seed.y, 0, GRID_CELLS - 1)
	if not _grid.is_point_solid(seed):
		return seed
	for radius in range(1, 10):
		var best := Vector2i(-1, -1)
		var best_distance := INF
		for x in range(-radius, radius + 1):
			for z in range(-radius, radius + 1):
				if maxi(absi(x), absi(z)) != radius:
					continue
				var candidate: Vector2i = seed + Vector2i(x, z)
				if candidate.x < 0 or candidate.y < 0 or candidate.x >= GRID_CELLS or candidate.y >= GRID_CELLS or _grid.is_point_solid(candidate):
					continue
				var candidate_world: Vector2 = _grid.get_point_position(candidate)
				var distance: float = candidate_world.distance_squared_to(point)
				if distance < best_distance:
					best_distance = distance
					best = candidate
		if best.x >= 0:
			return best
	return Vector2i(-1, -1)

func _smooth_path(raw_path: PackedVector2Array) -> PackedVector2Array:
	var result := PackedVector2Array()
	if raw_path.is_empty():
		return result
	var anchor := 0
	while anchor < raw_path.size() - 1:
		var furthest := anchor + 1
		for candidate in range(raw_path.size() - 1, anchor, -1):
			if _line_is_clear(raw_path[anchor], raw_path[candidate]):
				furthest = candidate
				break
		result.append(raw_path[furthest])
		anchor = furthest
	return result

func _line_is_clear(from_point: Vector2, to_point: Vector2) -> bool:
	if _grid == null:
		return true
	var distance := from_point.distance_to(to_point)
	var samples := maxi(2, ceili(distance / (CELL_SIZE * 0.30)))
	for index in range(1, samples):
		var sample: Vector2 = from_point.lerp(to_point, float(index) / float(samples))
		var cell: Vector2i = _world_to_cell(sample)
		if cell.x < 0 or cell.y < 0 or cell.x >= GRID_CELLS or cell.y >= GRID_CELLS or _grid.is_point_solid(cell):
			return false
	return true
