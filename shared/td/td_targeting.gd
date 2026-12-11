class_name TdTargeting
extends RefCounted


## The enemy in range that is furthest along its path, or null.
static func pick(from: Vector2, attack_range: float, enemies: Array[TdEnemy], path_lengths: PackedFloat32Array) -> TdEnemy:
	var best: TdEnemy = null
	var best_left: float = INF
	var range_sq: float = attack_range * attack_range
	for enemy: TdEnemy in enemies:
		if not enemy.alive:
			continue
		if from.distance_squared_to(enemy.position) > range_sq:
			continue
		var left: float = path_lengths[enemy.path_index] - enemy.offset
		if left < best_left:
			best_left = left
			best = enemy
	return best
