extends GutTest

var list: RtLevelList = RtLevelList.load_default()


func test_three_levels_with_valid_waves() -> void:
	assert_eq(list.levels.size(), 3)
	for level: RtLevel in list.levels:
		assert_eq(level.waves.validate().size(), 0, level.map.id)
		assert_gt(level.map.rails.size(), 0, level.map.id)
		for group_wave: TdWaveDef in level.waves.waves:
			for group: TdWaveGroup in group_wave.groups:
				assert_lt(group.path_index, level.map.paths.size(), level.map.id)


func test_first_level_always_open() -> void:
	assert_true(list.is_unlocked(0, {}))


func test_later_levels_unlock_by_total_stars() -> void:
	var need: int = list.levels[1].stars_to_unlock
	assert_false(list.is_unlocked(1, {}))
	assert_false(list.is_unlocked(1, {list.levels[0].map.id: need - 1}))
	assert_true(list.is_unlocked(1, {list.levels[0].map.id: need}))
	var third: int = list.levels[2].stars_to_unlock
	var stars: Dictionary = {list.levels[0].map.id: 3, list.levels[1].map.id: third - 3}
	assert_true(list.is_unlocked(2, stars))
	stars[list.levels[1].map.id] = third - 4
	assert_false(list.is_unlocked(2, stars))


func test_total_stars_sums_maps() -> void:
	assert_eq(RtLevelList.total_stars({"a": 3, "b": 2}), 5)
	assert_eq(RtLevelList.total_stars({}), 0)
