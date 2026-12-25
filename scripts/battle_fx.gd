extends Node3D

const SAMPLE_RATE := 22050
var _sound_cache: Dictionary = {}
var _audio_enabled := true
var _ambience: AudioStreamPlayer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func set_audio_enabled(enabled: bool) -> void:
	_audio_enabled = enabled
	if is_instance_valid(_ambience):
		_ambience.volume_db = -25.0 if enabled else -80.0


func start_ambience() -> void:
	if not _audio_enabled or is_instance_valid(_ambience):
		return
	_ambience = AudioStreamPlayer.new()
	_ambience.name = "FieldAmbience"
	_ambience.stream = _get_sound("ambient")
	_ambience.volume_db = -29.0
	add_child(_ambience)
	_ambience.play()


func play_ui() -> void:
	if _audio_enabled:
		_play_sound("ui", Vector3.ZERO, false)


func play_weapon(at: Vector3, kind: String) -> void:
	if not _audio_enabled:
		return
	var heavy := ["bulwark", "vanguard", "skyguard"].has(kind)
	_play_sound("weapon_heavy" if heavy else "weapon_light", at, true)
	if heavy:
		_flash(at + Vector3(0.0, 1.1, 0.0), Color(1.0, 0.63, 0.24), 0.40, 0.12)


func impact(at: Vector3, heavy: bool = false) -> void:
	if _audio_enabled:
		_play_sound("impact", at, true)
	_flash(at, Color(1.0, 0.72, 0.36), 0.48 if heavy else 0.28, 0.14)
	_dust_burst(at + Vector3(0.0, 0.10, 0.0), 3 if heavy else 1, 0.54 if heavy else 0.30)


func dust(at: Vector3, strength: float = 0.5) -> void:
	_dust_burst(at, 2 if strength > 0.55 else 1, strength)


func explosion(at: Vector3, strength: float = 1.0, aerial: bool = false) -> void:
	var power := clampf(strength, 0.45, 2.0)
	if _audio_enabled:
		_play_sound("explosion", at, true)
	_flash(at + Vector3(0.0, 0.95 if not aerial else 0.0, 0.0), Color(1.0, 0.43, 0.12), power * 0.95, 0.46)
	_dust_burst(Vector3(at.x, 0.08, at.z), 7 if not aerial else 4, power)
	for i in range(4):
		var angle := TAU * float(i) / 4.0 + float(Time.get_ticks_msec() % 600) * 0.001
		var offset := Vector3(cos(angle) * 0.48, 0.6 + float(i % 2) * 0.26, sin(angle) * 0.48)
		_soft_puff(at + offset, Vector3(cos(angle) * 1.1, 2.4 + float(i % 2) * 0.6, sin(angle) * 1.1), power * 0.68)
	var light := OmniLight3D.new()
	light.light_color = Color(1.0, 0.39, 0.12)
	light.light_energy = 2.5 * power
	light.omni_range = 8.0 * power
	light.position = at + Vector3(0.0, 1.25, 0.0)
	add_child(light)
	var tween := create_tween()
	tween.tween_property(light, "light_energy", 0.0, 0.34)
	tween.tween_callback(Callable(light, "queue_free"))


func _get_sound(key: String) -> AudioStreamWAV:
	if _sound_cache.has(key):
		return _sound_cache[key] as AudioStreamWAV
	var duration := 1.4
	var start_frequency := 48.0
	var end_frequency := 48.0
	var noise_mix := 0.10
	var tonal_mix := 0.35
	var volume := 0.18
	var loop_sound := false
	match key:
		"weapon_light":
			duration = 0.11
			start_frequency = 560.0
			end_frequency = 260.0
			noise_mix = 0.07
			tonal_mix = 0.42
			volume = 0.14
		"weapon_heavy":
			duration = 0.22
			start_frequency = 155.0
			end_frequency = 68.0
			noise_mix = 0.46
			tonal_mix = 0.32
			volume = 0.23
		"impact":
			duration = 0.20
			start_frequency = 190.0
			end_frequency = 72.0
			noise_mix = 0.40
			tonal_mix = 0.26
			volume = 0.18
		"explosion":
			duration = 0.62
			start_frequency = 100.0
			end_frequency = 34.0
			noise_mix = 0.68
			tonal_mix = 0.30
			volume = 0.32
		"ui":
			duration = 0.07
			start_frequency = 880.0
			end_frequency = 540.0
			noise_mix = 0.01
			tonal_mix = 0.28
			volume = 0.10
		"ambient":
			duration = 1.4
			start_frequency = 45.0
			end_frequency = 49.0
			noise_mix = 0.08
			tonal_mix = 0.12
			volume = 0.08
			loop_sound = true

	var sample_count := int(float(SAMPLE_RATE) * duration)
	var buffer := PackedByteArray()
	buffer.resize(sample_count * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = abs(key.hash()) + 541
	var phase := 0.0
	for i in range(sample_count):
		var t := float(i) / float(sample_count)
		var frequency := lerpf(start_frequency, end_frequency, t)
		phase += TAU * frequency / float(SAMPLE_RATE)
		var envelope := 1.0 if loop_sound else pow(1.0 - t, 1.8)
		var tone := sin(phase) * tonal_mix
		var noise := rng.randf_range(-1.0, 1.0) * noise_mix
		var sample_value := clampf((tone + noise) * envelope * volume, -1.0, 1.0)
		buffer.encode_s16(i * 2, int(sample_value * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.data = buffer
	if loop_sound:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = sample_count
	_sound_cache[key] = stream
	return stream


func _play_sound(key: String, at: Vector3, spatial: bool) -> void:
	if not _audio_enabled:
		return
	if spatial:
		var player := AudioStreamPlayer3D.new()
		player.stream = _get_sound(key)
		player.volume_db = -8.0
		player.max_distance = 42.0
		player.unit_size = 8.0
		player.finished.connect(Callable(player, "queue_free"))
		add_child(player)
		player.global_position = at
		player.play()
	else:
		var player := AudioStreamPlayer.new()
		player.stream = _get_sound(key)
		player.volume_db = -13.0
		player.finished.connect(Callable(player, "queue_free"))
		add_child(player)
		player.play()


func _flash(at: Vector3, tint: Color, radius: float, duration: float) -> void:
	var node := _sphere(at, 0.36, tint, 0.88)
	node.scale = Vector3.ONE * 0.28
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(node, "scale", Vector3.ONE * radius * 2.1, duration)
	var material := node.material_override as StandardMaterial3D
	tween.tween_property(material, "albedo_color", Color(tint.r, tint.g, tint.b, 0.0), duration)
	tween.chain().tween_callback(Callable(node, "queue_free"))


func _dust_burst(at: Vector3, count: int, strength: float) -> void:
	for i in range(count):
		var angle := TAU * float(i) / float(maxi(1, count)) + float(i) * 0.37
		var distance := 0.45 + strength * 0.6
		var start := at + Vector3(cos(angle) * 0.24, 0.05 + float(i % 3) * 0.07, sin(angle) * 0.24)
		var finish := start + Vector3(cos(angle) * distance, 0.45 + strength * 0.32, sin(angle) * distance)
		var puff := _sphere(start, 0.45, Color(0.50, 0.45, 0.36, 0.34), 0.34)
		_animate_puff(puff, finish, Vector3.ONE * (0.95 + strength * 0.3), 0.66)


func _soft_puff(at: Vector3, drift: Vector3, strength: float) -> void:
	var puff := _sphere(at, 0.72, Color(0.15, 0.18, 0.18, 0.48), 0.48)
	_animate_puff(puff, at + drift, Vector3.ONE * (1.1 + strength * 0.5), 1.25)


func _animate_puff(node: MeshInstance3D, finish: Vector3, final_scale: Vector3, duration: float) -> void:
	node.scale = Vector3.ONE * 0.45
	var material := node.material_override as StandardMaterial3D
	var start_color := material.albedo_color
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(node, "position", finish, duration)
	tween.tween_property(node, "scale", final_scale, duration)
	tween.tween_property(material, "albedo_color", Color(start_color.r, start_color.g, start_color.b, 0.0), duration)
	tween.chain().tween_callback(Callable(node, "queue_free"))


func _sphere(at: Vector3, radius: float, color: Color, alpha: float) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 9
	mesh.rings = 5
	node.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(color.r, color.g, color.b, alpha)
	material.roughness = 1.0
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	node.material_override = material
	node.position = at
	add_child(node)
	return node
