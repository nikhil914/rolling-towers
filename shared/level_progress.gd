class_name LevelProgress
extends RefCounted
## Map states for a level list: which maps are locked, done and the current one.

enum State { LOCKED, OPEN, CURRENT, DONE }

const MAX_STARS: int = 3


## The map the player should play next: the first unlocked map with no stars,
## else the first unlocked map without full stars, else the last unlocked map.
static func current_index(list: TdLevelList, map_stars: Dictionary) -> int:
	var not_full: int = -1
	var last_open: int = 0
	for i: int in list.levels.size():
		if not list.is_unlocked(i, map_stars):
			continue
		last_open = i
		var stars: int = stars_for(list, map_stars, i)
		if stars == 0:
			return i
		if stars < MAX_STARS and not_full == -1:
			not_full = i
	return not_full if not_full != -1 else last_open


static func stars_for(list: TdLevelList, map_stars: Dictionary, index: int) -> int:
	return int(map_stars.get(list.levels[index].map.id, 0))


static func states(list: TdLevelList, map_stars: Dictionary) -> Array[State]:
	var out: Array[State] = []
	var current: int = current_index(list, map_stars)
	for i: int in list.levels.size():
		if not list.is_unlocked(i, map_stars):
			out.append(State.LOCKED)
		elif i == current:
			out.append(State.CURRENT)
		elif stars_for(list, map_stars, i) > 0:
			out.append(State.DONE)
		else:
			out.append(State.OPEN)
	return out


## Stars still missing before a locked map opens. 0 when it is open.
static func stars_missing(list: TdLevelList, map_stars: Dictionary, index: int) -> int:
	return maxi(list.levels[index].stars_to_unlock - TdLevelList.total_stars(map_stars), 0)
