extends GutTest

const TEST_PATH: String = "user://test_save_store.json"


func after_each() -> void:
	for file_path: String in [TEST_PATH, TEST_PATH + ".tmp", TEST_PATH + ".bak"]:
		if FileAccess.file_exists(file_path):
			DirAccess.remove_absolute(file_path)


func _write(file_path: String, text: String) -> void:
	var file: FileAccess = FileAccess.open(file_path, FileAccess.WRITE)
	file.store_string(text)
	file.close()


func test_round_trip_keeps_values() -> void:
	var store: SaveStore = SaveStore.new(TEST_PATH)
	store.set_coins(123)
	store.unlock("island")
	store.record_result("rolling_towers", 900, 2)
	store.set_setting("haptics", false)
	assert_true(store.save_file())

	var loaded: SaveStore = SaveStore.new(TEST_PATH)
	loaded.load_file()
	assert_eq(loaded.get_coins(), 123)
	assert_true(loaded.is_unlocked("island"))
	assert_eq(loaded.get_best_stars("rolling_towers"), 2)
	assert_eq(loaded.get_best_score("rolling_towers"), 900)
	assert_false(bool(loaded.get_setting("haptics")))
	assert_eq(int(loaded.data["version"]), SaveStore.VERSION)


func test_missing_file_gives_defaults() -> void:
	var store: SaveStore = SaveStore.new(TEST_PATH)
	store.load_file()
	assert_eq(store.get_coins(), 0)
	assert_eq(float(store.get_setting("music_volume")), 0.8)


func test_corrupt_file_gives_defaults() -> void:
	var file: FileAccess = FileAccess.open(TEST_PATH, FileAccess.WRITE)
	file.store_string("{not json")
	file.close()
	var store: SaveStore = SaveStore.new(TEST_PATH)
	store.load_file()
	assert_eq(store.get_coins(), 0)
	assert_push_warning("Save file unreadable")


func test_save_leaves_no_temp_file() -> void:
	var store: SaveStore = SaveStore.new(TEST_PATH)
	store.set_coins(5)
	assert_true(store.save_file())
	store.set_coins(6)
	assert_true(store.save_file())
	assert_false(FileAccess.file_exists(TEST_PATH + ".tmp"))
	assert_true(FileAccess.file_exists(TEST_PATH + ".bak"))


func test_corrupt_file_falls_back_to_backup() -> void:
	var store: SaveStore = SaveStore.new(TEST_PATH)
	store.set_coins(77)
	store.save_file()
	store.save_file()
	_write(TEST_PATH, "{half writ")
	var loaded: SaveStore = SaveStore.new(TEST_PATH)
	loaded.load_file()
	assert_eq(loaded.get_coins(), 77)
	assert_push_warning("Save file unreadable")


func test_finished_temp_file_is_used_when_save_is_missing() -> void:
	var store: SaveStore = SaveStore.new(TEST_PATH)
	store.set_coins(31)
	_write(TEST_PATH + ".tmp", JSON.stringify(store.data))
	var loaded: SaveStore = SaveStore.new(TEST_PATH)
	loaded.load_file()
	assert_eq(loaded.get_coins(), 31)
	assert_push_warning("Save file unreadable")


func test_migrate_from_version_0() -> void:
	var old: Dictionary = {"coins": 40.0, "stars": {"rolling_towers": 3}, "unlocks": ["rolling_towers"]}
	var migrated: Dictionary = SaveStore.migrate(old)
	assert_eq(int(migrated["version"]), 1)
	assert_false(migrated.has("stars"))
	assert_eq(int(migrated["games"]["rolling_towers"]["best_stars"]), 3)
	assert_eq(migrated["coins"], 40)
	assert_true(migrated["settings"].has("slow_motion"))


func test_migrate_fills_new_settings_keys() -> void:
	var partial: Dictionary = SaveStore.defaults()
	partial["settings"] = {"haptics": false}
	var migrated: Dictionary = SaveStore.migrate(partial)
	assert_false(bool(migrated["settings"]["haptics"]))
	assert_true(bool(migrated["settings"]["slow_motion"]))


func test_best_result_only_improves() -> void:
	var store: SaveStore = SaveStore.new(TEST_PATH)
	assert_true(store.record_result("island", 50, 2))
	assert_false(store.record_result("island", 10, 1))
	assert_eq(store.get_best_score("island"), 50)
	assert_eq(store.get_best_stars("island"), 2)


func test_unlock_persists() -> void:
	var store: SaveStore = SaveStore.new(TEST_PATH)
	store.unlock("bridge")
	store.unlock("bridge")
	store.save_file()
	var loaded: SaveStore = SaveStore.new(TEST_PATH)
	loaded.load_file()
	assert_true(loaded.is_unlocked("bridge"))
	assert_eq((loaded.data["unlocks"] as Array).count("bridge"), 1)


func test_last_played_round_trip() -> void:
	var store: SaveStore = SaveStore.new(TEST_PATH)
	assert_eq(store.get_last_played(), {"game": "", "level": -1})
	store.set_last_played("friendly_fire", 2)
	store.save_file()
	var loaded: SaveStore = SaveStore.new(TEST_PATH)
	loaded.load_file()
	assert_eq(loaded.get_last_played(), {"game": "friendly_fire", "level": 2})


func test_old_save_without_last_played_gets_default() -> void:
	var old: Dictionary = SaveStore.defaults()
	old.erase("last_played")
	var migrated: Dictionary = SaveStore.migrate(old)
	assert_true(migrated.has("last_played"))


func test_tutorial_flags_use_v1_key_and_reset() -> void:
	var v1: Dictionary = SaveStore.defaults()
	v1["games"] = {"rolling_towers": {"best_score": 0, "best_stars": 0, "hints_done": true}}
	var store: SaveStore = SaveStore.new(TEST_PATH)
	store.data = SaveStore.migrate(v1)
	assert_true(store.is_tutorial_done("rolling_towers"))
	assert_false(store.is_tutorial_done("island"))
	store.set_tutorial_done("island")
	assert_true(store.is_tutorial_done("island"))
	store.reset_tutorials()
	assert_false(store.is_tutorial_done("rolling_towers"))
	assert_false(store.is_tutorial_done("island"))


func test_new_settings_survive_round_trip() -> void:
	var store: SaveStore = SaveStore.new(TEST_PATH)
	store.set_setting("theme_mode", "dark")
	store.set_setting("text_scale", 1.3)
	store.set_setting("reduce_motion", true)
	store.save_file()
	var loaded: SaveStore = SaveStore.new(TEST_PATH)
	loaded.load_file()
	assert_eq(str(loaded.get_setting("theme_mode")), "dark")
	assert_almost_eq(float(loaded.get_setting("text_scale")), 1.3, 0.001)
	assert_true(bool(loaded.get_setting("reduce_motion")))


func test_color_aid_defaults_off_for_old_saves() -> void:
	var migrated: Dictionary = SaveStore.migrate({"version": 1, "settings": {"music_volume": 0.5}})
	assert_false(bool(migrated["settings"]["color_aid"]))
	assert_almost_eq(float(migrated["settings"]["music_volume"]), 0.5, 0.001)
