extends ScrollContainer

var _summary: Label
var _economy_help: Label
var _next_step: Label
var _tasks: Dictionary = {}
var _snapshot: Dictionary = {}


func _ready() -> void:
	horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	custom_minimum_size = Vector2(0.0, 174.0)
	FrontlineLocale.language_changed.connect(_apply_language)
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 9)
	add_child(content)

	_summary = _label("ops.summary", 15, Color(0.66, 0.89, 0.85))
	content.add_child(_summary)

	var next_card := PanelContainer.new()
	next_card.name = "RecommendedStepCard"
	next_card.add_theme_stylebox_override("panel", _next_style())
	content.add_child(next_card)
	var next_column := VBoxContainer.new()
	next_column.add_theme_constant_override("separation", 5)
	next_card.add_child(next_column)
	var next_heading := _label("ops.next_step", 13, Color(0.95, 0.82, 0.57))
	next_column.add_child(next_heading)
	_next_step = _label("ops.next_scout", 15, Color(0.94, 0.97, 0.91))
	_next_step.name = "RecommendedStepText"
	_next_step.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	next_column.add_child(_next_step)

	_economy_help = _label("ops.economy_help", 14, Color(0.77, 0.88, 0.83))
	_economy_help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(_economy_help)

	_add_task(content, "relay_control", "ops.primary", 2.0, Color(0.18, 0.78, 0.82))
	_add_task(content, "extractors", "ops.industry", 2.0, Color(0.85, 0.67, 0.34))
	_add_task(content, "research_labs", "ops.technology", 1.0, Color(0.64, 0.77, 0.94))
	_add_task(content, "field_units", "ops.readiness", 8.0, Color(0.56, 0.80, 0.63))
	_add_task(content, "logistics", "ops.logistics", 2.0, Color(0.82, 0.70, 0.38))
	_add_task(content, "logistics", "ops.logistics", 2.0, Color(0.82, 0.70, 0.38))


func _label(key: String, size: int, tint: Color) -> Label:
	var label := Label.new()
	label.set_meta("frontline_translation_key", key)
	label.text = FrontlineLocale.text_for(key)
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", tint)
	return label


func _add_task(parent: VBoxContainer, key: String, title: String, maximum: float, accent: Color) -> void:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", _card_style())
	parent.add_child(card)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 4)
	card.add_child(column)
	var heading := HBoxContainer.new()
	heading.add_theme_constant_override("separation", 8)
	column.add_child(heading)
	var name_label := _label(title, 14, Color(0.89, 0.94, 0.91))
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	heading.add_child(name_label)
	var value_label := Label.new()
	value_label.text = "0 / %d" % int(maximum)
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	value_label.add_theme_font_size_override("font_size", 13)
	value_label.add_theme_color_override("font_color", accent)
	heading.add_child(value_label)
	var progress := ProgressBar.new()
	progress.min_value = 0.0
	progress.max_value = maximum
	progress.value = 0.0
	progress.show_percentage = false
	progress.custom_minimum_size = Vector2(0.0, 9.0)
	var background := StyleBoxFlat.new()
	background.bg_color = Color(0.075, 0.12, 0.12, 0.98)
	background.set_corner_radius_all(4)
	progress.add_theme_stylebox_override("background", background)
	var fill := StyleBoxFlat.new()
	fill.bg_color = accent
	fill.set_corner_radius_all(4)
	progress.add_theme_stylebox_override("fill", fill)
	column.add_child(progress)
	_tasks[key] = {"maximum": maximum, "value": value_label, "bar": progress, "title": name_label, "title_key": title}


func update_state(unit_rows: Array, building_rows: Array, relay_rows: Array, resource_rows: Dictionary) -> void:
	var relay_count := 0
	for relay in relay_rows:
		if relay is Dictionary and int(relay.get("owner", 0)) == 1:
			relay_count += 1
	var extractor_count := 0
	var generator_count := 0
	var warehouse_count := 0
	var lab_count := 0
	for building in building_rows:
		if not (building is Dictionary) or int(building.get("team", -1)) != 1:
			continue
		match String(building.get("kind", "")):
			"extractor":
				extractor_count += 1
			"generator":
				generator_count += 1
			"warehouse":
				warehouse_count += 1
			"research_lab":
				lab_count += 1
	var unit_count := 0
	var surveyor_count := 0
	var active_supply_runs := 0
	var supply_cargo := 0.0
	for actor in unit_rows:
		if actor is Dictionary and int(actor.get("team", -1)) == 1:
			unit_count += 1
			if String(actor.get("kind", "")) == "surveyor":
				surveyor_count += 1
				supply_cargo += float(actor.get("cargo_alloy", 0.0))
				if String(actor.get("gather_state", "idle")) != "idle":
					active_supply_runs += 1
	_set_task("relay_control", float(relay_count))
	_set_task("extractors", float(extractor_count))
	_set_task("research_labs", float(lab_count))
	_set_task("field_units", float(unit_count))
	_set_task("logistics", float(active_supply_runs))
	_snapshot = {
		"relay_control": mini(relay_count, 2),
		"extractors": mini(extractor_count, 2),
		"research_labs": mini(lab_count, 1),
		"field_units": mini(unit_count, 8),
		"logistics": mini(active_supply_runs, 2),
		"supply_cargo": int(supply_cargo),
		"generators": generator_count,
		"warehouses": warehouse_count
	}
	var capacity := float(resource_rows.get("capacity", 5000.0))
	_summary.text = "%s   •   ALLOY %d   •   ENERGY %d" % [
		FrontlineLocale.text_for("ops.summary"),
		int(float(resource_rows.get("alloy", 0.0))),
		int(float(resource_rows.get("energy", 0.0)))
	]
	var guidance_key := "ops.next_ready"
	if extractor_count == 0:
		guidance_key = "ops.next_extractor" if bool(resource_rows.get("has_visible_deposit", false)) else "ops.next_scout"
	elif generator_count == 0:
		guidance_key = "ops.next_generator"
	elif capacity < 8200.0 and warehouse_count == 0:
		guidance_key = "ops.next_warehouse"
	elif relay_count < 2:
		guidance_key = "ops.next_relay"
	elif lab_count == 0:
		guidance_key = "ops.next_lab"
	if is_instance_valid(_next_step):
		_next_step.text = FrontlineLocale.text_for(guidance_key)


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


func _next_style() -> StyleBoxFlat:
	var style := _card_style()
	style.bg_color = Color(0.08, 0.16, 0.15, 0.98)
	style.border_color = Color(0.59, 0.72, 0.43, 0.9)
	style.set_border_width_all(2)
	style.content_margin_left = 14.0
	style.content_margin_right = 14.0
	style.content_margin_top = 10.0
	style.content_margin_bottom = 10.0
	return style


func _card_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.04, 0.075, 0.075, 0.95)
	style.border_color = Color(0.18, 0.36, 0.35, 0.76)
	style.set_border_width_all(1)
	style.set_corner_radius_all(9)
	style.content_margin_left = 11.0
	style.content_margin_right = 11.0
	style.content_margin_top = 7.0
	style.content_margin_bottom = 7.0
	return style


func _apply_language(_language: String = "") -> void:
	_summary.text = FrontlineLocale.text_for("ops.summary")
	if is_instance_valid(_economy_help):
		_economy_help.text = FrontlineLocale.text_for("ops.economy_help")
	if is_instance_valid(_next_step):
		_next_step.text = FrontlineLocale.text_for("ops.next_scout")
	for key in _tasks.keys():
		var task: Dictionary = _tasks[key]
		var title_label := task.get("title") as Label
		if is_instance_valid(title_label):
			title_label.text = FrontlineLocale.text_for(String(task.get("title_key", "")))
	for key in ["relay_control", "extractors", "research_labs", "field_units", "logistics"]:
		var task: Dictionary = _tasks.get(key, {})
		if not task.is_empty():
			_set_task(key, float(task["bar"].value))
