extends SceneTree
## Rebuilds the Rolling Towers data files under res://games/rolling_towers/data/.
## Run: godot --headless --path . -s res://tools/make_rolling_towers_data.gd
## Hand edits in the editor are fine; rerunning this overwrites them.

const DIR: String = "res://games/rolling_towers/data/"
## Flipped maps mirror y around this value, so they keep the same top and
## bottom margins as the maps they come from.
const FLIP_AXIS: float = 1050.0
## Height of the playing field. Path ends past it stay off screen when flipped.
const MAP_HEIGHT: float = 900.0


func _init() -> void:
	_save(_towers(), "towers.tres")
	_save(_map_01(), "map_01.tres")
	_save(_waves_01(), "waves_01.tres")
	_save(_map_02(), "map_02.tres")
	_save(_waves_02(), "waves_02.tres")
	_save(_map_03(), "map_03.tres")
	_save(_waves_03(), "waves_03.tres")
	for map: TdMapDef in _new_maps():
		_save(map, RtLevelMaker.MAP_FILES[map.id] + ".tres")
	for id: String in RtLevelMaker.MAP_FILES:
		var file: String = RtLevelMaker.MAP_FILES[id]
		_save(_flipped(load(DIR + file + ".tres")), file + "_flip.tres")
	DirAccess.make_dir_recursive_absolute(DIR + "enemies")
	DirAccess.make_dir_recursive_absolute(DIR + "levels")
	for enemy: TdEnemyDef in _roster():
		_save(enemy, "enemies/%s.tres" % enemy.id)
	var maker: RtLevelMaker = RtLevelMaker.new(DIR)
	for n: int in maker.level_count():
		if not RtLevelMaker.ANCHORS.has(n):
			_save(maker.make_waves(n, maker.pressure(n)), "levels/rt_%03d.tres" % (n + 1))
	_save(maker.make_list(), "levels.tres")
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
	var lance: TdTowerDef = _tower("lance", "Lance", "4db6ac", 130, 48.0, 0.55, 430.0, TdTowerDef.Shot.HOMING, 1400.0)
	lance.tiers.append(_tier(110, 75.0, 0.6, 450.0, 0.0, 1.0, 0.0))
	lance.tiers.append(_tier(170, 115.0, 0.65, 480.0, 0.0, 1.0, 0.0))
	set.towers.append(lance)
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


## Every enemy later levels can use, in the order they first show up.
func _roster() -> Array[TdEnemyDef]:
	var out: Array[TdEnemyDef] = []
	out.append(_enemy("grunt", "8bc34a", 30.0, 110.0, 4, 20.0))
	out.append(_enemy("runner", "ffeb3b", 18.0, 180.0, 5, 15.0))
	out.append(_enemy("brute", "e57373", 160.0, 70.0, 15, 28.0))
	out.append(_enemy("swarm", "ffb74d", 9.0, 150.0, 1, 11.0))
	var shell: TdEnemyDef = _enemy("shell", "90a4ae", 70.0, 80.0, 10, 24.0)
	shell.armor = 8.0
	out.append(shell)
	var mender: TdEnemyDef = _enemy("mender", "f06292", 80.0, 95.0, 10, 22.0)
	mender.regen = 6.0
	out.append(mender)
	var splitter: TdEnemyDef = _enemy("splitter", "ba68c8", 60.0, 100.0, 6, 24.0)
	splitter.split_into = "swarm"
	splitter.split_count = 3
	out.append(splitter)
	var juggernaut: TdEnemyDef = _enemy("juggernaut", "795548", 900.0, 42.0, 60, 36.0)
	juggernaut.armor = 5.0
	out.append(juggernaut)
	return out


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


func _map(id: String, title: String, paths: Array, rails: Array) -> TdMapDef:
	var map: TdMapDef = TdMapDef.new()
	map.id = id
	map.display_name = title
	for points: Array in paths:
		map.paths.append(_points(points))
	for points: Array in rails:
		map.rails.append(_points(points))
	return map


func _points(flat: Array) -> PackedVector2Array:
	var out: PackedVector2Array = []
	for i: int in range(0, flat.size(), 2):
		out.append(Vector2(flat[i], flat[i + 1]))
	return out


## Maps added for the 100-level run. Points are x, y pairs on the 1920 x 900 mat.
func _new_maps() -> Array[TdMapDef]:
	var out: Array[TdMapDef] = []
	out.append(_map("hook", "The Hook",
		[[-60, 450, 700, 450, 700, 200, 1300, 200, 1300, 700, 1980, 700]],
		[[150, 600, 600, 600], [900, 330, 900, 580, 1150, 580], [1500, 300, 1500, 560]]))
	out.append(_map("switchback", "Switchback",
		[[-60, 200, 1600, 200, 1600, 480, 300, 480, 300, 760, 1980, 760]],
		[[200, 340, 1450, 340], [450, 620, 1450, 620], [1760, 300, 1760, 640]]))
	out.append(_map("fork", "The Fork",
		[[-60, 250, 900, 250, 900, 450, 1980, 450], [-60, 750, 900, 750, 900, 450, 1980, 450]],
		[[200, 450, 750, 450], [1050, 300, 1800, 300], [1050, 600, 1800, 600]]))
	out.append(_map("crossing", "Crossroads",
		[[-60, 220, 1200, 220, 1200, 960], [-60, 640, 1980, 640]],
		[[150, 430, 1050, 430], [1380, 300, 1380, 520], [300, 800, 1050, 800], [1350, 800, 1800, 800]]))
	out.append(_map("horseshoe", "Horseshoe",
		[[-60, 260, 1650, 260, 1650, 660, -60, 660]],
		[[250, 460, 1450, 460], [1800, 300, 1800, 620], [300, 820, 1400, 820]]))
	out.append(_map("lanes", "Three Lanes",
		[[-60, 200, 1980, 200], [-60, 450, 1980, 450], [-60, 700, 1980, 700]],
		[[200, 325, 1700, 325], [200, 575, 1700, 575]]))
	out.append(_map("zigzag", "Zigzag",
		[[-60, 800, 400, 800, 400, 250, 800, 250, 800, 800, 1200, 800, 1200, 250, 1600, 250, 1600, 560, 1980, 560]],
		[[250, 380, 250, 650], [600, 380, 600, 680], [1000, 380, 1000, 680], [1400, 380, 1400, 680]]))
	out.append(_map("split", "Split Valley",
		[[-60, 450, 500, 450, 500, 220, 1400, 220, 1400, 450, 1980, 450], [-60, 450, 500, 450, 500, 680, 1400, 680, 1400, 450, 1980, 450]],
		[[650, 450, 1250, 450], [150, 300, 400, 300], [1550, 300, 1800, 300], [650, 820, 1250, 820]]))
	return out


## The map mirrored top to bottom inside the band the board uses.
func _flipped(map: TdMapDef) -> TdMapDef:
	var out: TdMapDef = TdMapDef.new()
	out.id = map.id + "_flip"
	out.display_name = map.display_name
	for points: PackedVector2Array in map.paths:
		out.paths.append(_flip_points(points))
	for points: PackedVector2Array in map.rails:
		out.rails.append(_flip_points(points))
	return out


func _flip_points(points: PackedVector2Array) -> PackedVector2Array:
	var out: PackedVector2Array = []
	for p: Vector2 in points:
		var y: float = MAP_HEIGHT - p.y if p.y > MAP_HEIGHT else FLIP_AXIS - p.y
		out.append(Vector2(p.x, y))
	return out
