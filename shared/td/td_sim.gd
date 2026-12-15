class_name TdSim
extends RefCounted
## Tower defence core: paths, waves, enemies, targeting, projectiles and gold.
## Advance it with step() at a fixed timestep. Views only read its state.

signal wave_started(index: int)
signal warning(path_index: int, seconds_left: float)
signal enemy_killed(enemy: TdEnemy)
signal enemy_leaked(enemy: TdEnemy)
signal projectile_fired(projectile: TdProjectile)
signal finished(won: bool)
signal obstacle_hit(obstacle: TdObstacle, projectile: TdProjectile)

enum State { PLAYING, WON, LOST }

const STEP: float = 1.0 / 60.0

var wave_set: TdWaveSet
var runner: TdWaveRunner
var curves: Array[Curve2D] = []
var path_lengths: PackedFloat32Array = []
var towers: Array[TdTower] = []
var enemies: Array[TdEnemy] = []
var projectiles: Array[TdProjectile] = []
var gold: int = 0
var leaks: int = 0
var kills: int = 0
var time: float = 0.0
var state: State = State.PLAYING
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
## Straight shots that leave this rectangle are removed.
var bounds: Rect2 = Rect2(-200, -200, 2320, 1300)
var obstacles: Array[TdObstacle] = []
## Straight shots that hit something other than an enemy.
var strays: int = 0

var _enemy_pool: Array[TdEnemy] = []
var _projectile_pool: Array[TdProjectile] = []
var _spawns: Array[TdWaveRunner.Spawn] = []
var _warnings: Array[TdWaveRunner.Warning] = []
## Enemies that died this step and split, spawned once the step's hits are done.
var _splits: Array[TdEnemy] = []


func _init(waves: TdWaveSet, paths: Array[PackedVector2Array], seed_value: int = 1) -> void:
	wave_set = waves
	rng.seed = seed_value
	for points: PackedVector2Array in paths:
		var curve: Curve2D = TdMapDef.make_curve(points)
		curves.append(curve)
		path_lengths.append(curve.get_baked_length())
	gold = waves.start_gold
	runner = TdWaveRunner.new(waves, time)


func is_over() -> bool:
	return state != State.PLAYING


func spend(amount: int) -> bool:
	if amount > gold:
		return false
	gold -= amount
	return true


## Buys the tower's next tier. Returns false at max level or when gold is short.
func upgrade(tower: TdTower) -> bool:
	if not tower.can_upgrade() or not spend(tower.next_upgrade_cost()):
		return false
	tower.apply_upgrade()
	return true


## Removes the tower and refunds a share of the gold put into it.
func sell(tower: TdTower, ratio: float) -> int:
	var refund: int = tower.sell_value(ratio)
	remove_tower(tower)
	gold += refund
	return refund


func add_tower(tower: TdTower) -> void:
	towers.append(tower)


func remove_tower(tower: TdTower) -> void:
	towers.erase(tower)


func lose() -> void:
	if is_over():
		return
	state = State.LOST
	finished.emit(false)


func start_next_wave() -> void:
	runner.start_now(time)


func step(dt: float) -> void:
	if is_over():
		return
	time += dt
	_spawns.clear()
	_warnings.clear()
	if runner.update(time, _spawns, _warnings):
		wave_started.emit(runner.wave_index)
	for w: TdWaveRunner.Warning in _warnings:
		warning.emit(w.path_index, maxf(w.spawn_at - time, 0.0))
	for s: TdWaveRunner.Spawn in _spawns:
		_spawn(s.enemy, s.path_index, s.hp_scale)
	_move_enemies(dt)
	if is_over():
		return
	_fire_towers(dt)
	_move_projectiles(dt)
	_spawn_splits()
	_collect_dead()
	if runner.all_spawned() and enemies.is_empty():
		runner.wave_cleared(time)
		if runner.finished:
			state = State.WON
			finished.emit(true)


func damage_enemy(enemy: TdEnemy, amount: float, slow_factor: float, slow_seconds: float) -> void:
	if not enemy.alive:
		return
	enemy.hp -= enemy.def.damage_after_armor(amount)
	enemy.flash = 0.1
	if slow_factor < 1.0 and slow_seconds > 0.0:
		enemy.slow_factor = minf(enemy.slow_factor, slow_factor)
		enemy.slow_left = maxf(enemy.slow_left, slow_seconds)
	if enemy.hp <= 0.0:
		enemy.alive = false
		gold += enemy.def.reward
		kills += 1
		if enemy.def.split_into != "":
			_splits.append(enemy)
		enemy_killed.emit(enemy)


func _spawn(def: TdEnemyDef, path_index: int, hp_scale: float) -> TdEnemy:
	var enemy: TdEnemy = _enemy_pool.pop_back() if not _enemy_pool.is_empty() else TdEnemy.new()
	enemy.reset(def, path_index, hp_scale)
	enemy.position = curves[path_index].sample_baked(0.0)
	enemies.append(enemy)
	return enemy


func _spawn_splits() -> void:
	for parent: TdEnemy in _splits:
		var child_def: TdEnemyDef = wave_set.find_enemy(parent.def.split_into)
		for i: int in parent.def.split_count:
			var child: TdEnemy = _spawn(child_def, parent.path_index, parent.hp_scale)
			child.offset = maxf(parent.offset - parent.def.split_gap * i, 0.0)
			child.position = curves[parent.path_index].sample_baked(child.offset)
	_splits.clear()


func _move_enemies(dt: float) -> void:
	for enemy: TdEnemy in enemies:
		if not enemy.alive:
			continue
		enemy.flash = maxf(enemy.flash - dt, 0.0)
		if enemy.def.regen > 0.0:
			enemy.hp = minf(enemy.hp + enemy.def.regen * enemy.hp_scale * dt, enemy.max_hp)
		if enemy.slow_left > 0.0:
			enemy.slow_left -= dt
			if enemy.slow_left <= 0.0:
				enemy.slow_factor = 1.0
		enemy.offset += enemy.def.speed * enemy.slow_factor * dt
		var length: float = path_lengths[enemy.path_index]
		if enemy.offset >= length:
			enemy.alive = false
			leaks += 1
			enemy_leaked.emit(enemy)
			if leaks >= wave_set.leak_limit:
				state = State.LOST
				finished.emit(false)
				return
			continue
		enemy.position = curves[enemy.path_index].sample_baked(enemy.offset)


func _fire_towers(dt: float) -> void:
	for tower: TdTower in towers:
		if tower.stunned_left > 0.0:
			tower.stunned_left -= dt
			continue
		tower.cooldown = maxf(tower.cooldown - dt, 0.0)
		if tower.cooldown > 0.0:
			continue
		var target: TdEnemy = TdTargeting.pick(tower.position, tower.attack_range(), enemies, path_lengths)
		if target == null:
			continue
		tower.cooldown = 1.0 / tower.current_fire_rate()
		fire(tower, target)


## Where a shot from origin at speed should aim to meet the enemy, assuming it keeps its pace.
func lead_point(origin: Vector2, enemy: TdEnemy, shot_speed: float) -> Vector2:
	var point: Vector2 = enemy.position
	var curve: Curve2D = curves[enemy.path_index]
	for i: int in 2:
		var t: float = origin.distance_to(point) / shot_speed
		var ahead: float = minf(enemy.offset + enemy.def.speed * enemy.slow_factor * t, path_lengths[enemy.path_index])
		point = curve.sample_baked(ahead)
	return point


func fire(tower: TdTower, target: TdEnemy) -> TdProjectile:
	var p: TdProjectile = _projectile_pool.pop_back() if not _projectile_pool.is_empty() else TdProjectile.new()
	var def: TdTowerDef = tower.def
	p.position = tower.position
	p.target = target
	p.target_point = target.position
	p.speed = def.projectile_speed
	p.damage = tower.damage()
	p.splash_radius = tower.splash_radius()
	p.slow_factor = tower.slow_factor()
	p.slow_seconds = tower.slow_seconds()
	p.homing = def.shot == TdTowerDef.Shot.HOMING
	p.linear = def.shot == TdTowerDef.Shot.LINEAR
	p.color = def.color
	p.owner = tower
	p.alive = true
	if p.linear:
		var aim: Vector2 = lead_point(tower.position, target, def.projectile_speed) - tower.position
		var spread: float = deg_to_rad(def.spread_degrees)
		aim = aim.rotated(rng.randf_range(-spread, spread))
		p.velocity = aim.normalized() * def.projectile_speed
	projectiles.append(p)
	projectile_fired.emit(p)
	return p


func _move_projectiles(dt: float) -> void:
	for p: TdProjectile in projectiles:
		if not p.alive:
			continue
		if p.linear:
			_move_linear(p, dt)
			continue
		if p.homing and p.target != null and p.target.alive:
			p.target_point = p.target.position
		var travel: float = p.speed * dt
		if p.position.distance_to(p.target_point) <= travel:
			p.position = p.target_point
			_impact(p)
		else:
			p.position = p.position.move_toward(p.target_point, travel)


func _move_linear(p: TdProjectile, dt: float) -> void:
	p.position += p.velocity * dt
	if not bounds.has_point(p.position):
		p.alive = false
		return
	for enemy: TdEnemy in enemies:
		if enemy.alive and enemy.position.distance_to(p.position) <= enemy.def.radius + p.radius:
			p.target = enemy
			_impact(p)
			return
	for obstacle: TdObstacle in obstacles:
		if not obstacle.alive or (obstacle.tower != null and obstacle.tower == p.owner):
			continue
		if obstacle.position.distance_to(p.position) <= obstacle.radius + p.radius:
			p.alive = false
			strays += 1
			obstacle_hit.emit(obstacle, p)
			return


func _impact(p: TdProjectile) -> void:
	p.alive = false
	if p.splash_radius > 0.0:
		var r_sq: float = p.splash_radius * p.splash_radius
		for enemy: TdEnemy in enemies:
			if enemy.alive and enemy.position.distance_squared_to(p.position) <= r_sq:
				damage_enemy(enemy, p.damage, p.slow_factor, p.slow_seconds)
	elif p.target != null and p.target.alive:
		damage_enemy(p.target, p.damage, p.slow_factor, p.slow_seconds)


func _collect_dead() -> void:
	for i: int in range(enemies.size() - 1, -1, -1):
		if not enemies[i].alive:
			_enemy_pool.append(enemies[i])
			enemies.remove_at(i)
	for i: int in range(projectiles.size() - 1, -1, -1):
		var p: TdProjectile = projectiles[i]
		if not p.alive:
			p.target = null
			p.owner = null
			_projectile_pool.append(p)
			projectiles.remove_at(i)
