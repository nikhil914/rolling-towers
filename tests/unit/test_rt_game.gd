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
	var refund: int = game.sell(tower)
	assert_eq(refund, int(floor(tower.def.cost * towers.sell_ratio)))
	assert_eq(game.sim.gold, gold_before - tower.def.cost + refund)
	assert_eq(game.sim.towers.size(), 0)
	assert_eq(game.towers.size(), 0)


func test_sell_counts_upgrades_and_motor() -> void:
	var game: RtGame = _game()
	var def: TdTowerDef = towers.find("bolt")
	var tower: RailTower = game.buy(def, 0, 0.0)
	game.upgrade(tower)
	game.buy_motor(tower)
	var spent: int = def.cost + def.tiers[0].cost + towers.motor_cost
	assert_eq(tower.spent, spent)
	assert_eq(game.sell(tower), int(floor(spent * towers.sell_ratio)))


func test_upgrade_tiers_change_stats_and_cost_gold() -> void:
	var game: RtGame = _game()
	var def: TdTowerDef = towers.find("bolt")
	var tower: RailTower = game.buy(def, 0, 0.0)
	var gold: int = game.sim.gold
	assert_eq(tower.next_upgrade_cost(), def.tiers[0].cost)
	assert_true(game.upgrade(tower))
	assert_eq(game.sim.gold, gold - def.tiers[0].cost)
	assert_eq(tower.damage(), def.tiers[0].damage)
	assert_eq(tower.attack_range(), def.tiers[0].attack_range)
	assert_true(game.upgrade(tower))
	assert_eq(tower.base_fire_rate(), def.tiers[1].fire_rate)
	assert_false(tower.can_upgrade())
	assert_eq(tower.next_upgrade_cost(), -1)
	assert_false(game.upgrade(tower))


func test_upgrade_fails_without_gold() -> void:
	var game: RtGame = _game()
	var tower: RailTower = game.buy(towers.find("frost"), 0, 0.0)
	game.sim.gold = 0
	assert_false(game.upgrade(tower))
	assert_eq(tower.level, 0)


func test_motor_raises_rail_speed_once() -> void:
	var game: RtGame = _game()
	var tower: RailTower = game.buy(towers.find("bolt"), 0, 0.0)
	assert_true(game.buy_motor(tower))
	assert_almost_eq(tower.rail_speed, towers.rail_speed * towers.motor_speed_mult, 0.001)
	assert_false(game.buy_motor(tower))
	game.drag_to(tower, Vector2(600, 100))
	game.step(0.25)
	assert_almost_eq(tower.offset, tower.rail_speed * 0.25, 0.5)


func test_every_tower_has_two_tiers() -> void:
	for def: TdTowerDef in towers.towers:
		assert_eq(def.tiers.size(), 2, def.id)


func test_place_spots_skip_taken_room() -> void:
	var game: RtGame = _game()
	var def: TdTowerDef = towers.find("bolt")
	var all: Array[Vector2] = game.place_spots(def)
	assert_gt(all.size(), 1)
	for spot: Vector2 in all:
		assert_true(game.can_place(def, int(spot.x), spot.y))
	game.buy(def, 0, all[0].y)
	var left: Array[Vector2] = game.place_spots(def)
	assert_eq(left.size(), all.size() - 1)
	assert_false(left.has(all[0]))


func test_place_spots_empty_without_gold() -> void:
	var game: RtGame = _game()
	game.sim.gold = 0
	assert_eq(game.place_spots(towers.find("bolt")).size(), 0)


func test_nudge_moves_goal_and_stays_on_rail() -> void:
	var game: RtGame = _game()
	var tower: RailTower = game.buy(towers.find("bolt"), 0, 100.0)
	game.nudge(tower, 50.0)
	assert_almost_eq(tower.target_offset, 150.0, 0.01)
	game.nudge(tower, -1000.0)
	assert_almost_eq(tower.target_offset, 0.0, 0.01)
	game.nudge(tower, 10000.0)
	assert_almost_eq(tower.target_offset, game.rail_length(0), 0.01)
