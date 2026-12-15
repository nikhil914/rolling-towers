class_name RtBot
extends RefCounted
## Plays a Rolling Towers level with no screen, to check levels can be won.
## A careful bot slides towers after the lead enemy; a casual one never moves them.

## Build order before the bot starts mixing in upgrades. Towers a level does
## not allow are skipped.
const ORDER: PackedStringArray = ["bolt", "bolt", "frost", "mortar", "lance", "bolt", "mortar", "lance", "frost", "bolt", "mortar", "lance"]
const LATE_ORDER: PackedStringArray = ["mortar", "lance", "bolt"]
## Sim steps between build decisions and between drag decisions.
const THINK_STEPS: int = 15
const DRAG_STEPS: int = 6
## Towers built before the bot spends on upgrades, and upgrades kept per tower after.
const OPENING_TOWERS: int = 4
const UPGRADES_PER_TOWER: float = 1.0
## How far past its range a tower will chase an enemy along its rail.
const CHASE_REACH: float = 1.3
## Path sample spacing for scoring build spots, and the reach that counts.
const SAMPLE_STEP: float = 25.0
const SPOT_REACH: float = 240.0

var game: RtGame
var level: TdLevel
var drags: bool
var shop: Dictionary = {}
var spots: Array[Vector3] = []
var built: int = 0
var upgrades: int = 0


func _init(tower_set: RtTowerSet, lvl: TdLevel, careful: bool, seed_value: int = 3) -> void:
	level = lvl
	drags = careful
	game = RtGame.new(tower_set, lvl.wave_set(), lvl.map, seed_value)
	for def: TdTowerDef in tower_set.towers:
		if lvl.allows_tower(def.id):
			shop[def.id] = def
	_score_spots()


## Plays to the end or the time limit. Returns the stars earned, 0 on a loss.
func run(max_seconds: float = 2400.0) -> int:
	var steps: int = 0
	var limit: int = int(max_seconds / TdSim.STEP)
	while not game.sim.is_over() and steps < limit:
		if steps % THINK_STEPS == 0:
			_think()
		if drags and steps % DRAG_STEPS == 0:
			_drag()
		game.step(TdSim.STEP)
		steps += 1
	if game.sim.state != TdSim.State.WON:
		return 0
	return TdStars.from_leaks(game.sim.leaks, game.sim.wave_set.star_leak_limits)


func _score_spots() -> void:
	var samples: PackedVector2Array = []
	for curve: Curve2D in game.sim.curves:
		var length: float = curve.get_baked_length()
		var d: float = 0.0
		while d < length:
			samples.append(curve.sample_baked(d))
			d += SAMPLE_STEP
	for rail: int in game.rails.size():
		var length: float = game.rail_length(rail)
		var count: int = maxi(1, int(length / game.config.min_spacing) + 1)
		var step: float = length / maxf(1.0, float(count - 1))
		for i: int in count:
			var at: Vector2 = game.rails[rail].sample_baked(step * i)
			var score: int = 0
			for s: Vector2 in samples:
				if s.distance_to(at) <= SPOT_REACH:
					score += 1
			spots.append(Vector3(rail, step * i, score))
	spots.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.z > b.z)


func _next_def() -> TdTowerDef:
	var order: PackedStringArray = ORDER
	var at: int = built
	var picks: PackedStringArray = []
	for id: String in order:
		if shop.has(id):
			picks.append(id)
	if at < picks.size():
		return shop[picks[at]]
	var late: PackedStringArray = []
	for id: String in LATE_ORDER:
		if shop.has(id):
			late.append(id)
	return shop[late[(at - picks.size()) % late.size()]]


func _think() -> void:
	var gold: int = game.sim.gold
	var want_tower: bool = built < OPENING_TOWERS or upgrades >= int(built * UPGRADES_PER_TOWER)
	if want_tower and _try_build():
		return
	var cheapest: RailTower = null
	for tower: RailTower in game.towers:
		if tower.can_upgrade() and (cheapest == null or tower.next_upgrade_cost() < cheapest.next_upgrade_cost()):
			cheapest = tower
	if cheapest != null and cheapest.next_upgrade_cost() <= gold:
		if game.upgrade(cheapest):
			upgrades += 1
		return
	if cheapest == null:
		_try_build()


func _try_build() -> bool:
	var def: TdTowerDef = _next_def()
	if def.cost > game.sim.gold:
		return false
	for spot: Vector3 in spots:
		if game.buy(def, int(spot.x), spot.y) != null:
			built += 1
			return true
	return false


func _drag() -> void:
	for tower: RailTower in game.towers:
		var best: TdEnemy = null
		var best_progress: float = -1.0
		var curve: Curve2D = game.rails[tower.rail]
		for e: TdEnemy in game.sim.enemies:
			if not e.alive:
				continue
			var progress: float = e.offset / game.sim.path_lengths[e.path_index]
			if progress <= best_progress:
				continue
			var near: Vector2 = curve.sample_baked(RailRules.closest_offset(curve, e.position))
			if near.distance_to(e.position) <= tower.attack_range() * CHASE_REACH:
				best = e
				best_progress = progress
		if best != null:
			game.drag_to(tower, best.position)
