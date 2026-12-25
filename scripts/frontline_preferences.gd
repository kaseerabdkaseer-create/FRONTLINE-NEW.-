extends Node

signal setting_changed(key: String, value: Variant)

const SETTINGS_PATH := "user://frontline_preferences.cfg"
const DEFAULTS := {
	"graphics_quality": "medium",
	"camera_speed": 1.0,
	"edge_scroll": true,
	"fullscreen": false,
	"vsync": true
}

var _values: Dictionary = DEFAULTS.duplicate(true)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_load()
	_apply_display_preferences()


func _load() -> void:
	_values = DEFAULTS.duplicate(true)
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) != OK:
		return
	for key in DEFAULTS:
		if config.has_section_key("preferences", key):
			_values[key] = _validate_value(String(key), config.get_value("preferences", key))


func _validate_value(key: String, value: Variant) -> Variant:
	match key:
		"graphics_quality":
			var quality := String(value)
			return quality if ["low", "medium", "high"].has(quality) else "medium"
		"camera_speed":
			return clampf(float(value), 0.5, 2.0)
		"edge_scroll", "fullscreen", "vsync":
			return bool(value)
		_:
			return value


func get_setting(key: String, fallback: Variant = null) -> Variant:
	return _values.get(key, fallback)


func set_setting(key: String, value: Variant) -> void:
	if not DEFAULTS.has(key):
		push_warning("Ignored unknown FRONTLINE preference: " + key)
		return
	var safe_value: Variant = _validate_value(key, value)
	if _values.get(key) == safe_value:
		return
	_values[key] = safe_value
	_save()
	if key == "fullscreen" or key == "vsync":
		_apply_display_preferences()
	setting_changed.emit(key, safe_value)


func reset_to_defaults() -> void:
	_values = DEFAULTS.duplicate(true)
	_save()
	_apply_display_preferences()
	for key in _values:
		setting_changed.emit(String(key), _values[key])


func _save() -> void:
	var config := ConfigFile.new()
	for key in _values:
		config.set_value("preferences", key, _values[key])
	config.save(SETTINGS_PATH)


func is_mobile_platform() -> bool:
	return OS.get_name() == "Android" or OS.get_name() == "iOS"


func _apply_display_preferences() -> void:
	if is_mobile_platform() or OS.get_name() == "Web" or DisplayServer.get_name() == "headless":
		return
	var mode := DisplayServer.WINDOW_MODE_FULLSCREEN if bool(_values.get("fullscreen", false)) else DisplayServer.WINDOW_MODE_WINDOWED
	DisplayServer.window_set_mode(mode)
	var vsync_mode := DisplayServer.VSYNC_ENABLED if bool(_values.get("vsync", true)) else DisplayServer.VSYNC_DISABLED
	DisplayServer.window_set_vsync_mode(vsync_mode)
