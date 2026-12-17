class_name RtLevelMaker
extends RefCounted
## Builds the 100 Rolling Towers levels: which map, towers and enemies each
## uses, and its waves. Used by tools/make_rolling_towers_data.gd.

## Levels per chapter and the chapters' names on the level map.
const CHAPTER_SIZE: int = 10
const CHAPTER_NAMES: PackedStringArray = [
	"First Rails", "Two Gates", "Iron Shells", "Menders", "Splitters",
	"Heavy Steps", "Lean Times", "Rush Hour", "Three Lanes", "Grand Line",
]
## Maps each chapter cycles through. A map's second turn in a chapter is the
## flipped version, so no layout repeats inside a chapter.
const CHAPTER_MAPS: Array = [
	["hook", "meadow", "switchback"],
	["fork", "split", "twin_gates", "coil"],
	["crossing", "horseshoe", "switchback"],
	["zigzag", "hook", "fork"],
	["split", "coil", "crossing"],
	["horseshoe", "zigzag", "twin_gates"],
	["meadow", "crossing", "split"],
	["switchback", "fork", "zigzag"],
	["lanes", "crossing", "split"],
	["coil", "lanes", "zigzag", "twin_gates"],
]
## Map files by map id. The first three are the original maps.
const MAP_FILES: Dictionary = {
	"meadow": "map_01", "twin_gates": "map_02", "coil": "map_03",
	"hook": "map_04", "switchback": "map_05", "fork": "map_06", "crossing": "map_07",
	"horseshoe": "map_08", "lanes": "map_09", "zigzag": "map_10", "split": "map_11",
}
## Hand-tuned levels kept from the first release, by level index. Their ids
## are the old map ids, so stars saved before levels had ids still count.
const ANCHORS: Dictionary = {5: "01", 11: "02", 19: "03"}
const ANCHOR_IDS: Dictionary = {5: "meadow", 11: "twin_gates", 19: "coil"}
## Level index where each tower and enemy first shows up.
const TOWER_FROM: Dictionary = {"bolt": 0, "frost": 2, "mortar": 4, "lance": 20}
const ENEMY_FROM: Dictionary = {
	"grunt": 0, "runner": 1, "brute": 3, "swarm": 13,
	"shell": 20, "mender": 30, "splitter": 40, "juggernaut": 50,
}
## Text shown on a level's card and before its first wave.
const NOTES: Dictionary = {
	1: "New enemy: Runners are fast but fragile.",
	2: "New tower: Frost slows everything it hits.",
	3: "New enemy: Brutes are slow and tough.",
	4: "New tower: Mortar splashes whole groups.",
	10: "Two entrances. The arrows show where the next group comes in.",
	13: "New enemy: Swarms come in big packs. Mortar splash clears them.",
	20: "New enemy: Shells shrug off weak hits. New tower: Lance hits hard from far away.",
	30: "New enemy: Menders heal over time. Focus fire on them.",
	40: "New enemy: Splitters burst into a swarm when they fall.",
	50: "Boss: a Juggernaut walks in at the end. Have your best towers ready.",
	60: "Less gold to start. Every tower has to count.",
	70: "Short breaks between waves. Build fast.",
	80: "Three lanes. Spread your towers out.",
	99: "The last map. Everything at once.",
}
## Total stars needed to open the first level of each chapter after the first.
const CHAPTER_GATE_STARS: int = 18

## How hard a level is, as a share of the hardest version a player who never
## slides towers can still win: rising per chapter and through each chapter,
## with a harder finale. The last levels sit right at that limit.
const SHARE_START: float = 0.4
const SHARE_PER_CHAPTER: float = 0.05
const SHARE_CHAPTER_RAMP: float = 0.1
const SHARE_FINALE: float = 0.05
## Enemy hit point scale at which the casual bot (no sliding) just loses each
## level, 0 for the hand-tuned levels.
## Rebuild with tools/rt_calibrate.gd after changing maps, enemies, towers or waves.
const BOT_CAPACITY: PackedFloat32Array = [
	0.730, 0.907, 1.281, 0.820, 0.730, 0.0, 0.572, 0.856, 1.158, 0.796,
	1.078, 0.0, 1.501, 1.685, 1.192, 1.319, 1.837, 2.091, 0.894, 0.0,
	0.660, 1.175, 0.820, 0.720, 1.126, 0.532, 0.690, 0.720, 1.062, 0.632,
	0.690, 0.564, 0.690, 0.933, 0.597, 0.844, 0.785, 0.548, 0.752, 0.933,
	0.796, 1.175, 0.820, 0.961, 1.568, 0.741, 0.774, 1.227, 0.680, 0.730,
	1.300, 1.263, 0.920, 0.989, 1.126, 0.961, 0.856, 1.032, 1.062, 0.763,
	0.632, 1.003, 0.690, 0.844, 0.820, 0.720, 0.856, 0.730, 0.597, 0.763,
	0.989, 0.774, 1.109, 0.856, 0.730, 0.808, 1.126, 0.730, 1.094, 1.003,
	0.660, 0.752, 0.868, 0.623, 0.774, 0.989, 0.660, 0.947, 0.820, 0.796,
	1.319, 0.774, 0.752, 1.032, 1.245, 0.632, 1.094, 1.094, 1.281, 0.774,
]
## How much harder the last wave is than the first.
const WAVE_HP_GROWTH: float = 2.0
const WAVE_COUNT_GROWTH: float = 1.0
## Wave counts for the levels of chapter 1, then per chapter after it.
const FIRST_CHAPTER_WAVES: PackedInt32Array = [5, 5, 6, 6, 7, 10, 7, 8, 8, 10]
const CHAPTER_WAVES: PackedInt32Array = [0, 10, 11, 11, 12, 12, 12, 12, 13, 14]
const FINALE_EXTRA_WAVES: int = 1
const START_GOLD: int = 200
const START_GOLD_PER_PATH: int = 60
## Chapter 7 starts every level with less gold.
const LEAN_CHAPTER: int = 6
const LEAN_GOLD_SCALE: float = 0.75
## Chapter 8 has short breaks between waves.
const RUSH_CHAPTER: int = 7
const RUSH_WAVE_BREAK: float = 3.0
const FIRST_WAVE_DELAY: float = 12.0
## Seconds between groups of one wave.
const GROUP_GAP: float = 5.0
## Per enemy: base group size, spawn interval at the first and last wave, and
## how strongly it is preferred when picking a group.
const GROUP_SHAPE: Dictionary = {
	"grunt": [9, 1.0, 0.45, 1.0],
	"runner": [8, 0.8, 0.35, 1.0],
	"brute": [3, 2.6, 1.6, 0.8],
	"swarm": [16, 0.32, 0.16, 0.8],
	"shell": [4, 2.0, 1.2, 0.9],
	"mender": [4, 1.8, 1.0, 0.9],
	"splitter": [4, 1.8, 1.1, 0.9],
}
## Enemies too heavy to open the first wave.
const HEAVY: PackedStringArray = ["brute", "shell", "juggernaut"]
## Pick weight bonus for the enemy a chapter introduces.
const NEW_ENEMY_WEIGHT: float = 3.0
## Juggernauts in the last wave of a level, by chapter position (finale gets more).
const BOSS_COUNT: int = 1
const BOSS_FINALE_COUNT: int = 2
const BOSS_FROM_POSITION: int = 4
const BOSS_INTERVAL: float = 5.0



var dir: String
var _roster: Array[TdEnemyDef] = []


func _init(data_dir: String) -> void:
	dir = data_dir
	for id: String in ENEMY_FROM:
		_roster.append(load(dir + "enemies/%s.tres" % id))


func level_count() -> int:
	return CHAPTER_SIZE * CHAPTER_NAMES.size()


func make_list() -> TdLevelList:
	var list: TdLevelList = TdLevelList.new()
	list.chapter_size = CHAPTER_SIZE
	list.chapter_names = CHAPTER_NAMES
	list.sequential = true
	for n: int in level_count():
		list.levels.append(make_level(n))
	return list


## Level n without its waves loaded: they stay in their own file.
func make_level(n: int) -> TdLevel:
	var level: TdLevel = TdLevel.new()
	if ANCHORS.has(n):
		level.id = ANCHOR_IDS[n]
		level.map = load(dir + "map_%s.tres" % ANCHORS[n])
		level.waves_path = dir + "waves_%s.tres" % ANCHORS[n]
	else:
		level.id = "rt_%03d" % (n + 1)
		level.map = map_for(n)
		level.waves_path = dir + "levels/%s.tres" % level.id
	level.note = NOTES.get(n, "")
	for tower: String in TOWER_FROM:
		if n >= TOWER_FROM[tower]:
			level.towers.append(tower)
	if n % CHAPTER_SIZE == 0:
		level.stars_to_unlock = (n / CHAPTER_SIZE) * CHAPTER_GATE_STARS
	return level


func map_for(n: int) -> TdMapDef:
	var maps: Array = CHAPTER_MAPS[n / CHAPTER_SIZE]
	var p: int = n % CHAPTER_SIZE
	var file: String = MAP_FILES[maps[p % maps.size()]]
	if (p / maps.size()) % 2 == 1:
		file += "_flip"
	return load(dir + file + ".tres")


## Enemy hit point scale for level n: a share of what the casual bot can just
## beat there, rising through the run and through each chapter.
func pressure(n: int) -> float:
	return BOT_CAPACITY[n] * target_share(n)


func target_share(n: int) -> float:
	var p: int = n % CHAPTER_SIZE
	var value: float = SHARE_START + SHARE_PER_CHAPTER * (n / CHAPTER_SIZE) + SHARE_CHAPTER_RAMP * p / float(CHAPTER_SIZE - 1)
	if p == CHAPTER_SIZE - 1:
		value += SHARE_FINALE
	return value


func wave_count(n: int) -> int:
	var chapter: int = n / CHAPTER_SIZE
	var p: int = n % CHAPTER_SIZE
	if chapter == 0:
		return FIRST_CHAPTER_WAVES[p]
	return CHAPTER_WAVES[chapter] + (FINALE_EXTRA_WAVES if p == CHAPTER_SIZE - 1 else 0)


func make_waves(n: int, level_pressure: float) -> TdWaveSet:
	var map: TdMapDef = map_for(n)
	var chapter: int = n / CHAPTER_SIZE
	var p: int = n % CHAPTER_SIZE
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 7919 * (n + 1)
	var set: TdWaveSet = TdWaveSet.new()
	var newest: String = ""
	var pool: Array[String] = []
	for enemy: TdEnemyDef in _roster:
		if n >= ENEMY_FROM[enemy.id]:
			set.enemies.append(enemy)
			if GROUP_SHAPE.has(enemy.id):
				pool.append(enemy.id)
			if ENEMY_FROM[enemy.id] >= chapter * CHAPTER_SIZE:
				newest = enemy.id
	var paths: int = map.paths.size()
	set.start_gold = START_GOLD + START_GOLD_PER_PATH * (paths - 1)
	if chapter == LEAN_CHAPTER:
		set.start_gold = int(set.start_gold * LEAN_GOLD_SCALE)
	if chapter == RUSH_CHAPTER:
		set.wave_break = RUSH_WAVE_BREAK
	set.first_wave_delay = FIRST_WAVE_DELAY
	var count: int = wave_count(n)
	for w: int in count:
		var t: float = w / float(maxi(count - 1, 1))
		var wave: TdWaveDef = TdWaveDef.new()
		wave.hp_scale = snappedf(level_pressure * (1.0 + WAVE_HP_GROWTH * t), 0.01)
		var groups: int = mini(1 + int(t * 2.0 + 0.34), 3)
		if paths > 1 and w > 0:
			groups = maxi(groups, paths)
		for g: int in groups:
			var id: String = _pick(rng, pool, newest, w == 0)
			var shape: Array = GROUP_SHAPE[id]
			var group: TdWaveGroup = TdWaveGroup.new()
			group.enemy_id = id
			group.count = maxi(1, roundi(float(shape[0]) * (1.0 + WAVE_COUNT_GROWTH * t)))
			group.interval = snappedf(lerpf(shape[1], shape[2], t), 0.01)
			group.delay = GROUP_GAP * g
			group.path_index = (g + w) % paths
			wave.groups.append(group)
		if n >= ENEMY_FROM["juggernaut"] and w == count - 1 and p >= BOSS_FROM_POSITION:
			var boss: TdWaveGroup = TdWaveGroup.new()
			boss.enemy_id = "juggernaut"
			boss.count = BOSS_FINALE_COUNT if p == CHAPTER_SIZE - 1 else BOSS_COUNT
			boss.interval = BOSS_INTERVAL
			boss.delay = GROUP_GAP * groups
			boss.path_index = w % paths
			wave.groups.append(boss)
		set.waves.append(wave)
	return set


func _pick(rng: RandomNumberGenerator, pool: Array[String], newest: String, opening: bool) -> String:
	var total: float = 0.0
	var weights: PackedFloat32Array = []
	for id: String in pool:
		var weight: float = float(GROUP_SHAPE[id][3])
		if id == newest:
			weight *= NEW_ENEMY_WEIGHT
		if opening and HEAVY.has(id):
			weight = 0.0
		weights.append(weight)
		total += weight
	var roll: float = rng.randf() * total
	for i: int in pool.size():
		roll -= weights[i]
		if roll <= 0.0 and weights[i] > 0.0:
			return pool[i]
	return pool[0]
