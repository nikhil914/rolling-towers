class_name TdWaveRunner
extends RefCounted
## Turns a TdWaveSet into timed spawns and early warnings.

class Spawn:
	var time: float
	var enemy: TdEnemyDef
	var path_index: int
	var hp_scale: float

	func _init(at: float, enemy_def: TdEnemyDef, path: int, scale: float) -> void:
		time = at
		enemy = enemy_def
		path_index = path
		hp_scale = scale


class Warning:
	var show_at: float
	var spawn_at: float
	var path_index: int

	func _init(show: float, spawn: float, path: int) -> void:
		show_at = show
		spawn_at = spawn
		path_index = path


var wave_set: TdWaveSet
## Index of the wave that is scheduled or running.
var wave_index: int = 0
var wave_start: float = 0.0
var started: bool = false
var finished: bool = false
var _spawns: Array[Spawn] = []
var _warnings: Array[Warning] = []


func _init(waves: TdWaveSet, now: float = 0.0) -> void:
	wave_set = waves
	_schedule(0, now + waves.first_wave_delay)


func wave_count() -> int:
	return wave_set.waves.size()


func seconds_to_next_wave(now: float) -> float:
	if started or finished:
		return 0.0
	return maxf(wave_start - now, 0.0)


func all_spawned() -> bool:
	return started and _spawns.is_empty()


## Starts the scheduled wave at once. Does nothing while a wave is running.
func start_now(now: float) -> void:
	if started or finished:
		return
	_schedule(wave_index, now)


## Call once the running wave has fully spawned and no enemy is left.
func wave_cleared(now: float) -> void:
	if wave_index + 1 >= wave_count():
		finished = true
		started = false
		return
	_schedule(wave_index + 1, now + wave_set.wave_break)


## Advances to now. Returns spawns due, warnings due, and whether the wave began.
func update(now: float, out_spawns: Array[Spawn], out_warnings: Array[Warning]) -> bool:
	var began: bool = false
	if not started and not finished and now >= wave_start:
		started = true
		began = true
	while not _warnings.is_empty() and _warnings[0].show_at <= now:
		out_warnings.append(_warnings.pop_front())
	if started:
		while not _spawns.is_empty() and _spawns[0].time <= now:
			out_spawns.append(_spawns.pop_front())
	return began


func _schedule(index: int, start: float) -> void:
	wave_index = index
	wave_start = start
	started = false
	_spawns.clear()
	_warnings.clear()
	var wave: TdWaveDef = wave_set.waves[index]
	for group: TdWaveGroup in wave.groups:
		var enemy: TdEnemyDef = wave_set.find_enemy(group.enemy_id)
		var first: float = start + group.delay
		_warnings.append(Warning.new(first - wave_set.telegraph_seconds, first, group.path_index))
		for i: int in group.count:
			_spawns.append(Spawn.new(first + group.interval * i, enemy, group.path_index, wave.hp_scale))
	_spawns.sort_custom(func(a: Spawn, b: Spawn) -> bool: return a.time < b.time)
	_warnings.sort_custom(func(a: Warning, b: Warning) -> bool: return a.show_at < b.show_at)
