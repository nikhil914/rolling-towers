class_name RtGame
extends RefCounted
## Rolling Towers rules: towers that slide along rails on top of the shared TD core.

var sim: TdSim
var config: RtTowerSet
var map: TdMapDef
var rails: Array[Curve2D] = []
var towers: Array[RailTower] = []


func _init(tower_set: RtTowerSet, wave_set: TdWaveSet, map_def: TdMapDef, seed_value: int = 1) -> void:
	config = tower_set
	map = map_def
	sim = TdSim.new(wave_set, map_def.paths, seed_value)
	for points: PackedVector2Array in map_def.rails:
		rails.append(TdMapDef.make_curve(points))
	_sync_positions()


func rail_length(rail: int) -> float:
	return rails[rail].get_baked_length()


func offsets_on_rail(rail: int, except: RailTower = null) -> PackedFloat32Array:
	var out: PackedFloat32Array = []
	for tower: RailTower in towers:
		if tower.rail == rail and tower != except:
			out.append(tower.offset)
	return out


## The nearest rail within max_distance of point, as [rail index, offset], or [] if none.
func nearest_rail(point: Vector2, max_distance: float) -> Array:
	var best: Array = []
	var best_dist: float = max_distance
	for i: int in rails.size():
		var off: float = RailRules.closest_offset(rails[i], point)
		var dist: float = rails[i].sample_baked(off).distance_to(point)
		if dist <= best_dist:
			best_dist = dist
			best = [i, off]
	return best


func can_place(def: TdTowerDef, rail: int, offset: float) -> bool:
	if def.cost > sim.gold:
		return false
	return RailRules.has_room(offset, offsets_on_rail(rail), config.min_spacing)


## Spots where def could be placed right now, as Vector2(rail, offset), one every
## min_spacing along each rail. Used for keyboard and screen reader placement.
func place_spots(def: TdTowerDef) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for rail: int in rails.size():
		var length: float = rail_length(rail)
		var count: int = maxi(1, int(length / config.min_spacing) + 1)
		var step: float = length / maxf(1.0, float(count - 1))
		for i: int in count:
			var off: float = step * i
			if can_place(def, rail, off):
				out.append(Vector2(rail, off))
	return out


## Moves the tower's goal along its rail by distance (negative goes back),
## kept on the rail. The tower then slides there at rail speed.
func nudge(tower: RailTower, distance: float) -> void:
	tower.target_offset = clampf(tower.target_offset + distance, 0.0, rail_length(tower.rail))


func buy(def: TdTowerDef, rail: int, offset: float) -> RailTower:
	if not can_place(def, rail, offset):
		return null
	sim.spend(def.cost)
	var tower: RailTower = RailTower.new(def, rail, offset, config.rail_speed, config.move_fire_mult)
	towers.append(tower)
	sim.add_tower(tower)
	_sync_positions()
	return tower


func upgrade(tower: RailTower) -> bool:
	return sim.upgrade(tower)


## Fits a faster rail motor. One per tower.
func buy_motor(tower: RailTower) -> bool:
	if tower.motor or not sim.spend(config.motor_cost):
		return false
	tower.motor = true
	tower.spent += config.motor_cost
	tower.rail_speed = config.rail_speed * config.motor_speed_mult
	return true


func sell(tower: RailTower) -> int:
	towers.erase(tower)
	return sim.sell(tower, config.sell_ratio)


## Finds the tower to drag for a touch: a tower within tower_radius first,
## otherwise the tower closest to the touch on a rail within rail_radius.
func grab(point: Vector2, tower_radius: float, rail_radius: float) -> RailTower:
	var best: RailTower = null
	var best_dist: float = tower_radius
	for tower: RailTower in towers:
		var dist: float = tower.position.distance_to(point)
		if dist <= best_dist:
			best_dist = dist
			best = tower
	if best != null:
		return best
	var hit: Array = nearest_rail(point, rail_radius)
	if hit.is_empty():
		return null
	var rail: int = hit[0]
	var off: float = hit[1]
	var closest_gap: float = INF
	for tower: RailTower in towers:
		if tower.rail == rail and absf(tower.offset - off) < closest_gap:
			closest_gap = absf(tower.offset - off)
			best = tower
	return best


## Points the tower at the spot on its rail closest to point.
func drag_to(tower: RailTower, point: Vector2) -> void:
	tower.dragged = true
	tower.target_offset = RailRules.closest_offset(rails[tower.rail], point)


func release(tower: RailTower) -> void:
	tower.dragged = false


func step(dt: float) -> void:
	for tower: RailTower in towers:
		var free: Vector2 = RailRules.free_range(tower.offset, offsets_on_rail(tower.rail, tower), config.min_spacing, rail_length(tower.rail))
		var next: float = RailRules.step_offset(tower.offset, tower.target_offset, tower.rail_speed, dt, free.x, free.y)
		tower.moving = not is_equal_approx(next, tower.offset)
		tower.offset = next
	_sync_positions()
	sim.step(dt)


func _sync_positions() -> void:
	for tower: RailTower in towers:
		tower.position = rails[tower.rail].sample_baked(tower.offset)
