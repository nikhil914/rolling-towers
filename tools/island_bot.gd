extends SceneTree
## Plays many islands with a greedy bot and a random bot and prints score ranges.
## Run: godot --headless --path . -s res://tools/island_bot.gd


func _init() -> void:
	var rules: IslandRules = load("res://games/island/data/rules.tres")
	for greedy: bool in [false, true]:
		var scores: Array[int] = []
		var turns: Array[int] = []
		for seed_value: int in range(1, 201):
			var game: IslandGame = IslandGame.new(rules, seed_value)
			var pick_rng: RandomNumberGenerator = RandomNumberGenerator.new()
			pick_rng.seed = seed_value
			while not game.over:
				var best: Array = []
				var best_value: float = -INF
				for o: int in game.offers.size():
					for y: int in rules.size:
						for x: int in rules.size:
							var cell: Vector2i = Vector2i(x, y)
							var p: Dictionary = game.preview(game.offers[o], cell)
							if not p["valid"]:
								continue
							var value: float = pick_rng.randf()
							if greedy:
								var safe: bool = game.ring_of(cell) >= rules.flood_rings
								value = float(p["points"]) + (0.0 if safe else -3.0) + pick_rng.randf() * 0.1
							if value > best_value:
								best_value = value
								best = [o, cell]
				game.place(best[0], best[1])
			scores.append(game.score())
			turns.append(game.turn)
		scores.sort()
		print("greedy=%s min=%d p25=%d median=%d p75=%d p90=%d max=%d turns=%d" % [greedy, scores[0], scores[50], scores[100], scores[150], scores[180], scores[199], turns[0]])
	quit()
