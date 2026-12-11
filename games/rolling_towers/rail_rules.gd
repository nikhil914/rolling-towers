class_name RailRules
extends RefCounted


## Offset along the curve closest to point, clamped to the curve.
static func closest_offset(curve: Curve2D, point: Vector2) -> float:
	return clampf(curve.get_closest_offset(point), 0.0, curve.get_baked_length())


## Moves current toward target by at most speed * dt, staying inside [low, high].
static func step_offset(current: float, target: float, speed: float, dt: float, low: float, high: float) -> float:
	var goal: float = clampf(target, low, high)
	if low > high:
		return current
	return move_toward(current, goal, speed * dt)


## The free range for a tower at offset, given the other towers' offsets on the same rail.
static func free_range(offset: float, others: PackedFloat32Array, spacing: float, rail_length: float) -> Vector2:
	var low: float = 0.0
	var high: float = rail_length
	for other: float in others:
		if other <= offset:
			low = maxf(low, other + spacing)
		else:
			high = minf(high, other - spacing)
	return Vector2(minf(low, offset), maxf(high, offset))


## True if a new tower fits at offset without breaking spacing.
static func has_room(offset: float, others: PackedFloat32Array, spacing: float) -> bool:
	for other: float in others:
		if absf(other - offset) < spacing:
			return false
	return true
