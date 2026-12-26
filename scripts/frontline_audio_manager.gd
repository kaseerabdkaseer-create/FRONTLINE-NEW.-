extends Node

const SETTINGS_PATH := "user://frontline_audio.cfg"
const AMBIENCE_SAMPLE_RATE := 11025
const UI_SAMPLE_RATE := 22050

var _enabled := true
var _master_volume := 0.82
var _music_volume := 0.34
var _effects_volume := 0.58
var _menu_player: AudioStreamPlayer
var _field_player: AudioStreamPlayer
var _ui_players: Array[AudioStreamPlayer] = []
var _ui_pool_index := 0
var _last_vehicle_cue_msec := 0
var _scene_audio_mode: StringName = &"menu"
var _menu_stream: AudioStreamWAV
var _field_stream: AudioStreamWAV
var _confirm_stream: AudioStreamWAV
var _back_stream: AudioStreamWAV
var _selection_stream: AudioStreamWAV
var _order_stream: AudioStreamWAV
var _warning_stream: AudioStreamWAV
var _capture_stream: AudioStreamWAV
var _victory_stream: AudioStreamWAV
var _defeat_stream: AudioStreamWAV
var _vehicle_stream: AudioStreamWAV
var _supply_stream: AudioStreamWAV
var _structure_ready_stream: AudioStreamWAV
var _production_ready_stream: AudioStreamWAV
var _construction_stream: AudioStreamWAV
var _splash_stream: AudioStreamWAV
var _splash_transition_stream: AudioStreamWAV


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ensure_audio_buses()
	_load_settings()
	_menu_stream = _make_ambient_stream(false)
	_field_stream = _make_ambient_stream(true)
	_confirm_stream = _make_tone_stream([660.0, 880.0], 0.24, 0.16)
	_back_stream = _make_tone_stream([520.0, 390.0], 0.19, 0.12)
	_selection_stream = _make_tone_stream([720.0, 980.0], 0.14, 0.095)
	_order_stream = _make_tone_stream([520.0, 650.0, 780.0], 0.22, 0.12)
	_warning_stream = _make_tone_stream([245.0, 185.0, 245.0], 0.42, 0.17)
	_capture_stream = _make_tone_stream([440.0, 660.0, 880.0], 0.38, 0.12)
	_victory_stream = _make_tone_stream([523.0, 659.0, 784.0, 1046.0], 0.72, 0.13)
	_defeat_stream = _make_tone_stream([392.0, 330.0, 262.0], 0.62, 0.12)
	_vehicle_stream = _make_vehicle_stream()
	_supply_stream = _make_tone_stream([560.0, 740.0, 920.0], 0.30, 0.11)
	_structure_ready_stream = _make_tone_stream([392.0, 523.0, 659.0, 784.0], 0.48, 0.12)
	_production_ready_stream = _make_tone_stream([330.0, 440.0, 587.0], 0.34, 0.095)
	_construction_stream = _make_tone_stream([392.0, 523.0, 659.0], 0.32, 0.10)
	_splash_stream = _make_splash_stream()
	_splash_transition_stream = _make_splash_transition_stream()
	_menu_player = _make_player("MenuAmbience", &"Music")
	_field_player = _make_player("FieldAmbience", &"Ambience")
	for index in range(5):
		_ui_players.append(_make_player("UI_%02d" % index, &"UI"))
	_apply_mix()


func _ensure_audio_buses() -> void:
	for bus_name in [&"Music", &"Ambience", &"SFX", &"UI"]:
		var index := AudioServer.get_bus_index(bus_name)
		if index < 0:
			AudioServer.add_bus()
			index = AudioServer.bus_count - 1
			AudioServer.set_bus_name(index, String(bus_name))
			AudioServer.set_bus_send(index, &"Master")


func _make_player(player_name: String, bus_name: StringName) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.name = player_name
	player.bus = bus_name
	player.process_mode = Node.PROCESS_MODE_ALWAYS
	player.max_polyphony = 4
	add_child(player)
	return player


func _load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) != OK:
		return
	_enabled = bool(config.get_value("audio", "enabled", true))
	_master_volume = clampf(float(config.get_value("audio", "master", 0.82)), 0.0, 1.0)
	_music_volume = clampf(float(config.get_value("audio", "music", 0.34)), 0.0, 1.0)
	_effects_volume = clampf(float(config.get_value("audio", "effects", 0.58)), 0.0, 1.0)


func _save_settings() -> void:
	var config := ConfigFile.new()
	config.set_value("audio", "enabled", _enabled)
	config.set_value("audio", "master", _master_volume)
	config.set_value("audio", "music", _music_volume)
	config.set_value("audio", "effects", _effects_volume)
	config.save(SETTINGS_PATH)


func _apply_mix() -> void:
	_set_bus_linear(&"Master", _master_volume)
	_set_bus_linear(&"Music", _music_volume)
	_set_bus_linear(&"Ambience", _music_volume * 0.74)
	_set_bus_linear(&"SFX", _effects_volume)
	_set_bus_linear(&"UI", _effects_volume * 0.82)
	var master_index := AudioServer.get_bus_index(&"Master")
	if master_index >= 0:
		AudioServer.set_bus_mute(master_index, not _enabled)


func _set_bus_linear(bus_name: StringName, amount: float) -> void:
	var index := AudioServer.get_bus_index(bus_name)
	if index >= 0:
		AudioServer.set_bus_volume_linear(index, clampf(amount, 0.0, 1.0))


func set_enabled(value: bool) -> void:
	_enabled = value
	_apply_mix()
	_save_settings()
	if _enabled:
		if _scene_audio_mode == &"field":
			play_field_ambience()
		else:
			play_menu_music()


func is_enabled() -> bool:
	return _enabled


func set_master_volume(value: float) -> void:
	_master_volume = clampf(value, 0.0, 1.0)
	_apply_mix()
	_save_settings()


func set_music_volume(value: float) -> void:
	_music_volume = clampf(value, 0.0, 1.0)
	_apply_mix()
	_save_settings()


func set_effects_volume(value: float) -> void:
	_effects_volume = clampf(value, 0.0, 1.0)
	_apply_mix()
	_save_settings()


func get_master_volume() -> float:
	return _master_volume


func get_music_volume() -> float:
	return _music_volume


func get_effects_volume() -> float:
	return _effects_volume


func play_menu_music() -> void:
	_scene_audio_mode = &"menu"
	if not _enabled or _menu_stream == null or not is_instance_valid(_menu_player):
		return
	_start_loop(_menu_player, _menu_stream, linear_to_db(maxf(0.001, _music_volume * 0.48)))
	_fade_out(_field_player, 1.1)


func play_field_ambience() -> void:
	_scene_audio_mode = &"field"
	if not _enabled or _field_stream == null or not is_instance_valid(_field_player):
		return
	_start_loop(_field_player, _field_stream, linear_to_db(maxf(0.001, _music_volume * 0.38)))
	_fade_out(_menu_player, 1.4)


func _start_loop(player: AudioStreamPlayer, stream: AudioStreamWAV, target_db: float) -> void:
	if not is_instance_valid(player) or stream == null:
		return
	if player.stream != stream:
		player.stop()
		player.stream = stream
		player.volume_db = -42.0
		player.play()
	elif not player.playing:
		player.volume_db = -42.0
		player.play()
	var tween := create_tween()
	tween.tween_property(player, "volume_db", target_db, 1.35)


func _fade_out(player: AudioStreamPlayer, duration: float) -> void:
	if not is_instance_valid(player) or not player.playing:
		return
	var tween := create_tween()
	tween.tween_property(player, "volume_db", -48.0, duration)
	tween.tween_callback(Callable(player, "stop"))


func _play_ui_stream(stream: AudioStreamWAV, volume_db: float) -> void:
	if not _enabled or stream == null or _ui_players.is_empty():
		return
	var player := _ui_players[_ui_pool_index]
	_ui_pool_index = (_ui_pool_index + 1) % _ui_players.size()
	player.stop()
	player.stream = stream
	player.volume_db = volume_db
	player.play()


func play_ui_confirm() -> void:
	_play_ui_stream(_confirm_stream, -8.0)


func play_splash_reveal() -> void:
	# Original, pre-rendered-in-memory cinematic brand cue. Reuse the stream on every launch.
	_play_ui_stream(_splash_stream, -8.0)


func has_splash_sting() -> bool:
	return _splash_stream != null


func play_splash_transition() -> void:
	# A short, original synthesized whoosh and warm impact for the image transitions.
	_play_ui_stream(_splash_transition_stream, -9.5)


func has_splash_transition() -> bool:
	return _splash_transition_stream != null


func play_ui_back() -> void:
	_play_ui_stream(_back_stream, -10.0)


func play_selection() -> void:
	_play_ui_stream(_selection_stream, -12.0)


func play_order_issued() -> void:
	_play_ui_stream(_order_stream, -9.0)


func play_objective_alert() -> void:
	_play_ui_stream(_warning_stream, -7.5)


func play_capture() -> void:
	_play_ui_stream(_capture_stream, -8.5)


func play_supply_delivery() -> void:
	_play_ui_stream(_supply_stream, -9.0)


func play_structure_completed() -> void:
	_play_ui_stream(_structure_ready_stream, -8.0)


func play_production_ready() -> void:
	_play_ui_stream(_production_ready_stream, -9.0)


func play_construction_started() -> void:
	_play_ui_stream(_construction_stream, -10.0)


func play_match_result(player_won: bool) -> void:
	_play_ui_stream(_victory_stream if player_won else _defeat_stream, -6.5)


func has_event_cues() -> bool:
	return (
		_selection_stream != null
		and _order_stream != null
		and _warning_stream != null
		and _capture_stream != null
		and _victory_stream != null
		and _defeat_stream != null
		and _structure_ready_stream != null
		and _production_ready_stream != null
		and _construction_stream != null
	)


func play_vehicle_presence(world_position: Vector3 = Vector3.ZERO) -> void:
	if not _enabled or _vehicle_stream == null:
		return
	var now := Time.get_ticks_msec()
	if now - _last_vehicle_cue_msec < 2400:
		return
	_last_vehicle_cue_msec = now
	var player := AudioStreamPlayer3D.new()
	player.name = "VehiclePresenceCue"
	player.bus = &"SFX"
	player.stream = _vehicle_stream
	player.volume_db = -17.0
	player.unit_size = 8.0
	player.max_distance = 46.0
	player.max_polyphony = 1
	add_child(player)
	player.global_position = world_position
	player.finished.connect(Callable(player, "queue_free"))
	player.play()


func _make_ambient_stream(field_version: bool) -> AudioStreamWAV:
	var sample_rate := AMBIENCE_SAMPLE_RATE
	var duration := 5.0 if field_version else 4.8
	var frame_count := int(float(sample_rate) * duration)
	var data := PackedByteArray()
	data.resize(frame_count * 4)
	for index in range(frame_count):
		var t := float(index) / float(sample_rate)
		var left_value := 0.0
		var right_value := 0.0
		if field_version:
			var pulse := 0.68 + 0.32 * sin(TAU * 0.6 * t)
			left_value = (0.022 * sin(TAU * 50.0 * t) + 0.011 * sin(TAU * 75.0 * t + 0.7) + 0.007 * sin(TAU * 100.0 * t + 1.2) + 0.003 * sin(TAU * 180.0 * t + 0.3) + 0.0048 * sin(TAU * 38.0 * t + sin(TAU * 0.22 * t)) + 0.0026 * sin(TAU * 118.0 * t + 0.4)) * pulse
			right_value = (0.021 * sin(TAU * 50.0 * t + 0.02) + 0.010 * sin(TAU * 75.0 * t + 0.82) + 0.006 * sin(TAU * 100.0 * t + 1.28) + 0.003 * sin(TAU * 180.0 * t + 0.36) + 0.0045 * sin(TAU * 38.0 * t + 0.12 + sin(TAU * 0.22 * t)) + 0.0024 * sin(TAU * 118.0 * t + 0.53)) * pulse
		else:
			var drift := 0.72 + 0.28 * sin(TAU * 0.4166667 * t)
			left_value = (0.025 * sin(TAU * 55.0 * t) + 0.016 * sin(TAU * 82.5 * t + 0.4) + 0.010 * sin(TAU * 110.0 * t + 1.0) + 0.004 * sin(TAU * 165.0 * t + 0.6) + 0.0038 * sin(TAU * 42.0 * t + sin(TAU * 0.19 * t))) * drift
			right_value = (0.024 * sin(TAU * 55.0 * t + 0.018) + 0.015 * sin(TAU * 82.5 * t + 0.46) + 0.009 * sin(TAU * 110.0 * t + 1.08) + 0.004 * sin(TAU * 165.0 * t + 0.68) + 0.0036 * sin(TAU * 42.0 * t + 0.12 + sin(TAU * 0.19 * t))) * drift
		data.encode_s16(index * 4, int(clampf(left_value, -0.9, 0.9) * 32767.0))
		data.encode_s16(index * 4 + 2, int(clampf(right_value, -0.9, 0.9) * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.stereo = true
	stream.data = data
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = frame_count
	return stream


func _make_tone_stream(frequencies: Array, duration: float, amplitude: float) -> AudioStreamWAV:
	var frame_count := int(float(UI_SAMPLE_RATE) * duration)
	var data := PackedByteArray()
	data.resize(frame_count * 4)
	var chunk := maxi(1, int(frame_count / maxf(1.0, float(frequencies.size()))))
	for index in range(frame_count):
		var section := mini(frequencies.size() - 1, int(index / chunk))
		var section_start := section * chunk
		var section_length := maxi(1, mini(chunk, frame_count - section_start))
		var phase := float(index - section_start) / float(section_length)
		var envelope := sin(PI * phase)
		var value := sin(TAU * frequencies[section] * float(index - section_start) / float(UI_SAMPLE_RATE))
		value *= envelope * amplitude / maxf(1.0, float(frequencies.size()))
		data.encode_s16(index * 4, int(clampf(value, -0.9, 0.9) * 32767.0))
		data.encode_s16(index * 4 + 2, int(clampf(value * 0.96, -0.9, 0.9) * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = UI_SAMPLE_RATE
	stream.stereo = true
	stream.data = data
	return stream


func _make_splash_stream() -> AudioStreamWAV:
	var sample_rate := UI_SAMPLE_RATE
	var duration := 2.15
	var frame_count := int(float(sample_rate) * duration)
	var data := PackedByteArray()
	data.resize(frame_count * 4)
	for index in range(frame_count):
		var t := float(index) / float(sample_rate)
		var fade_in := smoothstep(0.0, 0.22, t)
		var fade_out := exp(-1.65 * maxf(0.0, t - 0.62))
		var pad_envelope := fade_in * fade_out
		var shimmer_envelope := smoothstep(0.18, 0.48, t) * exp(-2.6 * maxf(0.0, t - 0.78))
		var pad := (
			sin(TAU * 110.0 * t)
			+ 0.62 * sin(TAU * 164.81 * t + 0.18)
			+ 0.42 * sin(TAU * 220.0 * t + 0.36)
			+ 0.24 * sin(TAU * 329.63 * t + 0.52)
		) * 0.045 * pad_envelope
		var shimmer := (
			sin(TAU * 659.25 * t)
			+ 0.48 * sin(TAU * 987.77 * t + 0.22)
			+ 0.24 * sin(TAU * 1318.51 * t + 0.41)
		) * 0.018 * shimmer_envelope
		var signal_pulse := sin(TAU * (420.0 + 140.0 * clampf(t / duration, 0.0, 1.0)) * t) * 0.018 * exp(-5.0 * t)
		var left_value := pad + shimmer + signal_pulse
		var right_value := pad * 0.97 + shimmer * 0.91 + signal_pulse * 0.90
		data.encode_s16(index * 4, int(clampf(left_value, -0.85, 0.85) * 32767.0))
		data.encode_s16(index * 4 + 2, int(clampf(right_value, -0.85, 0.85) * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.stereo = true
	stream.data = data
	return stream


func _make_splash_transition_stream() -> AudioStreamWAV:
	var sample_rate := UI_SAMPLE_RATE
	var duration := 1.12
	var frame_count := int(float(sample_rate) * duration)
	var data := PackedByteArray()
	data.resize(frame_count * 4)
	for index in range(frame_count):
		var t := float(index) / float(sample_rate)
		var rise := smoothstep(0.0, 0.72, t)
		var release := 1.0 - smoothstep(0.76, duration, t)
		var envelope := smoothstep(0.0, 0.12, t) * release
		var sweep_phase := TAU * (74.0 * t + 190.0 * t * t)
		var sub := sin(TAU * 58.0 * t) * exp(-9.0 * maxf(0.0, t - 0.09))
		var shimmer_frequency := 540.0 + 760.0 * rise
		var shimmer := sin(TAU * shimmer_frequency * t) * exp(-3.8 * absf(t - 0.72))
		var left_value := (sin(sweep_phase) * 0.105 + sub * 0.11) * envelope + shimmer * 0.022
		var right_value := (sin(sweep_phase + 0.07) * 0.10 + sub * 0.105) * envelope + shimmer * 0.020
		data.encode_s16(index * 4, int(clampf(left_value, -0.85, 0.85) * 32767.0))
		data.encode_s16(index * 4 + 2, int(clampf(right_value, -0.85, 0.85) * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.stereo = true
	stream.data = data
	return stream


func _make_vehicle_stream() -> AudioStreamWAV:
	var sample_rate := AMBIENCE_SAMPLE_RATE
	var duration := 1.35
	var frame_count := int(float(sample_rate) * duration)
	var data := PackedByteArray()
	data.resize(frame_count * 2)
	for index in range(frame_count):
		var t := float(index) / float(sample_rate)
		var phase := TAU * (46.0 * t + 1.35 * (1.0 - cos(TAU * 0.42 * t)) / TAU)
		var envelope := pow(maxf(0.0, sin(PI * t / duration)), 0.62)
		var value := (sin(phase) * 0.042 + sin(phase * 2.0 + 0.4) * 0.014 + sin(phase * 3.0 + 0.8) * 0.005) * envelope
		data.encode_s16(index * 2, int(clampf(value, -0.9, 0.9) * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.stereo = false
	stream.data = data
	return stream


func has_audio_streams() -> bool:
	return _menu_stream != null and _field_stream != null and _confirm_stream != null and _vehicle_stream != null and _supply_stream != null and _splash_transition_stream != null and has_event_cues()


func shutdown_audio() -> void:
	if is_instance_valid(_menu_player):
		_menu_player.stop()
	if is_instance_valid(_field_player):
		_field_player.stop()
	for player in _ui_players:
		if is_instance_valid(player):
			player.stop()
