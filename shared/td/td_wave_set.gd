class_name TdWaveSet
extends Resource

@export var enemies: Array[TdEnemyDef] = []
@export var waves: Array[TdWaveDef] = []
@export var start_gold: int = 150
@export var leak_limit: int = 20
@export var first_wave_delay: float = 10.0
@export var wave_break: float = 6.0
@export var telegraph_seconds: float = 2.5
## Highest leak count that still earns 3, 2 and 1 stars.
@export var star_leak_limits: PackedInt32Array = [2, 9, 19]
@export var coins_per_star: int = 20


func find_enemy(enemy_id: String) -> TdEnemyDef:
	for enemy: TdEnemyDef in enemies:
		if enemy.id == enemy_id:
			return enemy
	return null


## Checks that every group names a known enemy and sane numbers. Returns problems found.
func validate() -> PackedStringArray:
	var problems: PackedStringArray = []
	if waves.is_empty():
		problems.append("no waves")
	for w: int in waves.size():
		var wave: TdWaveDef = waves[w]
		if wave.groups.is_empty():
			problems.append("wave %d has no groups" % (w + 1))
		for group: TdWaveGroup in wave.groups:
			if find_enemy(group.enemy_id) == null:
				problems.append("wave %d: unknown enemy '%s'" % [w + 1, group.enemy_id])
			if group.count <= 0 or group.interval < 0.0 or group.delay < 0.0:
				problems.append("wave %d: bad group numbers" % (w + 1))
	for enemy: TdEnemyDef in enemies:
		if enemy.split_into != "" and (find_enemy(enemy.split_into) == null or enemy.split_count <= 0):
			problems.append("enemy '%s' splits into unknown enemy '%s'" % [enemy.id, enemy.split_into])
	return problems
