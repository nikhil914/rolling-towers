class_name RtLevelList
extends Resource

const DEFAULT_PATH: String = "res://games/rolling_towers/data/levels.tres"

@export var levels: Array[RtLevel] = []


static func load_default() -> RtLevelList:
	return load(DEFAULT_PATH) as RtLevelList


## Sum of best stars per map id.
static func total_stars(map_stars: Dictionary) -> int:
	var total: int = 0
	for key: Variant in map_stars:
		total += int(map_stars[key])
	return total


func is_unlocked(index: int, map_stars: Dictionary) -> bool:
	return total_stars(map_stars) >= levels[index].stars_to_unlock
