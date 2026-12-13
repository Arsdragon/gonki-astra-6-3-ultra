extends Node

# Every PCM source is synthesized by tools/synthesize_audio.py. Playback runs
# on the audio mixer thread. The game thread only supplies envelopes and pitch.
const RPM := [900, 1800, 3600, 7200]
const ROADS := ["asphalt", "concrete", "dirt", "gravel", "grass", "sand"]
const BIOMES := ["coast", "ridge", "mesa", "valley"]
const LOOPS := ["wind", "skid", "scrub", "wet", "intake", "spool", "horn", "rain"]
const FX := ["dump", "shift", "thud", "metal", "pop", "notice", "best", "thunder", "beep"]
const TURBO := [0, 3, 5, 6, 7]
const ROOT := "res://assets/audio/"
const MIN_GAIN := 0.0001
const TRIM := 0.72 # Headroom for concurrent horn, engine, shift and collision peaks.

var _car: Variant
var _world: Variant
var _weather: Variant
var _samples: Dictionary[String, AudioStreamWAV] = {}
var _tracks: Dictionary[String, AudioStreamPlayer] = {}
var _gains: Dictionary[String, float] = {}
var _hits: Array[AudioStreamPlayer] = []
var _traffic: Array[AudioStreamPlayer3D] = []
var _random := RandomNumberGenerator.new()
var _model := -1
var _gear := 1
var _tone := 1.0
var _turbo := false
var _rpm := 900.0
var _load := 0.0
var _clutch := 0.0
var _dump_timer := 0.0
var _bump_timer := 0.0
var _impact_timer := 0.0
var _thunder_timer := -1.0
var _next_flash := -1.0
var _last_bump := 0.0
var _last_impact := 0.0
var _region_timer := 0.0
var _biome := "valley"
var _elapsed := 0.0
var volume := 0.82:
	set(value):
		volume = clampf(value, 0.0, 1.0)
		for key: String in _tracks:
			_tracks[key].volume_linear = TRIM * volume * _gains[key]
		for fx: AudioStreamPlayer in _hits:
			fx.volume_linear = TRIM * volume * float(fx.get_meta("gain", 0.0))
		for horn_3d: AudioStreamPlayer3D in _traffic:
			horn_3d.volume_linear = TRIM * volume * float(horn_3d.get_meta("gain", 0.0))

func setup(vehicle: Node3D, terrain: Variant, climate: Variant) -> void:
	_car = vehicle
	_world = terrain
	_weather = climate
	_model = -1
	_region_timer = 0.0
	if not _tracks.is_empty():
		return
	_next_flash = _weather.next_flash
	_random.seed = 94817
	for key: String in ROADS + BIOMES + LOOPS + FX:
		_samples[key] = load(ROOT + key + ".wav") as AudioStreamWAV
	for i in 10:
		for rate: int in RPM:
			var tag := "motor_%d_%d" % [i, rate]
			_samples[tag] = load(ROOT + tag + ".wav") as AudioStreamWAV
	for key: String in ROADS + BIOMES + LOOPS + ["bank0", "bank1", "bank2", "bank3"]:
		var p := AudioStreamPlayer.new()
		p.name = "Layer_" + key
		p.volume_db = -80.0
		p.stream = _samples.get(key)
		add_child(p)
		_tracks[key] = p
		_gains[key] = 0.0
	for i in 8:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_hits.append(p)
	for i in 4:
		var p := AudioStreamPlayer3D.new()
		p.stream = _samples["beep"]
		p.unit_size = 7.0
		p.max_distance = 75.0
		p.max_db = -5.0
		add_child(p)
		_traffic.append(p)

func _envelope(key: String, gain: float, pitch: float, dt: float, rate := 17.0) -> void:
	var player: AudioStreamPlayer = _tracks[key]
	var previous: float = _gains[key]
	if previous <= 0.0 and gain <= 0.0:
		return
	var level := lerpf(previous, gain, 1.0 - exp(-dt * rate))
	if gain <= 0.0 and level < MIN_GAIN:
		_gains[key] = 0.0
		player.stop()
		return
	_gains[key] = level
	player.volume_linear = TRIM * level * volume
	player.pitch_scale = clampf(pitch, 0.45, 2.25)
	if not player.playing:
		player.play()

func _play(key: String, gain: float, pitch := 1.0) -> void:
	for p: AudioStreamPlayer in _hits:
		if not p.playing:
			p.stream = _samples[key]
			p.pitch_scale = pitch
			p.set_meta("gain", gain)
			p.volume_linear = TRIM * gain * volume
			p.play()
			return

func chime(best: bool) -> void:
	_play("best" if best else "notice", 0.31)

func horn(pos: Vector3) -> void:
	for p: AudioStreamPlayer3D in _traffic:
		if not p.playing:
			p.global_position = pos
			p.pitch_scale = _random.randf_range(0.85, 1.14)
			p.set_meta("gain", 0.42)
			p.volume_linear = TRIM * 0.42 * volume
			p.play()
			return

func _switch_car() -> void:
	_model = clampi(_car.index, 0, 9)
	_tone = _car.spec.tone
	_turbo = _model in TURBO
	_rpm = _car.rpm
	_gear = _car.gear
	_load = _car.throttle
	_last_bump = _car.bump
	_last_impact = _car.impact
	_clutch = 0.0
	for i in RPM.size():
		var key := "bank%d" % i
		var p: AudioStreamPlayer = _tracks[key]
		p.stop()
		p.stream = _samples["motor_%d_%d" % [_model, RPM[i]]]
		_gains[key] = 0.0

func _motor(dt: float) -> void:
	var throttle: float = _car.throttle
	var shifted: bool = _car.gear != _gear
	var level := clampf(_rpm / _car.redline, 0.0, 1.0)
	_dump_timer -= dt
	_clutch = maxf(0.0, _clutch - dt)
	if shifted:
		_gear = _car.gear
		_clutch = 0.105
		_play("shift", 0.23 + level * 0.13, 0.87 + _tone * 0.13)
	if _dump_timer < 0.0 and level > 0.49 and _load > 0.43 and (shifted or _load - throttle > 0.16):
		_play("dump" if _turbo else "pop", level * 0.24, 0.89 + _tone * 0.12)
		_dump_timer = 0.41
	_load = lerpf(_load, throttle, 1.0 - exp(-dt * 10.0))
	_rpm = lerpf(_rpm, maxf(780.0, _car.rpm), 1.0 - exp(-dt * 25.0))
	var drive := _load * (1.0 - 0.6 * smoothstep(0.0, 0.10, _clutch))
	var limiter := 1.0 - smoothstep(0.975, 1.0, level) * (0.12 + 0.12 * sin(_elapsed * 68.0))
	var gain := (0.18 + 0.10 * level + 0.24 * drive) * limiter
	# Equal-power crossfade between neighboring octaves. Both recordings
	# track the same crank frequency as the driver's right foot moves.
	var band := clampf(log(_rpm / 900.0) / log(2.0), 0.0, 3.0)
	for i in RPM.size():
		var weight := cos(minf(absf(band - i), 1.0) * PI * 0.5)
		if absf(band - i) >= 1.0:
			weight = 0.0
		_envelope("bank%d" % i, gain * weight, _rpm / float(RPM[i]), dt, 42.0)
	_envelope("intake", 0.19 * drive * level, 0.62 + level * _tone * 0.77, dt)
	_envelope("spool", 0.085 * drive * level if _turbo else 0.0, 0.57 + 1.03 * level, dt, 6.0)
	var held := Input.is_action_pressed("horn") and not (get_viewport().gui_get_focus_owner() is LineEdit)
	_envelope("horn", 0.48 if held else 0.0, 0.78 + 0.23 * _tone, dt, 52.0)

func _road(dt: float, speed: float) -> void:
	var surface: String = _car.surface
	var paved := surface in ["asphalt", "concrete"]
	var contact := smoothstep(1.0, 40.0, speed) if _car.grounded else 0.0
	var rate := clampf(speed / 275.0, 0.0, 1.12)
	var spin := smoothstep(0.07, 0.70, maxf(_car.slip, _car.drift_angle / 36.0))
	if not _car.grounded:
		spin = 0.0
	var tone: float = 0.8 + 0.45 * rate + 0.1 * spin + 0.04 * _car.brake
	for tag: String in ROADS:
		var level := (0.10 + 0.10 * rate) * contact * (1.0 if paved else 1.46)
		_envelope(tag, level if surface == tag else 0.0, 0.66 + 0.87 * rate, dt)
	_envelope("wind", 0.22 * pow(rate, 1.5), 0.76 + 0.48 * rate, dt)
	_envelope("wet", 0.16 * _car.wet * contact, 0.75 + 0.52 * rate, dt)
	_envelope("skid", 0.29 * spin if paved else 0.0, tone, dt)
	_envelope("scrub", 0.35 * spin if not paved else 0.0, tone, dt)
	_bump_timer -= dt
	_impact_timer -= dt
	if _car.impact > _last_impact + 0.08 and _impact_timer < 0.0:
		_play("metal", 0.25 + 0.43 * _car.impact, _random.randf_range(0.79, 1.19))
		_impact_timer = 0.19
	if _car.bump > _last_bump + 0.18 and _bump_timer < 0.0 and speed > 5.0:
		_play("thud", 0.12 + 0.37 * _car.bump, _random.randf_range(0.81, 1.24))
		_bump_timer = 0.16
	_last_bump = _car.bump
	_last_impact = _car.impact

func _landscape(dt: float, speed: float) -> void:
	_region_timer -= dt
	if _region_timer <= 0.0:
		match _world.region(_car.global_position):
			"Бирюзовый берег": _biome = "coast"
			"Белый хребет": _biome = "ridge"
			"Янтарные каньоны": _biome = "mesa"
			_: _biome = "valley"
		_region_timer = 0.32
	var state: String = _weather.state
	var gust := 1.28 if state in ["cloudy", "fog", "storm"] else 1.0
	var ambient := 0.105 * gust * (1.0 - 0.64 * smoothstep(10.0, 110.0, speed))
	for tag: String in BIOMES:
		_envelope(tag, ambient if tag == _biome else 0.0, 1.0, dt, 1.05)
	var rain := 0.20 if state == "storm" else (0.13 if state == "rain" else 0.0)
	_envelope("rain", rain, 1.06 if state == "storm" else 1.0, dt, 1.14)
	# A delayed report follows each flash even if a slow frame missed the flash itself.
	if state == "storm" and _next_flash != _weather.next_flash:
		_thunder_timer = _random.randf_range(0.52, 1.84)
	_next_flash = _weather.next_flash
	if _thunder_timer > 0.0:
		_thunder_timer -= dt
		if _thunder_timer <= 0.0:
			_play("thunder", 0.39, _random.randf_range(0.75, 1.11))

func _process(delta: float) -> void:
	if not is_instance_valid(_car) or _car.spec == null:
		return
	if _model != _car.index:
		_switch_car()
	_elapsed += delta
	_motor(delta)
	_road(delta, _car.speed)
	_landscape(delta, _car.speed)

func _exit_tree() -> void:
	# Audio players defer release until the next mixer block. Without this
	# drain, an immediate SceneTree.quit() can strand a playback reference.
	for player in get_children():
		player.stop()
	if not _tracks.is_empty():
		OS.delay_msec(clampi(ceili(AudioServer.get_time_to_next_mix() * 1000.0) + 24, 24, 65))
