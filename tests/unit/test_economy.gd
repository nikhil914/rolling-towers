extends GutTest

const EconomyScript: GDScript = preload("res://shared/economy.gd")

var economy: Node


func before_each() -> void:
	economy = EconomyScript.new()
	economy.store = SaveStore.new("user://test_economy.json")
	autofree(economy)


func test_add_and_spend() -> void:
	economy.add(100)
	assert_true(economy.spend(60))
	assert_eq(economy.coins(), 40)


func test_spend_fails_when_short() -> void:
	economy.add(10)
	assert_false(economy.spend(11))
	assert_eq(economy.coins(), 10)


func test_coins_never_negative() -> void:
	assert_false(economy.spend(-5))
	economy.add(-50)
	assert_eq(economy.coins(), 0)


func test_buy_unlock_records_unlock() -> void:
	var game: GameInfo = GameInfo.new()
	game.id = "ants"
	game.unlock_cost = 300
	assert_false(economy.buy_unlock(game))
	assert_false(economy.store.is_unlocked("ants"))
	economy.add(300)
	assert_true(economy.buy_unlock(game))
	assert_true(economy.store.is_unlocked("ants"))
	assert_eq(economy.coins(), 0)


func test_catalog_has_five_games_with_scenes() -> void:
	var catalog: GameCatalog = GameCatalog.load_default()
	assert_eq(catalog.games.size(), 5)
	for game: GameInfo in catalog.games:
		assert_true(ResourceLoader.exists(game.scene_path), game.scene_path)
	assert_eq(catalog.find("rolling_towers").unlock_cost, 0)


func test_unbuilt_game_cannot_be_bought() -> void:
	var game: GameInfo = GameInfo.new()
	game.id = "bridge"
	game.unlock_cost = 100
	game.available = false
	economy.add(500)
	assert_false(economy.buy_unlock(game))
	assert_false(economy.store.is_unlocked("bridge"))
	assert_eq(economy.coins(), 500, "no coins spent")


func test_catalog_marks_unbuilt_games_and_play_scenes() -> void:
	var catalog: GameCatalog = GameCatalog.load_default()
	for game: GameInfo in catalog.games:
		if game.available:
			assert_true(ResourceLoader.exists(game.play_path), game.play_path)
	assert_false(catalog.find("bridge").available)
	assert_false(catalog.find("ants").available)
