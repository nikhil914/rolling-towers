extends GutTest

var rules: IslandRules = load("res://games/island/data/rules.tres") as IslandRules
var config: IslandHintConfig = load("res://games/island/data/hints.tres") as IslandHintConfig


func test_first_hint_is_free_then_costs_coins() -> void:
	assert_eq(IslandHint.cost(config, 0), 0)
	assert_eq(IslandHint.cost(config, 1), config.coin_cost)
	assert_eq(IslandHint.cost(config, 5), config.coin_cost)


func test_afford_checks_coins() -> void:
	assert_true(IslandHint.can_afford(config, 0, 0))
	assert_false(IslandHint.can_afford(config, 1, config.coin_cost - 1))
	assert_true(IslandHint.can_afford(config, 1, config.coin_cost))


func test_best_move_is_valid_and_scores_at_least_any_other_safe_move() -> void:
	for seed_value: int in [1, 2, 3]:
		var game: IslandGame = IslandGame.new(rules, seed_value)
		for turn: int in 6:
			var move: Dictionary = IslandHint.best_move(game)
			assert_false(move.is_empty())
			var p: Dictionary = game.preview(game.offers[move["offer"]], move["cell"])
			assert_true(p["valid"])
			assert_eq(int(p["points"]), int(move["points"]))
			for o: int in game.offers.size():
				for y: int in rules.size:
					for x: int in rules.size:
						var cell: Vector2i = Vector2i(x, y)
						var q: Dictionary = game.preview(game.offers[o], cell)
						if q["valid"] and game.ring_of(cell) >= rules.flood_rings:
							assert_lte(int(q["points"]), int(move["points"]), "seed %d" % seed_value)
			assert_true(game.place(move["offer"], move["cell"]))


func test_hint_avoids_tiles_that_will_flood() -> void:
	var game: IslandGame = IslandGame.new(rules, 4)
	var move: Dictionary = IslandHint.best_move(game)
	assert_gte(game.ring_of(move["cell"]), rules.flood_rings)


func test_hint_does_not_change_the_game() -> void:
	var game: IslandGame = IslandGame.new(rules, 9)
	var before: PackedInt32Array = game.cells.duplicate()
	var offers: PackedInt32Array = game.offers.duplicate()
	IslandHint.best_move(game)
	assert_eq(game.cells, before)
	assert_eq(game.offers, offers)
	assert_eq(game.turn, 0)
