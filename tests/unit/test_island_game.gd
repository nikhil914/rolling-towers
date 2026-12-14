extends GutTest

var rules: IslandRules = preload("res://games/island/data/rules.tres")


func _kind(id: String) -> int:
	for i: int in rules.buildings.size():
		if rules.buildings[i].id == id:
			return i
	return -1


func _put(game: IslandGame, id: String, cell: Vector2i) -> void:
	game.cells[cell.y * rules.size + cell.x] = _kind(id)


func test_rings_count_from_outside() -> void:
	var game: IslandGame = IslandGame.new(rules, 1)
	assert_eq(game.ring_of(Vector2i(0, 0)), 0)
	assert_eq(game.ring_of(Vector2i(8, 4)), 0)
	assert_eq(game.ring_of(Vector2i(1, 5)), 1)
	assert_eq(game.ring_of(Vector2i(4, 4)), 4)
	assert_eq(game.ring_of(Vector2i(6, 3)), 2)


func test_scoring_reads_the_pair_table() -> void:
	var game: IslandGame = IslandGame.new(rules, 1)
	_put(game, "house", Vector2i(4, 4))
	_put(game, "farm", Vector2i(5, 4))
	var expected: int = rules.buildings[_kind("house")].base_points + rules.buildings[_kind("farm")].base_points + rules.pair_points(_kind("house"), _kind("farm"))
	assert_eq(game.score(), expected)


func test_pairs_count_once_per_side() -> void:
	var game: IslandGame = IslandGame.new(rules, 1)
	_put(game, "mill", Vector2i(4, 4))
	_put(game, "mill", Vector2i(4, 5))
	var mill: int = _kind("mill")
	assert_eq(game.score(), rules.buildings[mill].base_points * 2 + rules.pair_points(mill, mill))


func test_preview_matches_score_change_and_lists_neighbours() -> void:
	var game: IslandGame = IslandGame.new(rules, 1)
	_put(game, "farm", Vector2i(4, 4))
	_put(game, "park", Vector2i(3, 5))
	var before: int = game.score()
	var p: Dictionary = game.preview(_kind("mill"), Vector2i(4, 5))
	assert_true(p["valid"])
	var neighbours: Array = p["neighbours"]
	assert_true(neighbours.has(Vector2i(4, 4)))
	assert_true(neighbours.has(Vector2i(3, 5)))
	_put(game, "mill", Vector2i(4, 5))
	assert_eq(game.score() - before, int(p["points"]))


func test_dock_scores_from_water() -> void:
	var game: IslandGame = IslandGame.new(rules, 1)
	var dock: int = _kind("dock")
	var corner: Dictionary = game.preview(dock, Vector2i(0, 0))
	assert_eq(int(corner["points"]), rules.buildings[dock].base_points + 2 * rules.buildings[dock].water_bonus)
	var inland: Dictionary = game.preview(dock, Vector2i(4, 4))
	assert_eq(int(inland["points"]), rules.buildings[dock].base_points)


func test_flood_every_few_turns_removes_outer_ring_and_points() -> void:
	var game: IslandGame = IslandGame.new(rules, 3)
	for i: int in rules.flood_every - 1:
		assert_true(game.place(0, Vector2i(i, 0)))
	assert_eq(game.floods_done, 0)
	var score_before: int = game.score()
	assert_gt(score_before, 0)
	assert_true(game.place(0, Vector2i(4, 4)))
	assert_eq(game.floods_done, 1)
	assert_eq(game.at(Vector2i(0, 0)), IslandGame.WATER)
	assert_eq(game.at(Vector2i(1, 1)), IslandGame.EMPTY)
	var center_only: int = rules.buildings[game.at(Vector2i(4, 4))].base_points
	assert_eq(game.score(), center_only)


func test_floods_stop_after_flood_rings() -> void:
	var game: IslandGame = IslandGame.new(rules, 4)
	var placed: int = 0
	for y: int in rules.size:
		for x: int in rules.size:
			if not game.over and game.at(Vector2i(x, y)) == IslandGame.EMPTY:
				game.place(0, Vector2i(x, y))
				placed += 1
	assert_eq(game.floods_done, rules.flood_rings)
	assert_eq(game.turns_to_flood(), -1)


func test_game_ends_when_no_empty_land() -> void:
	var game: IslandGame = IslandGame.new(rules, 5)
	var guard: int = 0
	while not game.over and guard < 200:
		var placed: bool = false
		for y: int in rules.size:
			for x: int in rules.size:
				if not placed and game.at(Vector2i(x, y)) == IslandGame.EMPTY:
					placed = game.place(0, Vector2i(x, y))
		guard += 1
	assert_true(game.over)
	assert_eq(game.empty_land(), 0)
	assert_eq(game.offers.size(), 0)
	assert_false(game.place(0, Vector2i(4, 4)))


func test_cannot_place_on_taken_or_water() -> void:
	var game: IslandGame = IslandGame.new(rules, 6)
	assert_true(game.place(0, Vector2i(4, 4)))
	assert_false(game.place(0, Vector2i(4, 4)))
	game.flood_ring(0)
	assert_false(game.place(0, Vector2i(0, 0)))


func test_same_seed_gives_same_offers() -> void:
	var a: IslandGame = IslandGame.new(rules, IslandGame.daily_seed({"year": 2026, "month": 12, "day": 11}))
	var b: IslandGame = IslandGame.new(rules, IslandGame.daily_seed({"year": 2026, "month": 12, "day": 11}))
	var c: IslandGame = IslandGame.new(rules, IslandGame.daily_seed({"year": 2026, "month": 12, "day": 12}))
	var seq_a: Array = []
	var seq_b: Array = []
	var seq_c: Array = []
	for i: int in 10:
		seq_a.append(a.offers.duplicate())
		seq_b.append(b.offers.duplicate())
		seq_c.append(c.offers.duplicate())
		var cell: Vector2i = Vector2i(2 + i % 5, 2 + i / 5)
		a.place(0, cell)
		b.place(0, cell)
		c.place(0, cell)
	assert_eq(seq_a, seq_b)
	assert_ne(seq_a, seq_c)


func test_offers_have_three_choices() -> void:
	var game: IslandGame = IslandGame.new(rules, 7)
	assert_eq(game.offers.size(), rules.offers_per_turn)


func test_six_buildings_and_star_thresholds() -> void:
	assert_eq(rules.buildings.size(), 6)
	assert_eq(rules.stars_for(0), 0)
	assert_eq(rules.stars_for(rules.star_scores[0]), 1)
	assert_eq(rules.stars_for(rules.star_scores[2]), 3)


func test_saved_run_restores_and_plays_on_the_same() -> void:
	var game: IslandGame = IslandGame.new(rules, 12345)
	for i: int in 7:
		var empty: int = game.cells.find(IslandGame.EMPTY)
		game.place(i % 3, Vector2i(empty % rules.size, empty / rules.size))
	var data: Dictionary = JSON.parse_string(JSON.stringify(game.to_dict()))
	var back: IslandGame = IslandGame.from_dict(rules, data)
	assert_not_null(back)
	assert_eq(back.cells, game.cells)
	assert_eq(back.offers, game.offers)
	assert_eq(back.turn, game.turn)
	assert_eq(back.floods_done, game.floods_done)
	assert_eq(back.score(), game.score())
	for i: int in 5:
		var empty: int = game.cells.find(IslandGame.EMPTY)
		var cell: Vector2i = Vector2i(empty % rules.size, empty / rules.size)
		game.place(0, cell)
		back.place(0, cell)
		assert_eq(back.offers, game.offers)


func test_saved_run_rejects_wrong_size_or_kinds() -> void:
	var data: Dictionary = IslandGame.new(rules, 1).to_dict()
	var wrong_size: Dictionary = data.duplicate(true)
	wrong_size["size"] = rules.size + 1
	assert_null(IslandGame.from_dict(rules, wrong_size))
	var bad_kind: Dictionary = data.duplicate(true)
	(bad_kind["cells"] as Array)[0] = rules.buildings.size()
	assert_null(IslandGame.from_dict(rules, bad_kind))
	assert_null(IslandGame.from_dict(rules, {}))
