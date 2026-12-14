class_name FfGame
extends RefCounted
## Friendly Fire Defense rules: towers on build spots, straight shots that keep flying,
## and a base that stray shots and leaking enemies both damage.

signal base_damaged(hp: int)
signal tower_stunned(tower: FfTower)
signal wall_hit(wall: TdObstacle)

var sim: TdSim
var config: FfConfig
var map: TdMapDef
var base: TdObstacle
var base_hp: int = 0
var towers: Array[FfTower] = []
var walls: Array[TdObstacle] = []
var _path_curves: Array[Curve2D] = []


func _init(ff_config: FfConfig, wave_set: TdWaveSet, map_def: TdMapDef, seed_value: int = 1) -> void:
	config = ff_config
	map = map_def
	sim = TdSim.new(wave_set, map_def.paths, seed_value)
	_path_curves = sim.curves
	var end: PackedVector2Array = map_def.paths[0]
	base = TdObstacle.new(TdObstacle.Kind.BASE, end[end.size() - 1], config.base_radius)
	base_hp = config.base_hp
	sim.obstacles.append(base)
	sim.obstacle_hit.connect(_on_obstacle_hit)
	sim.enemy_leaked.connect(_on_leak)


func spot_taken(spot: int) -> bool:
	for tower: FfTower in towers:
		if tower.spot == spot:
			return true
	return false


func free_spots() -> PackedInt32Array:
	var out: PackedInt32Array = []
	for i: int in map.spots.size():
		if not spot_taken(i):
			out.append(i)
	return out


## The free spot nearest point within max_distance, or -1.
func nearest_free_spot(point: Vector2, max_distance: float) -> int:
	var best: int = -1
	var best_dist: float = max_distance
	for i: int in map.spots.size():
		var dist: float = map.spots[i].distance_to(point)
		if dist <= best_dist and not spot_taken(i):
			best_dist = dist
			best = i
	return best


func buy(def: TdTowerDef, spot: int) -> FfTower:
	if spot < 0 or spot >= map.spots.size() or spot_taken(spot) or not sim.spend(def.cost):
		return null
	var tower: FfTower = FfTower.new(def, spot, map.spots[spot], config.tower_radius)
	towers.append(tower)
	sim.add_tower(tower)
	sim.obstacles.append(tower.obstacle)
	return tower


func upgrade(tower: FfTower) -> bool:
	return sim.upgrade(tower)


func sell(tower: FfTower) -> int:
	towers.erase(tower)
	sim.obstacles.erase(tower.obstacle)
	return sim.sell(tower, config.sell_ratio)


func tower_at(point: Vector2, radius: float) -> FfTower:
	for tower: FfTower in towers:
		if tower.position.distance_to(point) <= radius:
			return tower
	return null


func can_place_wall(point: Vector2) -> bool:
	if sim.gold < config.wall_cost or not sim.bounds.has_point(point):
		return false
	for curve: Curve2D in _path_curves:
		if curve.get_closest_point(point).distance_to(point) < config.path_clearance:
			return false
	for obstacle: TdObstacle in sim.obstacles:
		if obstacle.alive and obstacle.position.distance_to(point) < obstacle.radius + config.wall_radius:
			return false
	for spot: Vector2 in map.spots:
		if spot.distance_to(point) < config.tower_radius + config.wall_radius:
			return false
	return true


func build_wall(point: Vector2) -> TdObstacle:
	if not can_place_wall(point):
		return null
	sim.spend(config.wall_cost)
	var wall: TdObstacle = TdObstacle.new(TdObstacle.Kind.WALL, point, config.wall_radius, config.wall_hp)
	walls.append(wall)
	sim.obstacles.append(wall)
	return wall


func step(dt: float) -> void:
	sim.step(dt)


## Lines showing where shots from a tower at origin would go after passing the path.
## Each entry has "from", "to" and "kind" (a TdObstacle.Kind, or -1 if nothing is hit).
func fire_preview(origin: Vector2, def: TdTowerDef, ignore: TdObstacle = null) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var reach: float = def.attack_range
	for curve: Curve2D in _path_curves:
		var length: float = curve.get_baked_length()
		var at: float = 0.0
		while at <= length:
			var aim: Vector2 = curve.sample_baked(at)
			at += config.preview_step
			if aim.distance_to(origin) > reach or aim.distance_to(origin) < 1.0:
				continue
			out.append(_cast(aim, (aim - origin).normalized(), ignore))
	return out


func _cast(from: Vector2, dir: Vector2, ignore: TdObstacle) -> Dictionary:
	var far: float = _distance_to_bounds(from, dir)
	var hit_kind: int = -1
	for obstacle: TdObstacle in sim.obstacles:
		if not obstacle.alive or obstacle == ignore:
			continue
		var t: float = _ray_circle(from, dir, obstacle.position, obstacle.radius)
		if t >= 0.0 and t < far:
			far = t
			hit_kind = obstacle.kind
	return {"from": from, "to": from + dir * far, "kind": hit_kind}


func _distance_to_bounds(from: Vector2, dir: Vector2) -> float:
	var b: Rect2 = sim.bounds
	var best: float = INF
	if dir.x > 0.0:
		best = minf(best, (b.end.x - from.x) / dir.x)
	elif dir.x < 0.0:
		best = minf(best, (b.position.x - from.x) / dir.x)
	if dir.y > 0.0:
		best = minf(best, (b.end.y - from.y) / dir.y)
	elif dir.y < 0.0:
		best = minf(best, (b.position.y - from.y) / dir.y)
	return maxf(best, 0.0)


## Distance along the ray to the circle, or -1 if it misses.
static func _ray_circle(from: Vector2, dir: Vector2, center: Vector2, radius: float) -> float:
	var to_center: Vector2 = center - from
	var along: float = to_center.dot(dir)
	if along < 0.0:
		return -1.0
	var closest_sq: float = to_center.length_squared() - along * along
	var r_sq: float = radius * radius
	if closest_sq > r_sq:
		return -1.0
	return maxf(along - sqrt(r_sq - closest_sq), 0.0)


func _on_obstacle_hit(obstacle: TdObstacle, _projectile: TdProjectile) -> void:
	match obstacle.kind:
		TdObstacle.Kind.BASE:
			_damage_base(config.stray_base_damage)
		TdObstacle.Kind.TOWER:
			obstacle.tower.stunned_left = config.stun_seconds
			tower_stunned.emit(obstacle.tower)
		TdObstacle.Kind.WALL:
			obstacle.hp -= 1
			if obstacle.hp <= 0:
				obstacle.alive = false
				walls.erase(obstacle)
				sim.obstacles.erase(obstacle)
			wall_hit.emit(obstacle)


func _on_leak(enemy: TdEnemy) -> void:
	_damage_base(enemy.def.base_damage)


func _damage_base(amount: int) -> void:
	base_hp = maxi(base_hp - amount, 0)
	base_damaged.emit(base_hp)
	if base_hp <= 0:
		sim.lose()
