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

var _enemy_pool: Array[TdEnemy] = []
var _projectile_pool: Array[TdProjectile] = []
var _spawns: Array[TdWaveRunner.Spawn] = []
var _warnings: Array[TdWaveRunner.Warning] = []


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
	_collect_dead()
	if runner.all_spawned() and enemies.is_empty():
		runner.wave_cleared(time)
		if runner.finished:
			state = State.WON
			finished.emit(true)


func damage_enemy(enemy: TdEnemy, amount: float, slow_factor: float, slow_seconds: float) -> void:
	if not enemy.alive:
		return
	enemy.hp -= amount
	enemy.flash = 0.1
	if slow_factor < 1.0 and slow_seconds > 0.0:
		enemy.slow_factor = minf(enemy.slow_factor, slow_factor)
		enemy.slow_left = maxf(enemy.slow_left, slow_seconds)
	if enemy.hp <= 0.0:
		enemy.alive = false
		gold += enemy.def.reward
		kills += 1
		enemy_killed.emit(enemy)


func _spawn(def: TdEnemyDef, path_index: int, hp_scale: float) -> TdEnemy:
	var enemy: TdEnemy = _enemy_pool.pop_back() if not _enemy_pool.is_empty() else TdEnemy.new()
	enemy.reset(def, path_index, hp_scale)
	enemy.position = curves[path_index].sample_baked(0.0)
	enemies.append(enemy)
	return enemy


func _move_enemies(dt: float) -> void:
	for enemy: TdEnemy in enemies:
		if not enemy.alive:
			continue
		enemy.flash = maxf(enemy.flash - dt, 0.0)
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
		_fire(tower, target)


func _fire(tower: TdTower, target: TdEnemy) -> void:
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
	p.color = def.color
	p.owner = tower
	p.alive = true
	projectiles.append(p)
	projectile_fired.emit(p)


func _move_projectiles(dt: float) -> void:
	for p: TdProjectile in projectiles:
		if not p.alive:
			continue
		if p.homing and p.target != null and p.target.alive:
			p.target_point = p.target.position
		var travel: float = p.speed * dt
		if p.position.distance_to(p.target_point) <= travel:
			p.position = p.target_point
			_impact(p)
		else:
			p.position = p.position.move_toward(p.target_point, travel)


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
