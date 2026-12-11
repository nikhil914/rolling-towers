extends GutTest

var list: TdLevelList = load("res://games/rolling_towers/data/levels.tres") as TdLevelList


func _id(i: int) -> String:
	return list.levels[i].map.id


func test_fresh_save_has_first_map_current_and_rest_locked() -> void:
	var s: Array[LevelProgress.State] = LevelProgress.states(list, {})
	assert_eq(s[0], LevelProgress.State.CURRENT)
	for i: int in range(1, s.size()):
		assert_eq(s[i], LevelProgress.State.LOCKED)


func test_current_moves_to_newly_unlocked_map() -> void:
	var stars: Dictionary = {_id(0): list.levels[1].stars_to_unlock}
	assert_eq(LevelProgress.current_index(list, stars), 1)
	var s: Array[LevelProgress.State] = LevelProgress.states(list, stars)
	assert_eq(s[0], LevelProgress.State.DONE)
	assert_eq(s[1], LevelProgress.State.CURRENT)


func test_current_falls_back_to_first_map_without_full_stars() -> void:
	var stars: Dictionary = {_id(0): 3, _id(1): 1, _id(2): 3}
	assert_eq(LevelProgress.current_index(list, stars), 1)


func test_all_full_stars_points_at_last_map() -> void:
	var stars: Dictionary = {_id(0): 3, _id(1): 3, _id(2): 3}
	assert_eq(LevelProgress.current_index(list, stars), list.levels.size() - 1)


func test_stuck_player_replays_a_map_that_can_still_earn_stars() -> void:
	# One star on map 1 is not enough to open map 2.
	var stars: Dictionary = {_id(0): 1}
	assert_lt(1, list.levels[1].stars_to_unlock)
	assert_eq(LevelProgress.current_index(list, stars), 0)
	assert_eq(LevelProgress.stars_missing(list, stars, 1), list.levels[1].stars_to_unlock - 1)
	assert_eq(LevelProgress.stars_missing(list, stars, 0), 0)


func test_states_match_unlock_rules() -> void:
	var stars: Dictionary = {_id(0): 2}
	var s: Array[LevelProgress.State] = LevelProgress.states(list, stars)
	for i: int in list.levels.size():
		assert_eq(s[i] == LevelProgress.State.LOCKED, not list.is_unlocked(i, stars), "map %d" % i)
