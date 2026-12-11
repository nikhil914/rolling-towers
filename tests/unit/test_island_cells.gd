extends GutTest
## Spoken text for island cells, used by the per-cell accessibility buttons.

var rules: IslandRules = preload("res://games/island/data/rules.tres")


func test_describes_row_column_and_contents() -> void:
	var game: IslandGame = IslandGame.new(rules, 1)
	var centre: Vector2i = Vector2i(rules.size / 2, rules.size / 2)
	assert_eq(IslandBoard.describe(game, centre), Strings.CELL_A11Y % [centre.y + 1, centre.x + 1, Strings.CELL_EMPTY])
	game.cells[centre.y * rules.size + centre.x] = 0
	assert_string_contains(IslandBoard.describe(game, centre), rules.buildings[0].display_name)


func test_names_water_and_marks_the_ring_that_floods() -> void:
	var game: IslandGame = IslandGame.new(rules, 1)
	if game.turns_to_flood() != -1:
		assert_string_contains(IslandBoard.describe(game, Vector2i(0, 0)), Strings.CELL_DOOMED)
	game.flood_ring(0)
	assert_string_ends_with(IslandBoard.describe(game, Vector2i(0, 0)), Strings.CELL_WATER)
