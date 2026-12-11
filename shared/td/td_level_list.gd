class_name TdLevelList
extends Resource

@export var levels: Array[TdLevel] = []


## Sum of best stars per map id.
static func total_stars(map_stars: Dictionary) -> int:
	var total: int = 0
	for key: Variant in map_stars:
		total += int(map_stars[key])
	return total


func is_unlocked(index: int, map_stars: Dictionary) -> bool:
	return total_stars(map_stars) >= levels[index].stars_to_unlock
