extends Node
## Music and SFX playback. Sounds are looked up by name under res://audio/ and
## silently skipped when the file is missing.

const MUSIC_BUS: StringName = &"Music"
const SFX_BUS: StringName = &"SFX"
const SFX_VOICES: int = 8
const SOUND_EXTENSIONS: PackedStringArray = ["ogg", "wav", "mp3"]

var _music: AudioStreamPlayer
var _sfx: Array[AudioStreamPlayer] = []
var _next_voice: int = 0
var _cache: Dictionary = {}


func _ready() -> void:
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


func apply_settings() -> void:
	_set_bus_volume(MUSIC_BUS, float(Save.store.get_setting("music_volume")))
	_set_bus_volume(SFX_BUS, float(Save.store.get_setting("sfx_volume")))


func play_sfx(sound_name: String) -> void:
	var stream: AudioStream = _find_stream("sfx", sound_name)
	if stream == null:
		return
	var player: AudioStreamPlayer = _sfx[_next_voice]
	_next_voice = (_next_voice + 1) % _sfx.size()
	player.stream = stream
	player.play()


func play_music(track_name: String) -> void:
	var stream: AudioStream = _find_stream("music", track_name)
	if stream == null or _music.stream == stream:
		return
	_music.stream = stream
	_music.play()


func stop_music() -> void:
	_music.stop()
	_music.stream = null


func vibrate(duration_ms: int) -> void:
	if bool(Save.store.get_setting("haptics")):
		Input.vibrate_handheld(duration_ms)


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
