class_name TdStars
extends RefCounted


## Stars for a finished, won run. limits holds the highest leak count for 3, 2 and 1 stars.
static func from_leaks(leaks: int, limits: PackedInt32Array) -> int:
	for i: int in limits.size():
		if leaks <= limits[i]:
			return 3 - i
	return 0
