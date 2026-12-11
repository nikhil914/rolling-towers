extends SceneTree
## Rebuilds the Rolling Towers data files under res://games/rolling_towers/data/.
## Run: godot --headless --path . -s res://tools/make_rolling_towers_data.gd
## Hand edits in the editor are fine; rerunning this overwrites them.

const DIR: String = "res://games/rolling_towers/data/"


func _init() -> void:
	_save(_towers(), "towers.tres")
	_save(_map_01(), "map_01.tres")
	_save(_waves_01(), "waves_01.tres")
	_save(_map_02(), "map_02.tres")
	_save(_waves_02(), "waves_02.tres")
	_save(_map_03(), "map_03.tres")
	_save(_waves_03(), "waves_03.tres")
	var list: RtLevelList = RtLevelList.new()
	var unlocks: Array[int] = [0, 2, 5]
	for i: int in 3:
		var level: RtLevel = RtLevel.new()
		level.map = load(DIR + "map_%02d.tres" % (i + 1))
		level.waves = load(DIR + "waves_%02d.tres" % (i + 1))
		level.stars_to_unlock = unlocks[i]
		list.levels.append(level)
	_save(list, "levels.tres")
	quit()


func _save(res: Resource, file: String) -> void:
	var err: Error = ResourceSaver.save(res, DIR + file)
	print(file, ": ", error_string(err))


func _tower(id: String, title: String, color: String, cost: int, damage: float, rate: float, reach: float, shot: TdTowerDef.Shot, speed: float) -> TdTowerDef:
	var t: TdTowerDef = TdTowerDef.new()
	t.id = id
	t.display_name = title
	t.color = Color(color)
	t.cost = cost
	t.damage = damage
	t.fire_rate = rate
	t.attack_range = reach
	t.shot = shot
	t.projectile_speed = speed
	return t


func _towers() -> RtTowerSet:
	var set: RtTowerSet = RtTowerSet.new()
	var bolt: TdTowerDef = _tower("bolt", "Bolt", "4fc3f7", 60, 7.0, 3.0, 250.0, TdTowerDef.Shot.HOMING, 900.0)
	bolt.tiers.append(_tier(70, 11.0, 3.4, 265.0, 0.0, 1.0, 0.0))
	bolt.tiers.append(_tier(120, 17.0, 4.0, 285.0, 0.0, 1.0, 0.0))
	set.towers.append(bolt)
	var mortar: TdTowerDef = _tower("mortar", "Mortar", "ff8a65", 110, 24.0, 0.6, 320.0, TdTowerDef.Shot.GROUND, 450.0)
	mortar.splash_radius = 90.0
	mortar.tiers.append(_tier(100, 38.0, 0.65, 330.0, 100.0, 1.0, 0.0))
	mortar.tiers.append(_tier(160, 60.0, 0.7, 350.0, 115.0, 1.0, 0.0))
	set.towers.append(mortar)
	var frost: TdTowerDef = _tower("frost", "Frost", "b39ddb", 80, 3.0, 1.2, 210.0, TdTowerDef.Shot.HOMING, 700.0)
	frost.slow_factor = 0.5
	frost.slow_seconds = 1.5
	frost.tiers.append(_tier(70, 5.0, 1.4, 225.0, 0.0, 0.4, 2.0))
	frost.tiers.append(_tier(110, 8.0, 1.6, 240.0, 0.0, 0.3, 2.5))
	set.towers.append(frost)
	return set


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


func _map_01() -> TdMapDef:
	var map: TdMapDef = TdMapDef.new()
	map.id = "meadow"
	map.display_name = "Meadow Bends"
	map.paths.append(PackedVector2Array([
		Vector2(-60, 250), Vector2(400, 250), Vector2(400, 740), Vector2(880, 740),
		Vector2(880, 300), Vector2(1360, 300), Vector2(1360, 740), Vector2(1980, 740),
	]))
	map.rails.append(PackedVector2Array([Vector2(200, 380), Vector2(200, 860)]))
	map.rails.append(PackedVector2Array([Vector2(640, 180), Vector2(640, 620)]))
	map.rails.append(PackedVector2Array([Vector2(1120, 470), Vector2(1120, 870), Vector2(1700, 870)]))
	return map


func _enemy(id: String, color: String, hp: float, speed: float, reward: int, radius: float) -> TdEnemyDef:
	var e: TdEnemyDef = TdEnemyDef.new()
	e.id = id
	e.color = Color(color)
	e.hp = hp
	e.speed = speed
	e.reward = reward
	e.radius = radius
	return e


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


func _base_waves() -> TdWaveSet:
	var set: TdWaveSet = TdWaveSet.new()
	set.enemies.append(_enemy("grunt", "8bc34a", 30.0, 110.0, 4, 20.0))
	set.enemies.append(_enemy("runner", "ffeb3b", 18.0, 180.0, 5, 15.0))
	set.enemies.append(_enemy("brute", "e57373", 160.0, 70.0, 15, 28.0))
	return set


func _waves_01() -> TdWaveSet:
	var set: TdWaveSet = _base_waves()
	set.start_gold = 200
	set.waves.append(_wave(1.0, [["grunt", 8, 1.2, 0.0]]))
	set.waves.append(_wave(1.15, [["grunt", 12, 1.0, 0.0]]))
	set.waves.append(_wave(1.3, [["grunt", 8, 1.0, 0.0], ["runner", 6, 0.8, 6.0]]))
	set.waves.append(_wave(1.45, [["runner", 12, 0.6, 0.0]]))
	set.waves.append(_wave(1.6, [["brute", 3, 3.0, 0.0], ["grunt", 10, 0.8, 2.0]]))
	set.waves.append(_wave(1.8, [["grunt", 14, 0.6, 0.0], ["runner", 8, 0.5, 8.0]]))
	set.waves.append(_wave(2.0, [["brute", 6, 2.0, 0.0], ["runner", 10, 0.5, 4.0]]))
	set.waves.append(_wave(2.3, [["grunt", 20, 0.45, 0.0], ["brute", 4, 2.5, 6.0]]))
	set.waves.append(_wave(2.6, [["runner", 20, 0.35, 0.0], ["brute", 6, 1.8, 3.0]]))
	set.waves.append(_wave(3.0, [["brute", 10, 1.5, 0.0], ["grunt", 20, 0.4, 2.0], ["runner", 16, 0.35, 10.0]]))
	return set


func _map_02() -> TdMapDef:
	var map: TdMapDef = TdMapDef.new()
	map.id = "twin_gates"
	map.display_name = "Twin Gates"
	map.paths.append(PackedVector2Array([
		Vector2(-60, 260), Vector2(700, 260), Vector2(700, 560), Vector2(1300, 560),
		Vector2(1300, 250), Vector2(1980, 250),
	]))
	map.paths.append(PackedVector2Array([
		Vector2(-60, 820), Vector2(500, 820), Vector2(500, 560), Vector2(1300, 560),
		Vector2(1300, 250), Vector2(1980, 250),
	]))
	map.rails.append(PackedVector2Array([Vector2(300, 380), Vector2(300, 700)]))
	map.rails.append(PackedVector2Array([Vector2(820, 420), Vector2(1180, 420)]))
	map.rails.append(PackedVector2Array([Vector2(1500, 380), Vector2(1500, 820), Vector2(1000, 820)]))
	return map


func _waves_02() -> TdWaveSet:
	var set: TdWaveSet = _base_waves()
	set.start_gold = 280
	set.waves.append(_wave(1.0, [["grunt", 6, 1.2, 0.0, 0], ["grunt", 6, 1.2, 4.0, 1]]))
	set.waves.append(_wave(1.2, [["runner", 8, 0.8, 0.0, 1], ["grunt", 8, 1.0, 3.0, 0]]))
	set.waves.append(_wave(1.35, [["grunt", 10, 0.8, 0.0, 0], ["runner", 8, 0.6, 5.0, 1]]))
	set.waves.append(_wave(1.5, [["brute", 3, 3.0, 0.0, 1], ["runner", 10, 0.5, 4.0, 0]]))
	set.waves.append(_wave(1.7, [["grunt", 14, 0.6, 0.0, 0], ["grunt", 14, 0.6, 0.0, 1]]))
	set.waves.append(_wave(1.9, [["brute", 4, 2.5, 0.0, 0], ["runner", 12, 0.45, 3.0, 1]]))
	set.waves.append(_wave(2.1, [["runner", 14, 0.4, 0.0, 0], ["brute", 5, 2.0, 2.0, 1]]))
	set.waves.append(_wave(2.4, [["grunt", 20, 0.45, 0.0, 1], ["brute", 5, 2.2, 5.0, 0]]))
	set.waves.append(_wave(2.7, [["runner", 18, 0.35, 0.0, 0], ["runner", 18, 0.35, 6.0, 1]]))
	set.waves.append(_wave(3.1, [["brute", 8, 1.6, 0.0, 0], ["brute", 8, 1.6, 0.8, 1], ["grunt", 24, 0.35, 6.0, 0]]))
	return set


func _map_03() -> TdMapDef:
	var map: TdMapDef = TdMapDef.new()
	map.id = "coil"
	map.display_name = "The Coil"
	map.paths.append(PackedVector2Array([
		Vector2(-60, 200), Vector2(1700, 200), Vector2(1700, 820), Vector2(300, 820),
		Vector2(300, 420), Vector2(1400, 420), Vector2(1400, 640), Vector2(700, 640),
	]))
	map.rails.append(PackedVector2Array([Vector2(500, 310), Vector2(1500, 310)]))
	map.rails.append(PackedVector2Array([Vector2(1550, 300), Vector2(1550, 740)]))
	map.rails.append(PackedVector2Array([Vector2(450, 730), Vector2(1250, 730)]))
	return map


func _waves_03() -> TdWaveSet:
	var set: TdWaveSet = _base_waves()
	set.start_gold = 220
	set.waves.append(_wave(1.92, [["grunt", 12, 0.9, 0.0]]))
	set.waves.append(_wave(2.24, [["runner", 14, 0.6, 0.0]]))
	set.waves.append(_wave(2.56, [["brute", 4, 2.5, 0.0], ["grunt", 12, 0.7, 3.0]]))
	set.waves.append(_wave(2.88, [["runner", 18, 0.4, 0.0], ["grunt", 10, 0.6, 6.0]]))
	set.waves.append(_wave(3.2, [["brute", 7, 2.0, 0.0], ["runner", 12, 0.45, 5.0]]))
	set.waves.append(_wave(3.68, [["grunt", 26, 0.35, 0.0], ["brute", 5, 2.0, 4.0]]))
	set.waves.append(_wave(4.16, [["runner", 24, 0.3, 0.0], ["brute", 6, 1.8, 2.0]]))
	set.waves.append(_wave(4.8, [["brute", 10, 1.5, 0.0], ["grunt", 20, 0.4, 3.0]]))
	set.waves.append(_wave(5.44, [["runner", 30, 0.25, 0.0], ["brute", 8, 1.5, 4.0]]))
	set.waves.append(_wave(6.24, [["brute", 14, 1.2, 0.0], ["grunt", 30, 0.3, 2.0], ["runner", 24, 0.3, 8.0]]))
	return set
