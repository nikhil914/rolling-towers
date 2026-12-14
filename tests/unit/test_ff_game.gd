extends GutTest

var config: FfConfig = preload("res://games/friendly_fire/data/config.tres")
var waves: TdWaveSet = preload("res://games/friendly_fire/data/waves_01.tres")
var map: TdMapDef


func before_each() -> void:
	map = TdMapDef.new()
	map.paths.append(PackedVector2Array([Vector2(0, 0), Vector2(1000, 0)]))
	map.spots = PackedVector2Array([Vector2(100, 100), Vector2(300, 100), Vector2(500, 100)])


func _game() -> FfGame:
	var game: FfGame = FfGame.new(config, waves, map, 3)
	game.sim.gold = 10000
	return game


func _shot(game: FfGame, from: Vector2, velocity: Vector2, owner: TdTower = null) -> TdProjectile:
	var p: TdProjectile = TdProjectile.new()
	p.position = from
	p.velocity = velocity
	p.linear = true
	p.homing = false
	p.alive = true
	p.damage = 5.0
	p.owner = owner
	game.sim.projectiles.append(p)
	return p


func _run(game: FfGame, seconds: float) -> void:
	var t: float = 0.0
	while t < seconds:
		game.step(TdSim.STEP)
		t += TdSim.STEP


func test_miss_keeps_flying_past_target() -> void:
	var game: FfGame = _game()
	var tower: FfTower = game.buy(config.find("blaster"), 0)
	var enemy: TdEnemy = TdEnemy.new()
	enemy.reset(waves.enemies[0], 0)
	enemy.offset = 600.0
	enemy.position = Vector2(600, 0)
	var p: TdProjectile = game.sim.fire(tower, enemy)
	assert_true(p.linear)
	enemy.alive = false
	_run(game, 0.6)
	assert_true(p.alive, "still flying after passing the aim point")
	assert_gt(p.position.distance_to(tower.position), tower.position.distance_to(Vector2(600, 0)))


func test_stray_shot_damages_base() -> void:
	var game: FfGame = _game()
	var hp: int = game.base_hp
	_shot(game, game.base.position + Vector2(-300, 0), Vector2(1000, 0))
	_run(game, 0.5)
	assert_eq(game.base_hp, hp - config.stray_base_damage)
	assert_eq(game.sim.strays, 1)


func test_wall_absorbs_shot_and_loses_hp() -> void:
	var game: FfGame = _game()
	var wall_at: Vector2 = Vector2(700, 200)
	var wall: TdObstacle = game.build_wall(wall_at)
	assert_not_null(wall)
	var hp: int = game.base_hp
	var p: TdProjectile = _shot(game, wall_at + Vector2(-300, 0), Vector2(1000, 0))
	_run(game, 0.5)
	assert_false(p.alive)
	assert_eq(wall.hp, config.wall_hp - 1)
	assert_eq(game.base_hp, hp)


func test_wall_breaks_after_enough_hits() -> void:
	var game: FfGame = _game()
	var wall: TdObstacle = game.build_wall(Vector2(700, 200))
	for i: int in config.wall_hp:
		_shot(game, Vector2(400, 200), Vector2(1000, 0))
		_run(game, 0.4)
	assert_false(wall.alive)
	assert_eq(game.walls.size(), 0)


func test_walls_cannot_sit_on_path_or_spots() -> void:
	var game: FfGame = _game()
	assert_false(game.can_place_wall(Vector2(400, 10)))
	assert_false(game.can_place_wall(map.spots[1]))
	assert_true(game.can_place_wall(Vector2(400, 300)))


func test_stray_shot_stuns_other_tower() -> void:
	var game: FfGame = _game()
	var shooter: FfTower = game.buy(config.find("blaster"), 0)
	var victim: FfTower = game.buy(config.find("blaster"), 2)
	_shot(game, shooter.position, Vector2(1000, 0), shooter)
	_run(game, 0.5)
	assert_almost_eq(victim.stunned_left, config.stun_seconds, 0.6)
	assert_eq(shooter.stunned_left, 0.0, "own shots pass through the shooter")


func test_stunned_tower_does_not_fire() -> void:
	var game: FfGame = _game()
	var tower: FfTower = game.buy(config.find("blaster"), 0)
	tower.stunned_left = 1.0
	var enemy: TdEnemy = game.sim._spawn(waves.enemies[0], 0, 1.0)
	enemy.offset = 100.0
	enemy.position = Vector2(100, 0)
	watch_signals(game.sim)
	for i: int in 30:
		game.sim._fire_towers(TdSim.STEP)
	assert_signal_not_emitted(game.sim, "projectile_fired")
	tower.stunned_left = 0.0
	game.sim._fire_towers(TdSim.STEP)
	assert_signal_emitted(game.sim, "projectile_fired")


func test_leak_damages_base_and_loses_at_zero() -> void:
	var game: FfGame = _game()
	game.base_hp = 1
	watch_signals(game.sim)
	var enemy: TdEnemy = game.sim._spawn(waves.enemies[0], 0, 1.0)
	enemy.offset = 999.0
	game.step(TdSim.STEP)
	assert_eq(game.base_hp, 0)
	assert_eq(game.sim.state, TdSim.State.LOST)
	assert_signal_emitted_with_parameters(game.sim, "finished", [false])


func test_spots_hold_one_tower() -> void:
	var game: FfGame = _game()
	assert_not_null(game.buy(config.find("cannon"), 1))
	assert_null(game.buy(config.find("cannon"), 1))
	assert_eq(game.nearest_free_spot(map.spots[1], 50.0), -1)
	assert_eq(game.nearest_free_spot(map.spots[0] + Vector2(10, 0), 50.0), 0)


func test_fire_preview_shows_base_behind_path() -> void:
	var game: FfGame = _game()
	var lines: Array[Dictionary] = game.fire_preview(Vector2(900, -200), config.find("cannon"))
	var hits_base: bool = false
	for line: Dictionary in lines:
		if int(line["kind"]) == TdObstacle.Kind.BASE:
			hits_base = true
	assert_gt(lines.size(), 0)
	assert_true(hits_base)


func test_sell_removes_tower_obstacle() -> void:
	var game: FfGame = _game()
	var tower: FfTower = game.buy(config.find("frost"), 0)
	assert_true(game.sim.obstacles.has(tower.obstacle))
	game.sell(tower)
	assert_false(game.sim.obstacles.has(tower.obstacle))


func test_levels_are_valid() -> void:
	var list: TdLevelList = load("res://games/friendly_fire/data/levels.tres")
	assert_eq(list.levels.size(), 3)
	for level: TdLevel in list.levels:
		assert_eq(level.waves.validate().size(), 0, level.map.id)
		assert_eq(level.waves.waves.size(), 10)
		assert_gt(level.map.spots.size(), 0)


func test_free_spots_lists_empty_spots() -> void:
	var game: FfGame = _game()
	assert_eq(Array(game.free_spots()), [0, 1, 2])
	game.buy(config.find("blaster"), 1)
	assert_eq(Array(game.free_spots()), [0, 2])
