extends GutTest

var list: TdLevelList = load("res://games/rolling_towers/data/levels.tres") as TdLevelList


func _id(i: int) -> String:
	return list.levels[i].key()


## A small list that opens by total stars only, like Friendly Fire's.
func _star_list() -> TdLevelList:
	var out: TdLevelList = TdLevelList.new()
	var needs: Array[int] = [0, 2, 5]
	for i: int in needs.size():
		var level: TdLevel = TdLevel.new()
		level.id = "map_%d" % i
		level.stars_to_unlock = needs[i]
		out.levels.append(level)
	return out


func test_fresh_save_has_first_map_current_and_rest_locked() -> void:
	var s: Array[LevelProgress.State] = LevelProgress.states(list, {})
	assert_eq(s[0], LevelProgress.State.CURRENT)
	for i: int in range(1, s.size()):
		assert_eq(s[i], LevelProgress.State.LOCKED)


func test_current_moves_to_next_level_after_a_clear() -> void:
	var stars: Dictionary = {_id(0): 1}
	assert_eq(LevelProgress.current_index(list, stars), 1)
	var s: Array[LevelProgress.State] = LevelProgress.states(list, stars)
	assert_eq(s[0], LevelProgress.State.DONE)
	assert_eq(s[1], LevelProgress.State.CURRENT)
	assert_eq(s[2], LevelProgress.State.LOCKED)


func test_old_save_resumes_at_first_new_level() -> void:
	var stars: Dictionary = {"meadow": 3, "twin_gates": 3, "coil": 3}
	assert_eq(LevelProgress.current_index(list, stars), 0)
	var s: Array[LevelProgress.State] = LevelProgress.states(list, stars)
	assert_eq(s[5], LevelProgress.State.LOCKED, "needs the levels before it cleared")


func test_current_falls_back_to_first_level_without_full_stars() -> void:
	var stars: Dictionary = {}
	for i: int in 10:
		stars[_id(i)] = 3
	stars[_id(3)] = 1
	# Level 11 opens with 28 stars, so it is the next unplayed one.
	assert_eq(LevelProgress.current_index(list, stars), 10)
	var star_list: TdLevelList = _star_list()
	assert_eq(LevelProgress.current_index(star_list, {"map_0": 3, "map_1": 1, "map_2": 3}), 1)


func test_all_full_stars_points_at_last_map() -> void:
	var stars: Dictionary = {}
	for i: int in list.levels.size():
		stars[_id(i)] = 3
	assert_eq(LevelProgress.current_index(list, stars), list.levels.size() - 1)


func test_stuck_player_replays_a_map_that_can_still_earn_stars() -> void:
	var star_list: TdLevelList = _star_list()
	var stars: Dictionary = {"map_0": 1}
	assert_eq(LevelProgress.current_index(star_list, stars), 0)
	assert_eq(LevelProgress.stars_missing(star_list, stars, 1), 1)
	assert_eq(LevelProgress.stars_missing(star_list, stars, 0), 0)


func test_states_match_unlock_rules() -> void:
	var stars: Dictionary = {_id(0): 2, _id(1): 1}
	var s: Array[LevelProgress.State] = LevelProgress.states(list, stars)
	for i: int in list.levels.size():
		assert_eq(s[i] == LevelProgress.State.LOCKED, not list.is_unlocked(i, stars), "map %d" % i)
