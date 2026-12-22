extends SceneTree
## Rebuilds the Friendly Fire Defense data files under res://games/friendly_fire/data/.
## Run: godot --headless --path . -s res://tools/make_friendly_fire_data.gd

const DIR: String = "res://games/friendly_fire/data/"


func _init() -> void:
	_save(_config(), "config.tres")
	var maps: Array[TdMapDef] = [_map_01(), _map_02(), _map_03()]
	var waves: Array[TdWaveSet] = [_waves_01(), _waves_02(), _waves_03()]
	var unlocks: Array[int] = [0, 2, 5]
	var list: TdLevelList = TdLevelList.new()
	for i: int in 3:
		_save(maps[i], "map_%02d.tres" % (i + 1))
		_save(waves[i], "waves_%02d.tres" % (i + 1))
		var level: TdLevel = TdLevel.new()
		level.map = load(DIR + "map_%02d.tres" % (i + 1))
		level.waves = load(DIR + "waves_%02d.tres" % (i + 1))
		level.stars_to_unlock = unlocks[i]
		list.levels.append(level)
	_save(list, "levels.tres")
	quit()


func _save(res: Resource, file: String) -> void:
	print(file, ": ", error_string(ResourceSaver.save(res, DIR + file)))


func _tower(id: String, title: String, color: String, cost: int, damage: float, rate: float, reach: float, speed: float, spread: float) -> TdTowerDef:
	var t: TdTowerDef = TdTowerDef.new()
	t.id = id
	t.display_name = title
	t.color = Color(color)
	t.cost = cost
	t.damage = damage
	t.fire_rate = rate
	t.attack_range = reach
	t.shot = TdTowerDef.Shot.LINEAR
	t.projectile_speed = speed
	t.spread_degrees = spread
	return t


func _tier(cost: int, damage: float, rate: float, reach: float, splash: float, slow: float, slow_time: float) -> TdTowerTier:
	var t: TdTowerTier = TdTowerTier.new()
	t.cost = cost
	t.damage = damage
	t.fire_rate = rate
	t.attack_range = reach
	t.splash_radius = splash
	t.slow_factor = slow
	t.slow_seconds = slow_time
	return t


func _config() -> FfConfig:
	var c: FfConfig = FfConfig.new()
	var blaster: TdTowerDef = _tower("blaster", "Blaster", "4fc3f7", 50, 6.0, 3.0, 260.0, 1000.0, 7.0)
	blaster.tiers.append(_tier(60, 9.0, 3.4, 270.0, 0.0, 1.0, 0.0))
	blaster.tiers.append(_tier(100, 14.0, 4.0, 290.0, 0.0, 1.0, 0.0))
	c.towers.append(blaster)
	var cannon: TdTowerDef = _tower("cannon", "Cannon", "ff8a65", 100, 26.0, 0.7, 320.0, 650.0, 3.0)
	cannon.splash_radius = 80.0
	cannon.tiers.append(_tier(90, 40.0, 0.75, 330.0, 90.0, 1.0, 0.0))
	cannon.tiers.append(_tier(150, 62.0, 0.8, 350.0, 100.0, 1.0, 0.0))
	c.towers.append(cannon)
	var frost: TdTowerDef = _tower("frost", "Frost", "b39ddb", 70, 3.0, 1.4, 230.0, 800.0, 5.0)
	frost.slow_factor = 0.5
	frost.slow_seconds = 1.5
	frost.tiers.append(_tier(60, 5.0, 1.6, 245.0, 0.0, 0.4, 2.0))
	frost.tiers.append(_tier(100, 8.0, 1.8, 260.0, 0.0, 0.3, 2.5))
	c.towers.append(frost)
	return c


func _enemy(id: String, color: String, hp: float, speed: float, reward: int, radius: float, base_damage: int) -> TdEnemyDef:
	var e: TdEnemyDef = TdEnemyDef.new()
	e.id = id
	e.color = Color(color)
	e.hp = hp
	e.speed = speed
	e.reward = reward
	e.radius = radius
	e.base_damage = base_damage
	return e


func _base_waves(start_gold: int) -> TdWaveSet:
	var set: TdWaveSet = TdWaveSet.new()
	set.enemies.append(_enemy("grunt", "8bc34a", 30.0, 100.0, 4, 22.0, 1))
	set.enemies.append(_enemy("runner", "ffeb3b", 18.0, 160.0, 5, 17.0, 1))
	set.enemies.append(_enemy("brute", "e57373", 150.0, 65.0, 14, 30.0, 3))
	set.start_gold = start_gold
	set.leak_limit = 1000
	return set


func _wave(hp_scale: float, groups: Array) -> TdWaveDef:
	var wave: TdWaveDef = TdWaveDef.new()
	wave.hp_scale = hp_scale
	for g: Array in groups:
		var group: TdWaveGroup = TdWaveGroup.new()
		group.enemy_id = g[0]
		group.count = g[1]
		group.interval = g[2]
		group.delay = g[3]
		if g.size() > 4:
			group.path_index = g[4]
		wave.groups.append(group)
	return wave


func _map_01() -> TdMapDef:
	var map: TdMapDef = TdMapDef.new()
	map.id = "crossfire_yard"
	map.display_name = "Crossfire Yard"
	map.paths.append(PackedVector2Array([
		Vector2(-60, 460), Vector2(480, 460), Vector2(480, 230), Vector2(1000, 230),
		Vector2(1000, 700), Vector2(1480, 700), Vector2(1480, 460), Vector2(1720, 460),
	]))
	map.spots = PackedVector2Array([
		Vector2(300, 320), Vector2(300, 600), Vector2(740, 360), Vector2(740, 560),
		Vector2(1240, 360), Vector2(1240, 560), Vector2(860, 820), Vector2(1700, 260),
		Vector2(1700, 660), Vector2(1240, 240),
	])
	return map


func _map_02() -> TdMapDef:
	var map: TdMapDef = TdMapDef.new()
	map.id = "ring_road"
	map.display_name = "Ring Road"
	map.paths.append(PackedVector2Array([
		Vector2(-60, 230), Vector2(1600, 230), Vector2(1600, 720), Vector2(360, 720),
		Vector2(360, 460), Vector2(960, 460),
	]))
	map.spots = PackedVector2Array([
		Vector2(700, 345), Vector2(1100, 345), Vector2(1400, 475), Vector2(1100, 590),
		Vector2(700, 590), Vector2(200, 350), Vector2(200, 640), Vector2(1780, 475),
		Vector2(1000, 815), Vector2(1780, 260),
	])
	return map


func _map_03() -> TdMapDef:
	var map: TdMapDef = TdMapDef.new()
	map.id = "two_lanes"
	map.display_name = "Two Lanes"
	map.paths.append(PackedVector2Array([
		Vector2(-60, 230), Vector2(700, 230), Vector2(700, 360), Vector2(1300, 360),
		Vector2(1300, 460), Vector2(1700, 460),
	]))
	map.paths.append(PackedVector2Array([
		Vector2(-60, 720), Vector2(900, 720), Vector2(900, 560), Vector2(1300, 560),
		Vector2(1300, 460), Vector2(1700, 460),
	]))
	map.spots = PackedVector2Array([
		Vector2(400, 340), Vector2(400, 610), Vector2(1150, 240), Vector2(1000, 240),
		Vector2(1000, 660), Vector2(700, 815), Vector2(1100, 460), Vector2(1500, 300),
		Vector2(1500, 620), Vector2(200, 480),
	])
	return map


func _waves_01() -> TdWaveSet:
	var set: TdWaveSet = _base_waves(180)
	set.waves.append(_wave(0.8, [["grunt", 8, 1.2, 0.0]]))
	set.waves.append(_wave(0.92, [["grunt", 12, 1.0, 0.0]]))
	set.waves.append(_wave(1.04, [["grunt", 8, 1.0, 0.0], ["runner", 6, 0.8, 6.0]]))
	set.waves.append(_wave(1.16, [["runner", 12, 0.6, 0.0]]))
	set.waves.append(_wave(1.28, [["brute", 3, 3.0, 0.0], ["grunt", 10, 0.8, 2.0]]))
	set.waves.append(_wave(1.44, [["grunt", 14, 0.6, 0.0], ["runner", 8, 0.5, 8.0]]))
	set.waves.append(_wave(1.6, [["brute", 6, 2.0, 0.0], ["runner", 10, 0.5, 4.0]]))
	set.waves.append(_wave(1.84, [["grunt", 20, 0.45, 0.0], ["brute", 4, 2.5, 6.0]]))
	set.waves.append(_wave(2.08, [["runner", 20, 0.35, 0.0], ["brute", 6, 1.8, 3.0]]))
	set.waves.append(_wave(2.4, [["brute", 10, 1.5, 0.0], ["grunt", 20, 0.4, 2.0], ["runner", 16, 0.35, 10.0]]))
	return set


func _waves_02() -> TdWaveSet:
	var set: TdWaveSet = _base_waves(220)
	set.waves.append(_wave(1.24, [["grunt", 10, 1.0, 0.0]]))
	set.waves.append(_wave(1.47, [["runner", 12, 0.7, 0.0]]))
	set.waves.append(_wave(1.7, [["grunt", 12, 0.8, 0.0], ["runner", 8, 0.6, 5.0]]))
	set.waves.append(_wave(1.92, [["brute", 4, 2.5, 0.0], ["grunt", 10, 0.7, 3.0]]))
	set.waves.append(_wave(2.15, [["runner", 18, 0.45, 0.0]]))
	set.waves.append(_wave(2.49, [["brute", 6, 2.0, 0.0], ["runner", 12, 0.45, 4.0]]))
	set.waves.append(_wave(2.83, [["grunt", 24, 0.4, 0.0], ["brute", 4, 2.2, 5.0]]))
	set.waves.append(_wave(3.17, [["brute", 8, 1.6, 0.0], ["runner", 16, 0.4, 3.0]]))
	set.waves.append(_wave(3.62, [["runner", 26, 0.3, 0.0], ["brute", 6, 1.8, 4.0]]))
	set.waves.append(_wave(4.07, [["brute", 12, 1.3, 0.0], ["grunt", 26, 0.35, 2.0], ["runner", 20, 0.3, 9.0]]))
	return set


func _waves_03() -> TdWaveSet:
	var set: TdWaveSet = _base_waves(300)
	set.waves.append(_wave(0.58, [["grunt", 6, 1.2, 0.0, 0], ["grunt", 6, 1.2, 4.0, 1]]))
	set.waves.append(_wave(0.67, [["runner", 8, 0.8, 0.0, 1], ["grunt", 8, 1.0, 3.0, 0]]))
	set.waves.append(_wave(0.78, [["grunt", 10, 0.8, 0.0, 0], ["runner", 8, 0.6, 5.0, 1]]))
	set.waves.append(_wave(0.88, [["brute", 3, 3.0, 0.0, 1], ["runner", 10, 0.5, 4.0, 0]]))
	set.waves.append(_wave(0.99, [["grunt", 14, 0.6, 0.0, 0], ["grunt", 14, 0.6, 0.0, 1]]))
	set.waves.append(_wave(1.1, [["brute", 4, 2.5, 0.0, 0], ["runner", 12, 0.45, 3.0, 1]]))
	set.waves.append(_wave(1.25, [["runner", 14, 0.4, 0.0, 0], ["brute", 5, 2.0, 2.0, 1]]))
	set.waves.append(_wave(1.41, [["grunt", 20, 0.45, 0.0, 1], ["brute", 5, 2.2, 5.0, 0]]))
	set.waves.append(_wave(1.56, [["runner", 18, 0.35, 0.0, 0], ["runner", 18, 0.35, 6.0, 1]]))
	set.waves.append(_wave(1.77, [["brute", 8, 1.6, 0.0, 0], ["brute", 8, 1.6, 0.8, 1], ["grunt", 24, 0.35, 6.0, 0]]))
	return set
