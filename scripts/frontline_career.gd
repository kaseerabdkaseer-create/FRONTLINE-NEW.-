extends Node

const CAREER_PATH := "user://frontline_career.json"
const CAREER_SCHEMA := 1
const MAX_RECENT_RESULTS := 10

var _data: Dictionary = {
	"schema": CAREER_SCHEMA,
	"matches": 0,
	"wins": 0,
	"losses": 0,
	"draws": 0,
	"recent": []
}


func _ready() -> void:
	_load()


func get_stats() -> Dictionary:
	return {
		"matches": int(_data.get("matches", 0)),
		"wins": int(_data.get("wins", 0)),
		"losses": int(_data.get("losses", 0)),
		"draws": int(_data.get("draws", 0))
	}


func get_recent_results() -> Array:
	var recent: Variant = _data.get("recent", [])
	return recent.duplicate(true) if recent is Array else []


func record_match(result: String, reason: String, mission: String, duration: float, player_score: int, rival_score: int) -> Dictionary:
	var safe_result := result if ["win", "loss", "draw"].has(result) else "draw"
	var recent := get_recent_results()
	var entry := {
		"result": safe_result,
		"reason": reason.left(24),
		"mission": mission.left(48),
		"duration_seconds": maxi(0, roundi(duration)),
		"player_score": maxi(0, player_score),
		"rival_score": maxi(0, rival_score),
		"completed_at": Time.get_datetime_string_from_system(false, true)
	}
	recent.push_front(entry)
	while recent.size() > MAX_RECENT_RESULTS:
		recent.pop_back()
	_data["recent"] = recent
	_data["matches"] = int(_data.get("matches", 0)) + 1
	var count_key := "wins" if safe_result == "win" else ("losses" if safe_result == "loss" else "draws")
	_data[count_key] = int(_data.get(count_key, 0)) + 1
	_data["schema"] = CAREER_SCHEMA
	_save()
	return get_stats()


func _load() -> void:
	if not FileAccess.file_exists(CAREER_PATH):
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(CAREER_PATH))
	if not parsed is Dictionary:
		return
	var schema := int(parsed.get("schema", 0))
	if schema < 1 or schema > CAREER_SCHEMA:
		return
	for key in ["matches", "wins", "losses", "draws"]:
		_data[key] = clampi(int(parsed.get(key, 0)), 0, 100000000)
	var recent: Variant = parsed.get("recent", [])
	if recent is Array:
		var sanitized: Array[Dictionary] = []
		for item in recent.slice(0, MAX_RECENT_RESULTS):
			if not item is Dictionary or not ["win", "loss", "draw"].has(String(item.get("result", ""))):
				continue
			sanitized.append({
				"result": String(item.get("result")),
				"reason": String(item.get("reason", "")).left(24),
				"mission": String(item.get("mission", "")).left(48),
				"duration_seconds": clampi(int(item.get("duration_seconds", 0)), 0, 86400),
				"player_score": clampi(int(item.get("player_score", 0)), 0, 100000000),
				"rival_score": clampi(int(item.get("rival_score", 0)), 0, 100000000),
				"completed_at": String(item.get("completed_at", "")).left(32)
			})
		_data["recent"] = sanitized


func _save() -> void:
	var file := FileAccess.open(CAREER_PATH, FileAccess.WRITE)
	if file == null:
		push_warning("FRONTLINE career record could not be saved: " + error_string(FileAccess.get_open_error()))
		return
	file.store_string(JSON.stringify(_data))
	file.close()
