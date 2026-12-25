extends ScrollContainer

var _summary: Label
var _economy_help: Label
var _tasks: Dictionary = {}
var _snapshot: Dictionary = {}


func _ready() -> void:
	horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	custom_minimum_size = Vector2(0.0, 150.0)
	FrontlineLocale.language_changed.connect(_apply_language)
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 7)
	add_child(content)
	_summary = Label.new()
	_summary.text = FrontlineLocale.text_for("ops.summary")
	_summary.add_theme_font_size_override("font_size", 12)
	_summary.add_theme_color_override("font_color", Color(0.55, 0.86, 0.85))
	_summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(_summary)
	_economy_help = Label.new()
	_economy_help.text = FrontlineLocale.text_for("ops.economy_help")
	_economy_help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_economy_help.add_theme_font_size_override("font_size", 11)
	_economy_help.add_theme_color_override("font_color", Color(0.70, 0.82, 0.79))
	content.add_child(_economy_help)
	_add_task(content, "relay_control", "ops.primary", 2.0, Color(0.18, 0.78, 0.82))
	_add_task(content, "extractors", "ops.industry", 2.0, Color(0.85, 0.67, 0.34))
	_add_task(content, "research_labs", "ops.technology", 1.0, Color(0.64, 0.77, 0.94))
	_add_task(content, "field_units", "ops.readiness", 8.0, Color(0.56, 0.80, 0.63))


func _add_task(parent: VBoxContainer, key: String, title: String, maximum: float, accent: Color) -> void:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", _card_style())
	parent.add_child(card)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 3)
	card.add_child(column)
	var heading := HBoxContainer.new()
	heading.add_theme_constant_override("separation", 8)
	column.add_child(heading)
	var name_label := Label.new()
	name_label.set_meta("frontline_translation_key", title)
	name_label.text = FrontlineLocale.text_for(title)
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.add_theme_font_size_override("font_size", 12)
	name_label.add_theme_color_override("font_color", Color(0.86, 0.92, 0.90))
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	heading.add_child(name_label)
	var value_label := Label.new()
	value_label.text = "0 / %d" % int(maximum)
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	value_label.add_theme_font_size_override("font_size", 11)
	value_label.add_theme_color_override("font_color", accent)
	heading.add_child(value_label)
	var progress := ProgressBar.new()
	progress.min_value = 0.0
	progress.max_value = maximum
	progress.value = 0.0
	progress.show_percentage = false
	progress.custom_minimum_size = Vector2(0.0, 7.0)
	var background := StyleBoxFlat.new()
	background.bg_color = Color(0.035, 0.065, 0.070)
	background.corner_radius_top_left = 4
	background.corner_radius_top_right = 4
	background.corner_radius_bottom_left = 4
	background.corner_radius_bottom_right = 4
	progress.add_theme_stylebox_override("background", background)
	var fill := StyleBoxFlat.new()
	fill.bg_color = accent
	fill.corner_radius_top_left = 4
	fill.corner_radius_top_right = 4
	fill.corner_radius_bottom_left = 4
	fill.corner_radius_bottom_right = 4
	progress.add_theme_stylebox_override("fill", fill)
	column.add_child(progress)
	_tasks[key] = {"maximum": maximum, "value": value_label, "bar": progress, "title": name_label, "title_key": title}


func update_state(unit_rows: Array, building_rows: Array, relay_rows: Array, resource_rows: Dictionary) -> void:
	var relay_count := 0
	for relay in relay_rows:
		if relay is Dictionary and int(relay.get("owner", 0)) == 1:
			relay_count += 1
	var extractor_count := 0
	var lab_count := 0
	for building in building_rows:
		if not (building is Dictionary) or int(building.get("team", -1)) != 1:
			continue
		match String(building.get("kind", "")):
			"extractor":
				extractor_count += 1
			"research_lab":
				lab_count += 1
	var unit_count := 0
	for actor in unit_rows:
		if actor is Dictionary and int(actor.get("team", -1)) == 1:
			unit_count += 1
	_set_task("relay_control", float(relay_count))
	_set_task("extractors", float(extractor_count))
	_set_task("research_labs", float(lab_count))
	_set_task("field_units", float(unit_count))
	_snapshot = {
		"relay_control": mini(relay_count, 2),
		"extractors": mini(extractor_count, 2),
		"research_labs": mini(lab_count, 1),
		"field_units": mini(unit_count, 8)
	}
	_summary.text = "%s   •   ALLOY %d   •   ENERGY %d" % [
		FrontlineLocale.text_for("ops.summary"),
		int(float(resource_rows.get("alloy", 0.0))),
		int(float(resource_rows.get("energy", 0.0)))
	]


func _set_task(key: String, amount: float) -> void:
	var task: Dictionary = _tasks.get(key, {})
	if task.is_empty():
		return
	var maximum := float(task["maximum"])
	var safe_amount := clampf(amount, 0.0, maximum)
	var progress := task["bar"] as ProgressBar
	var label := task["value"] as Label
	progress.value = safe_amount
	label.text = FrontlineLocale.text_for("ops.complete") if safe_amount >= maximum else "%d / %d" % [int(safe_amount), int(maximum)]


func get_progress_snapshot() -> Dictionary:
	return _snapshot.duplicate(true)


func _card_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.025, 0.055, 0.060, 0.94)
	style.border_color = Color(0.15, 0.30, 0.31, 0.72)
	style.border_width_left = 1
	style.border_width_right = 1
	style.border_width_top = 1
	style.border_width_bottom = 1
	style.corner_radius_top_left = 8
	style.corner_radius_top_right = 8
	style.corner_radius_bottom_left = 8
	style.corner_radius_bottom_right = 8
	style.content_margin_left = 10.0
	style.content_margin_right = 10.0
	style.content_margin_top = 5.0
	style.content_margin_bottom = 5.0
	return style


func _apply_language(_language: String = "") -> void:
	_summary.text = FrontlineLocale.text_for("ops.summary")
	if is_instance_valid(_economy_help):
		_economy_help.text = FrontlineLocale.text_for("ops.economy_help")
	for key in _tasks.keys():
		var task: Dictionary = _tasks[key]
		var title_label := task.get("title") as Label
		if is_instance_valid(title_label):
			title_label.text = FrontlineLocale.text_for(String(task.get("title_key", "")))
	for key in ["relay_control", "extractors", "research_labs", "field_units"]:
		var task: Dictionary = _tasks.get(key, {})
		if task.is_empty():
			continue
		var amount := float(task["bar"].value)
		_set_task(key, amount)
