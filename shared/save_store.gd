class_name SaveStore
extends RefCounted
## Versioned save data kept as a Dictionary and written to JSON.

const VERSION: int = 1
const DEFAULT_PATH: String = "user://save.json"

var path: String
var data: Dictionary = {}


func _init(file_path: String = DEFAULT_PATH) -> void:
	path = file_path
	data = defaults()


static func defaults() -> Dictionary:
	return {
		"version": VERSION,
		"coins": 0,
		"unlocks": [],
		"games": {},
		"settings": default_settings(),
		"last_played": {"game": "", "level": -1},
	}


static func default_settings() -> Dictionary:
	return {
		"music_volume": 0.8,
		"sfx_volume": 0.8,
		"haptics": true,
		"slow_motion": true,
		"reduce_motion": false,
		"theme_mode": "system",
		"text_scale": 1.0,
		"color_aid": false,
	}


## Brings any older save up to VERSION. Version 0 had no version field and
## kept best stars in a flat "stars" map.
static func migrate(raw: Dictionary) -> Dictionary:
	var out: Dictionary = raw.duplicate(true)
	var version: int = int(out.get("version", 0))
	if version < 1:
		var games: Dictionary = {}
		var old_stars: Dictionary = out.get("stars", {})
		for game_id: String in old_stars:
			games[game_id] = {"best_score": 0, "best_stars": int(old_stars[game_id])}
		out.erase("stars")
		out["games"] = games
		version = 1
	var base: Dictionary = defaults()
	for key: String in base:
		if not out.has(key):
			out[key] = base[key]
	var settings: Dictionary = out["settings"]
	var base_settings: Dictionary = default_settings()
	for key: String in base_settings:
		if not settings.has(key):
			settings[key] = base_settings[key]
	out["coins"] = int(out["coins"])
	out["version"] = version
	return out


func load_file() -> void:
	# The .tmp file is a finished write that was not renamed yet; .bak is the save before it.
	for candidate: String in [path, path + ".tmp", path + ".bak"]:
		var parsed: Variant = _read_json(candidate)
		if parsed is Dictionary:
			if candidate != path:
				push_warning("Save file unreadable, using %s" % candidate)
			data = migrate(parsed)
			return
	if FileAccess.file_exists(path):
		push_warning("Save file unreadable, starting fresh: %s" % path)
	data = defaults()


static func _read_json(file_path: String) -> Variant:
	if not FileAccess.file_exists(file_path):
		return null
	var json: JSON = JSON.new()
	if json.parse(FileAccess.get_file_as_string(file_path)) != OK:
		return null
	return json.data


## Writes to a temp file first and swaps it in, so a crash mid-write never
## leaves a half-written save behind.
func save_file() -> bool:
	var tmp_path: String = path + ".tmp"
	var file: FileAccess = FileAccess.open(tmp_path, FileAccess.WRITE)
	if file == null:
		push_error("Cannot write save file: %s" % path)
		return false
	file.store_string(JSON.stringify(data, "\t"))
	var write_error: Error = file.get_error()
	file.close()
	if write_error != OK:
		DirAccess.remove_absolute(tmp_path)
		push_error("Cannot write save file: %s" % path)
		return false
	var backup_path: String = path + ".bak"
	if FileAccess.file_exists(path):
		if FileAccess.file_exists(backup_path):
			DirAccess.remove_absolute(backup_path)
		DirAccess.rename_absolute(path, backup_path)
	if DirAccess.rename_absolute(tmp_path, path) != OK:
		push_error("Cannot replace save file: %s" % path)
		return false
	return true


func get_coins() -> int:
	return int(data["coins"])


func set_coins(value: int) -> void:
	data["coins"] = maxi(value, 0)


func is_unlocked(game_id: String) -> bool:
	var unlocks: Array = data["unlocks"]
	return unlocks.has(game_id)


func unlock(game_id: String) -> void:
	var unlocks: Array = data["unlocks"]
	if not unlocks.has(game_id):
		unlocks.append(game_id)


func _game_entry(game_id: String) -> Dictionary:
	var games: Dictionary = data["games"]
	if not games.has(game_id):
		games[game_id] = {"best_score": 0, "best_stars": 0}
	return games[game_id]


func get_best_stars(game_id: String) -> int:
	return int(_game_entry(game_id)["best_stars"])


func get_best_score(game_id: String) -> int:
	return int(_game_entry(game_id)["best_score"])


## Keeps the best score and best stars seen so far. Returns true if either improved.
func record_result(game_id: String, score: int, stars: int) -> bool:
	var entry: Dictionary = _game_entry(game_id)
	var improved: bool = false
	if score > int(entry["best_score"]):
		entry["best_score"] = score
		improved = true
	if stars > int(entry["best_stars"]):
		entry["best_stars"] = stars
		improved = true
	return improved


## Free-form per-game values, such as stars per map.
func get_game_value(game_id: String, key: String, fallback: Variant) -> Variant:
	return _game_entry(game_id).get(key, fallback)


func set_game_value(game_id: String, key: String, value: Variant) -> void:
	_game_entry(game_id)[key] = value


func get_setting(key: String) -> Variant:
	var settings: Dictionary = data["settings"]
	return settings.get(key, default_settings().get(key))


func set_setting(key: String, value: Variant) -> void:
	var settings: Dictionary = data["settings"]
	settings[key] = value


## The game and level the player last started, for the Continue button.
func get_last_played() -> Dictionary:
	var last: Dictionary = data["last_played"]
	return {"game": str(last.get("game", "")), "level": int(last.get("level", -1))}


func set_last_played(game_id: String, level: int) -> void:
	data["last_played"] = {"game": game_id, "level": level}


## First-run hints use the "hints_done" key that version 1 saves already have.
func is_tutorial_done(game_id: String) -> bool:
	return bool(get_game_value(game_id, "hints_done", false))


func set_tutorial_done(game_id: String, done: bool = true) -> void:
	set_game_value(game_id, "hints_done", done)


## Shows every first-run hint again.
func reset_tutorials() -> void:
	var games: Dictionary = data["games"]
	for game_id: String in games:
		(games[game_id] as Dictionary).erase("hints_done")
