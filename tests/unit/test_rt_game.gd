extends GutTest

var towers: RtTowerSet = preload("res://games/rolling_towers/data/towers.tres")
var waves: TdWaveSet = preload("res://games/rolling_towers/data/waves_01.tres")
var map: TdMapDef


func before_each() -> void:
	map = TdMapDef.new()
	map.paths.append(PackedVector2Array([Vector2(0, 0), Vector2(2000, 0)]))
	map.rails.append(PackedVector2Array([Vector2(0, 100), Vector2(600, 100)]))


func _game() -> RtGame:
	var game: RtGame = RtGame.new(towers, waves, map, 7)
	game.sim.gold = 10000
	return game


func test_tower_moves_at_rail_speed() -> void:
	var game: RtGame = _game()
	var tower: RailTower = game.buy(towers.find("bolt"), 0, 0.0)
	game.drag_to(tower, Vector2(600, 100))
	game.step(0.5)
	assert_almost_eq(tower.offset, towers.rail_speed * 0.5, 0.5)
	assert_true(tower.moving)


func test_towers_on_one_rail_block_each_other() -> void:
	var game: RtGame = _game()
	var a: RailTower = game.buy(towers.find("bolt"), 0, 0.0)
	var b: RailTower = game.buy(towers.find("frost"), 0, 300.0)
	game.drag_to(a, Vector2(600, 100))
	for i: int in 300:
		game.step(TdSim.STEP)
	assert_almost_eq(a.offset, b.offset - towers.min_spacing, 0.5)


func test_cannot_place_too_close_or_without_gold() -> void:
	var game: RtGame = _game()
	assert_not_null(game.buy(towers.find("bolt"), 0, 200.0))
	assert_null(game.buy(towers.find("bolt"), 0, 200.0 + towers.min_spacing * 0.5))
	game.sim.gold = 0
	assert_null(game.buy(towers.find("bolt"), 0, 500.0))


func test_grab_prefers_tower_then_rail() -> void:
	var game: RtGame = _game()
	var a: RailTower = game.buy(towers.find("bolt"), 0, 100.0)
	var b: RailTower = game.buy(towers.find("bolt"), 0, 500.0)
	assert_eq(game.grab(Vector2(110, 120), 48.0, 32.0), a)
	assert_eq(game.grab(Vector2(420, 120), 48.0, 32.0), b, "nearest tower on the touched rail")
	assert_null(game.grab(Vector2(300, 400), 48.0, 32.0))


func test_moving_tower_fires_slower() -> void:
	var game: RtGame = _game()
	var tower: RailTower = game.buy(towers.find("bolt"), 0, 0.0)
	assert_almost_eq(tower.current_fire_rate(), tower.def.fire_rate, 0.001)
	tower.moving = true
	assert_almost_eq(tower.current_fire_rate(), tower.def.fire_rate * towers.move_fire_mult, 0.001)


func test_sell_refunds_share_of_spent() -> void:
	var game: RtGame = _game()
	var gold_before: int = game.sim.gold
	var tower: RailTower = game.buy(towers.find("mortar"), 0, 0.0)
	var refund: int = game.sell(tower, 0.7)
	assert_eq(refund, int(floor(tower.def.cost * 0.7)))
	assert_eq(game.sim.gold, gold_before - tower.def.cost + refund)
	assert_eq(game.sim.towers.size(), 0)
