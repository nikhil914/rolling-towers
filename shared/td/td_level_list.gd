class_name TdLevelList
extends Resource

@export var levels: Array[TdLevel] = []
## Levels per chapter on the level map. 0 keeps every level on one page.
@export var chapter_size: int = 0
@export var chapter_names: PackedStringArray = []
## When true a level also needs the level before it cleared.
@export var sequential: bool = false


## Sum of best stars per level key.
static func total_stars(map_stars: Dictionary) -> int:
	var total: int = 0
	for key: Variant in map_stars:
		total += int(map_stars[key])
	return total


func stars_for(map_stars: Dictionary, index: int) -> int:
	return int(map_stars.get(levels[index].key(), 0))


func is_unlocked(index: int, map_stars: Dictionary) -> bool:
	if total_stars(map_stars) < levels[index].stars_to_unlock:
		return false
	return not needs_previous(index, map_stars)


## True when the level waits for the level before it to be cleared.
func needs_previous(index: int, map_stars: Dictionary) -> bool:
	return sequential and index > 0 and stars_for(map_stars, index - 1) == 0


func chapter_count() -> int:
	if chapter_size <= 0:
		return 1
	return ceili(levels.size() / float(chapter_size))


func chapter_of(index: int) -> int:
	return 0 if chapter_size <= 0 else index / chapter_size


## First level index of the chapter and one past its last.
func chapter_range(chapter: int) -> Vector2i:
	if chapter_size <= 0:
		return Vector2i(0, levels.size())
	return Vector2i(chapter * chapter_size, mini((chapter + 1) * chapter_size, levels.size()))


func chapter_name(chapter: int) -> String:
	return chapter_names[chapter] if chapter < chapter_names.size() else ""


## Stars earned and possible in one chapter.
func chapter_stars(chapter: int, map_stars: Dictionary) -> Vector2i:
	var span: Vector2i = chapter_range(chapter)
	var earned: int = 0
	for i: int in range(span.x, span.y):
		earned += stars_for(map_stars, i)
	return Vector2i(earned, (span.y - span.x) * LevelProgress.MAX_STARS)
