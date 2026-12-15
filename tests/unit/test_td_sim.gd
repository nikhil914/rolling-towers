extends GutTest

var waves: TdWaveSet = preload("res://games/rolling_towers/data/waves_01.tres")


func _run_until_over(sim: TdSim, max_seconds: float) -> void:
	var t: float = 0.0
	while not sim.is_over() and t < max_seconds:
		sim.step(TdSim.STEP)
		t += TdSim.STEP


func _enemy(offset: float, path: int = 0) -> TdEnemy:
	var e: TdEnemy = TdEnemy.new()
	e.reset(waves.enemies[0], path)
	e.offset = offset
	return e


func test_wave_file_is_valid() -> void:
	assert_eq(waves.validate().size(), 0, ", ".join(waves.validate()))
	assert_eq(waves.waves.size(), 10)


func test_runner_spawns_every_enemy_of_a_wave() -> void:
	var runner: TdWaveRunner = TdWaveRunner.new(waves)
	var expected: int = 0
	for group: TdWaveGroup in waves.waves[0].groups:
		expected += group.count
	var spawns: Array[TdWaveRunner.Spawn] = []
	var warnings: Array[TdWaveRunner.Warning] = []
	var t: float = 0.0
	while t < 200.0 and not runner.all_spawned():
		runner.update(t, spawns, warnings)
		t += 0.1
	assert_eq(spawns.size(), expected)
	assert_eq(warnings.size(), waves.waves[0].groups.size())


func test_warning_comes_before_spawn() -> void:
	var runner: TdWaveRunner = TdWaveRunner.new(waves)
	var spawns: Array[TdWaveRunner.Spawn] = []
	var warnings: Array[TdWaveRunner.Warning] = []
	var first_spawn_at: float = waves.first_wave_delay + waves.waves[0].groups[0].delay
	runner.update(first_spawn_at - waves.telegraph_seconds, spawns, warnings)
	assert_eq(warnings.size(), 1)
	assert_eq(spawns.size(), 0)


func test_start_now_skips_countdown() -> void:
	var runner: TdWaveRunner = TdWaveRunner.new(waves)
	runner.start_now(1.0)
	var spawns: Array[TdWaveRunner.Spawn] = []
	var warnings: Array[TdWaveRunner.Warning] = []
	assert_true(runner.update(1.0, spawns, warnings))
	assert_eq(spawns.size(), 1)


func test_no_towers_means_twenty_leaks_and_a_loss() -> void:
	var paths: Array[PackedVector2Array] = [PackedVector2Array([Vector2(0, 0), Vector2(300, 0)])]
	var sim: TdSim = TdSim.new(waves, paths, 1)
	watch_signals(sim)
	_run_until_over(sim, 600.0)
	assert_eq(sim.state, TdSim.State.LOST)
	assert_eq(sim.leaks, waves.leak_limit)
	assert_signal_emitted_with_parameters(sim, "finished", [false])


func test_targeting_picks_furthest_enemy_in_range() -> void:
	var lengths: PackedFloat32Array = [1000.0]
	var near_start: TdEnemy = _enemy(100.0)
	near_start.position = Vector2(10, 0)
	var ahead: TdEnemy = _enemy(400.0)
	ahead.position = Vector2(50, 0)
	var out_of_range: TdEnemy = _enemy(900.0)
	out_of_range.position = Vector2(5000, 0)
	var list: Array[TdEnemy] = [near_start, ahead, out_of_range]
	assert_eq(TdTargeting.pick(Vector2.ZERO, 200.0, list, lengths), ahead)


func test_targeting_ignores_dead_enemies() -> void:
	var dead: TdEnemy = _enemy(500.0)
	dead.alive = false
	var list: Array[TdEnemy] = [dead]
	assert_null(TdTargeting.pick(Vector2.ZERO, 200.0, list, PackedFloat32Array([1000.0])))


func test_kill_pays_reward_and_slow_applies() -> void:
	var paths: Array[PackedVector2Array] = [PackedVector2Array([Vector2(0, 0), Vector2(300, 0)])]
	var sim: TdSim = TdSim.new(waves, paths, 1)
	var e: TdEnemy = _enemy(0.0)
	sim.damage_enemy(e, 1.0, 0.5, 2.0)
	assert_eq(e.slow_factor, 0.5)
	var gold: int = sim.gold
	sim.damage_enemy(e, 1000.0, 1.0, 0.0)
	assert_false(e.alive)
	assert_eq(sim.gold, gold + e.def.reward)


func test_star_thresholds() -> void:
	var limits: PackedInt32Array = waves.star_leak_limits
	assert_eq(TdStars.from_leaks(0, limits), 3)
	assert_eq(TdStars.from_leaks(2, limits), 3)
	assert_eq(TdStars.from_leaks(3, limits), 2)
	assert_eq(TdStars.from_leaks(9, limits), 2)
	assert_eq(TdStars.from_leaks(10, limits), 1)
	assert_eq(TdStars.from_leaks(19, limits), 1)
	assert_eq(TdStars.from_leaks(20, limits), 0)


func test_same_seed_same_result() -> void:
	var a: RtGame = _scripted_game()
	var b: RtGame = _scripted_game()
	_run_game(a)
	_run_game(b)
	assert_eq(a.sim.leaks, b.sim.leaks)
	assert_eq(a.sim.gold, b.sim.gold)
	assert_eq(a.sim.kills, b.sim.kills)


func _scripted_game() -> RtGame:
	var towers: RtTowerSet = load("res://games/rolling_towers/data/towers.tres")
	var map: TdMapDef = load("res://games/rolling_towers/data/map_01.tres")
	var game: RtGame = RtGame.new(towers, waves, map, 42)
	game.buy(towers.find("bolt"), 1, 200.0)
	game.buy(towers.find("bolt"), 2, 300.0)
	return game


func _run_game(game: RtGame) -> void:
	var t: float = 0.0
	while not game.sim.is_over() and t < 120.0:
		game.step(TdSim.STEP)
		t += TdSim.STEP


func _trait_sim() -> TdSim:
	var set: TdWaveSet = TdWaveSet.new()
	for id: String in ["grunt", "shell", "mender", "splitter", "swarm"]:
		set.enemies.append(load("res://games/rolling_towers/data/enemies/%s.tres" % id) as TdEnemyDef)
	var wave: TdWaveDef = TdWaveDef.new()
	var group: TdWaveGroup = TdWaveGroup.new()
	group.enemy_id = "grunt"
	wave.groups.append(group)
	set.waves.append(wave)
	set.first_wave_delay = 1000.0
	var paths: Array[PackedVector2Array] = [PackedVector2Array([Vector2(0, 0), Vector2(3000, 0)])]
	return TdSim.new(set, paths, 1)


func test_armor_takes_flat_damage_off_each_hit() -> void:
	var sim: TdSim = _trait_sim()
	var shell: TdEnemy = sim._spawn(sim.wave_set.find_enemy("shell"), 0, 1.0)
	var armor: float = shell.def.armor
	sim.damage_enemy(shell, 40.0, 1.0, 0.0)
	assert_almost_eq(shell.max_hp - shell.hp, 40.0 - armor, 0.001)


func test_armor_never_blocks_a_whole_hit() -> void:
	var sim: TdSim = _trait_sim()
	var shell: TdEnemy = sim._spawn(sim.wave_set.find_enemy("shell"), 0, 1.0)
	sim.damage_enemy(shell, 4.0, 1.0, 0.0)
	assert_almost_eq(shell.max_hp - shell.hp, 4.0 * shell.def.min_hit_share, 0.001)


func test_mender_heals_but_not_past_full() -> void:
	var sim: TdSim = _trait_sim()
	var mender: TdEnemy = sim._spawn(sim.wave_set.find_enemy("mender"), 0, 1.0)
	mender.hp = mender.max_hp - 20.0
	for i: int in 60:
		sim.step(TdSim.STEP)
	assert_almost_eq(mender.hp, mender.max_hp - 20.0 + mender.def.regen, 0.1)
	for i: int in 600:
		sim.step(TdSim.STEP)
	assert_eq(mender.hp, mender.max_hp)


func test_splitter_leaves_smaller_enemies_behind() -> void:
	var sim: TdSim = _trait_sim()
	var splitter: TdEnemy = sim._spawn(sim.wave_set.find_enemy("splitter"), 0, 2.0)
	splitter.offset = 400.0
	sim.damage_enemy(splitter, 10000.0, 1.0, 0.0)
	sim.step(TdSim.STEP)
	var children: Array[TdEnemy] = []
	for e: TdEnemy in sim.enemies:
		if e.alive and e.def.id == "swarm":
			children.append(e)
	assert_eq(children.size(), splitter.def.split_count)
	for child: TdEnemy in children:
		assert_lte(child.offset, 400.0 + child.def.speed * TdSim.STEP + 0.01)
		assert_almost_eq(child.max_hp, child.def.hp * 2.0, 0.001, "keeps the wave's hp scale")
	assert_false(sim.is_over())


func test_every_rolling_towers_split_names_a_known_enemy() -> void:
	var sim: TdSim = _trait_sim()
	assert_eq(sim.wave_set.validate().size(), 0)
	var bad: TdWaveSet = TdWaveSet.new()
	var def: TdEnemyDef = TdEnemyDef.new()
	def.id = "odd"
	def.split_into = "nobody"
	def.split_count = 2
	bad.enemies.append(def)
	assert_gt(bad.validate().size(), 1)
