extends GutTest

const TEST_PATH: String = "user://test_island_run_save.json"

var rules: IslandRules = preload("res://games/island/data/rules.tres")


func after_each() -> void:
	if FileAccess.file_exists(TEST_PATH):
		DirAccess.remove_absolute(TEST_PATH)


func _play(game: IslandGame, moves: int) -> void:
	for i: int in moves:
		var empty: int = game.cells.find(IslandGame.EMPTY)
		@warning_ignore("integer_division")
		game.place(0, Vector2i(empty % rules.size, empty / rules.size))


func test_run_survives_a_file_round_trip() -> void:
	var game: IslandGame = IslandGame.new(rules, 99)
	_play(game, 4)
	var store: SaveStore = SaveStore.new(TEST_PATH)
	IslandRunSave.store(store, game, false, 99, 2)
	assert_true(store.save_file())
	var loaded: SaveStore = SaveStore.new(TEST_PATH)
	loaded.load_file()
	var run: Dictionary = IslandRunSave.load_run(loaded, rules, 0)
	assert_false(run.is_empty())
	assert_eq((run["game"] as IslandGame).cells, game.cells)
	assert_eq((run["game"] as IslandGame).score(), game.score())
	assert_eq(run["hints_used"], 2)
	assert_eq(run["seed"], 99)
	assert_false(run["daily"])


func test_old_daily_run_is_dropped() -> void:
	var game: IslandGame = IslandGame.new(rules, 20261213)
	_play(game, 2)
	var store: SaveStore = SaveStore.new(TEST_PATH)
	IslandRunSave.store(store, game, true, 20261213, 0)
	assert_false(IslandRunSave.load_run(store, rules, 20261213).is_empty())
	assert_true(IslandRunSave.load_run(store, rules, 20261214).is_empty())


func test_finished_or_cleared_run_is_not_offered() -> void:
	var store: SaveStore = SaveStore.new(TEST_PATH)
	assert_true(IslandRunSave.load_run(store, rules, 0).is_empty())
	var game: IslandGame = IslandGame.new(rules, 5)
	_play(game, 1)
	IslandRunSave.store(store, game, false, 5, 0)
	IslandRunSave.clear(store)
	assert_true(IslandRunSave.load_run(store, rules, 0).is_empty())
	game.over = true
	IslandRunSave.store(store, game, false, 5, 0)
	assert_true(IslandRunSave.load_run(store, rules, 0).is_empty())


func test_play_screen_picks_up_the_saved_run() -> void:
	var game: IslandGame = IslandGame.new(rules, 4242)
	_play(game, 3)
	var before: Variant = Save.store.get_game_value("island", IslandRunSave.KEY, {})
	IslandRunSave.store(Save.store, game, false, 4242, 1)
	IslandSession.resume = true
	var scene: Node = (load("res://games/island/play.tscn") as PackedScene).instantiate()
	add_child_autofree(scene)
	var resumed: IslandGame = scene.get("game")
	assert_eq(resumed.turn, 3)
	assert_eq(resumed.cells, game.cells)
	assert_eq(scene.get("_hints_used"), 1)
	assert_false(IslandSession.resume)
	Save.store.set_game_value("island", IslandRunSave.KEY, before)
