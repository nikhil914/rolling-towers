extends GutTest

const ANCHORS: Dictionary = {5: "meadow", 11: "twin_gates", 19: "coil"}
## Closest a rail may come to an enemy path. The coil map sits right on it.
const RAIL_CLEARANCE: float = 80.0
## Playing field, and the strip at its top that the top bar covers.
const MAP_RECT: Rect2 = Rect2(0, 0, 1920, 900)
const TOP_BAR: float = 180.0

var list: TdLevelList = load("res://games/rolling_towers/data/levels.tres") as TdLevelList
var towers: RtTowerSet = load("res://games/rolling_towers/data/towers.tres") as RtTowerSet


func _all_stars(count: int, stars: int) -> Dictionary:
	var out: Dictionary = {}
	for i: int in count:
		out[list.levels[i].key()] = stars
	return out


func test_one_hundred_levels_in_ten_chapters() -> void:
	assert_eq(list.levels.size(), 100)
	assert_eq(list.chapter_size, 10)
	assert_eq(list.chapter_count(), 10)
	for c: int in list.chapter_count():
		assert_ne(list.chapter_name(c), "", "chapter %d" % (c + 1))


func test_every_level_has_valid_waves() -> void:
	for i: int in list.levels.size():
		var level: TdLevel = list.levels[i]
		var waves: TdWaveSet = level.wave_set()
		assert_not_null(waves, "level %d" % (i + 1))
		if waves == null:
			continue
		var problems: PackedStringArray = waves.validate()
		assert_eq(problems.size(), 0, "level %d: %s" % [i + 1, ", ".join(problems)])
		for wave: TdWaveDef in waves.waves:
			for group: TdWaveGroup in wave.groups:
				assert_lt(group.path_index, level.map.paths.size(), "level %d" % (i + 1))


func test_every_level_has_rails_and_known_towers() -> void:
	for i: int in list.levels.size():
		var level: TdLevel = list.levels[i]
		assert_gt(level.map.rails.size(), 0, "level %d" % (i + 1))
		assert_false(level.towers.is_empty(), "level %d" % (i + 1))
		for id: String in level.towers:
			assert_not_null(towers.find(id), "level %d tower %s" % [i + 1, id])


func test_level_keys_are_unique() -> void:
	var seen: Dictionary = {}
	for level: TdLevel in list.levels:
		assert_false(seen.has(level.key()), level.key())
		seen[level.key()] = true


func test_old_maps_keep_their_save_keys() -> void:
	for index: int in ANCHORS:
		assert_eq(list.levels[index].key(), ANCHORS[index])
		assert_eq(list.levels[index].map.id, ANCHORS[index])


func test_old_save_stars_still_count() -> void:
	var old_save: Dictionary = {"meadow": 3, "twin_gates": 2, "coil": 1}
	assert_eq(list.stars_for(old_save, 5), 3)
	assert_eq(list.stars_for(old_save, 11), 2)
	assert_eq(list.stars_for(old_save, 19), 1)
	assert_eq(TdLevelList.total_stars(old_save), 6)
	assert_true(list.is_unlocked(0, old_save))


func test_every_level_starts_with_bolt_and_lance_comes_later() -> void:
	for i: int in list.levels.size():
		assert_true(list.levels[i].allows_tower("bolt"), "level %d" % (i + 1))
	assert_false(list.levels[0].allows_tower("lance"))
	assert_true(list.levels[99].allows_tower("lance"))


func test_new_things_come_with_a_note() -> void:
	for i: int in [1, 2, 3, 20, 30, 40, 50]:
		assert_ne(list.levels[i].note, "", "level %d" % (i + 1))


func test_maps_fit_the_field_and_rails_stay_off_paths() -> void:
	var checked: Dictionary = {}
	for level: TdLevel in list.levels:
		var map: TdMapDef = level.map
		if checked.has(map.resource_path):
			continue
		checked[map.resource_path] = true
		for rail: PackedVector2Array in map.rails:
			for p: Vector2 in rail:
				assert_true(MAP_RECT.has_point(p), "%s rail point %s" % [map.id, p])
				assert_gte(p.y, TOP_BAR, "%s rail under the top bar" % map.id)
			for path: PackedVector2Array in map.paths:
				var gap: float = _closest(rail, path)
				assert_gte(gap, RAIL_CLEARANCE, "%s rail too close to a path" % map.id)
		for path: PackedVector2Array in map.paths:
			assert_false(MAP_RECT.has_point(path[0]), "%s path starts off the map" % map.id)
			for p: Vector2 in path:
				if MAP_RECT.has_point(p):
					assert_gte(p.y, TOP_BAR, "%s path under the top bar" % map.id)
			for i: int in range(1, path.size() - 1):
				assert_true(MAP_RECT.has_point(path[i]), "%s path point %s" % [map.id, path[i]])


func _closest(a: PackedVector2Array, b: PackedVector2Array) -> float:
	var best: float = INF
	for i: int in a.size() - 1:
		for j: int in b.size() - 1:
			var pts: PackedVector2Array = Geometry2D.get_closest_points_between_segments(a[i], a[i + 1], b[j], b[j + 1])
			best = minf(best, pts[0].distance_to(pts[1]))
	return best


func test_waves_grow_over_the_levels() -> void:
	var first: int = list.levels[0].wave_set().waves.size()
	var last: int = list.levels[99].wave_set().waves.size()
	assert_gt(last, first)


func test_first_level_always_open() -> void:
	assert_true(list.is_unlocked(0, {}))


func test_levels_open_one_after_another() -> void:
	assert_false(list.is_unlocked(1, {}))
	assert_true(list.is_unlocked(1, {list.levels[0].key(): 1}))
	assert_false(list.is_unlocked(2, {list.levels[0].key(): 3}))
	assert_true(list.needs_previous(2, {list.levels[0].key(): 3}))


func test_chapters_need_stars_from_the_chapter_before() -> void:
	var first_of_two: int = list.chapter_range(1).x
	var need: int = list.levels[first_of_two].stars_to_unlock
	assert_gt(need, 0)
	assert_lt(need, list.chapter_size * LevelProgress.MAX_STARS + 1)
	assert_true(list.is_unlocked(first_of_two, _all_stars(first_of_two, 3)))
	assert_false(list.is_unlocked(first_of_two, _all_stars(first_of_two, 1)))
	for c: int in range(1, list.chapter_count()):
		var start: int = list.chapter_range(c).x
		assert_true(list.is_unlocked(start, _all_stars(start, 2)), "chapter %d opens on two stars each" % (c + 1))


func test_chapter_helpers() -> void:
	assert_eq(list.chapter_of(0), 0)
	assert_eq(list.chapter_of(9), 0)
	assert_eq(list.chapter_of(10), 1)
	assert_eq(list.chapter_of(99), 9)
	assert_eq(list.chapter_range(2), Vector2i(20, 30))
	var stars: Dictionary = {list.levels[10].key(): 3, list.levels[12].key(): 2, list.levels[0].key(): 3}
	assert_eq(list.chapter_stars(1, stars), Vector2i(5, 30))


func test_unchaptered_list_keeps_one_page() -> void:
	var flat: TdLevelList = TdLevelList.new()
	for i: int in 3:
		flat.levels.append(TdLevel.new())
	assert_eq(flat.chapter_count(), 1)
	assert_eq(flat.chapter_range(0), Vector2i(0, 3))
	assert_eq(flat.chapter_of(2), 0)


func test_total_stars_sums_maps() -> void:
	assert_eq(TdLevelList.total_stars({"a": 3, "b": 2}), 5)
	assert_eq(TdLevelList.total_stars({}), 0)


func test_bot_wins_the_first_level() -> void:
	assert_gt(RtBot.new(towers, list.levels[0], true).run(), 0)
