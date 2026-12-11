extends Node
## Music, SFX and haptics. Sounds are looked up by name under res://audio/ and
## silently skipped when the file is missing. Haptic patterns live in
## res://shared/feel.tres.

const MUSIC_BUS: StringName = &"Music"
const SFX_BUS: StringName = &"SFX"
const SFX_VOICES: int = 8
const SOUND_EXTENSIONS: PackedStringArray = ["ogg", "wav", "mp3"]

var _music: AudioStreamPlayer
var _sfx: Array[AudioStreamPlayer] = []
var _next_voice: int = 0
var _cache: Dictionary = {}
var _last_played: Dictionary = {}
var _feel: FeelConfig
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	_feel = FeelConfig.load_default()
	_rng.randomize()
	_ensure_bus(MUSIC_BUS)
	_ensure_bus(SFX_BUS)
	_music = AudioStreamPlayer.new()
	_music.bus = MUSIC_BUS
	add_child(_music)
	for i: int in SFX_VOICES:
		var player: AudioStreamPlayer = AudioStreamPlayer.new()
		player.bus = SFX_BUS
		add_child(player)
		_sfx.append(player)
	apply_settings()
	Save.settings_changed.connect(apply_settings)
	Save.settings_volume_changed.connect(apply_settings)
	# The dummy driver (headless runs) never mixes, so a stopped stream would
	# never be released; there is nothing to hear there anyway.
	if AudioServer.get_driver_name() != "Dummy":
		play_music(_feel.music_track)


## Releases streams so nothing is still playing when the engine shuts down.
func _exit_tree() -> void:
	stop_music()
	for player: AudioStreamPlayer in _sfx:
		player.stop()
		player.stream = null
	_cache.clear()


func apply_settings() -> void:
	_set_bus_volume(MUSIC_BUS, float(Save.store.get_setting("music_volume")))
	_set_bus_volume(SFX_BUS, float(Save.store.get_setting("sfx_volume")))


## Plays a sound once. The same sound is not restarted within the configured
## interval, and repeats get a slight pitch change so they do not sound robotic.
## pitch shifts the base pitch, for example for rising star chimes.
func play_sfx(sound_name: String, pitch: float = 1.0) -> void:
	var stream: AudioStream = _find_stream("sfx", sound_name)
	if stream == null:
		return
	var now: float = Time.get_ticks_msec() / 1000.0
	if now - float(_last_played.get(sound_name, -1.0)) < _feel.sfx_min_interval:
		return
	_last_played[sound_name] = now
	var player: AudioStreamPlayer = _sfx[_next_voice]
	_next_voice = (_next_voice + 1) % _sfx.size()
	player.stream = stream
	player.pitch_scale = pitch * (1.0 + _rng.randf_range(-_feel.sfx_pitch_spread, _feel.sfx_pitch_spread))
	player.play()


func play_music(track_name: String) -> void:
	var stream: AudioStream = _find_stream("music", track_name)
	if stream == null or _music.stream == stream:
		return
	var wav: AudioStreamWAV = stream as AudioStreamWAV
	if wav != null:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = int(wav.data.size() * 0.5)
	_music.stream = stream
	_music.play()


func stop_music() -> void:
	_music.stop()
	_music.stream = null


func vibrate(duration_ms: int) -> void:
	if bool(Save.store.get_setting("haptics")):
		Input.vibrate_handheld(duration_ms)


## Plays a named haptic pattern from feel.tres: tick, double, success or thud.
func haptic(pattern: StringName) -> void:
	if not bool(Save.store.get_setting("haptics")):
		return
	var strength: float = float(_feel.haptic_strength.get(String(pattern), 1.0))
	for pulse: Vector2i in _feel.pulses(pattern):
		if pulse.x == 0:
			Input.vibrate_handheld(pulse.y, strength)
		else:
			get_tree().create_timer(pulse.x / 1000.0, true, false, true).timeout.connect(Input.vibrate_handheld.bind(pulse.y, strength))


func _find_stream(folder: String, sound_name: String) -> AudioStream:
	var key: String = folder + "/" + sound_name
	if _cache.has(key):
		return _cache[key]
	var found: AudioStream = null
	for ext: String in SOUND_EXTENSIONS:
		var path: String = "res://audio/%s/%s.%s" % [folder, sound_name, ext]
		if ResourceLoader.exists(path):
			found = load(path) as AudioStream
			break
	_cache[key] = found
	return found


func _ensure_bus(bus_name: StringName) -> void:
	if AudioServer.get_bus_index(bus_name) != -1:
		return
	AudioServer.add_bus()
	var index: int = AudioServer.bus_count - 1
	AudioServer.set_bus_name(index, bus_name)
	AudioServer.set_bus_send(index, &"Master")


func _set_bus_volume(bus_name: StringName, linear: float) -> void:
	var index: int = AudioServer.get_bus_index(bus_name)
	AudioServer.set_bus_volume_db(index, linear_to_db(clampf(linear, 0.0, 1.0)))
	AudioServer.set_bus_mute(index, linear <= 0.0)
