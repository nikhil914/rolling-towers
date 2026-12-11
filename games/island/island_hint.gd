class_name IslandHint
extends RefCounted
## Best-spot hint for Tiny Island Builder, and what each hint costs.

## The highest-scoring move among the current offers. Tiles that will flood are
## only chosen when nothing else is free. Returns {offer, cell, points}, or an
## empty Dictionary when no move exists.
static func best_move(game: IslandGame) -> Dictionary:
	var best: Dictionary = {}
	var best_value: int = -1000000000
	for o: int in game.offers.size():
		for y: int in game.rules.size:
			for x: int in game.rules.size:
				var cell: Vector2i = Vector2i(x, y)
				var p: Dictionary = game.preview(game.offers[o], cell)
				if not p["valid"]:
					continue
				var doomed: bool = game.turns_to_flood() != -1 and game.ring_of(cell) < game.rules.flood_rings
				var value: int = int(p["points"]) * 4 - (1000 if doomed else 0)
				if value > best_value:
					best_value = value
					best = {"offer": o, "cell": cell, "points": int(p["points"])}
	return best


## Coins the next hint costs, given how many were used this run.
static func cost(config: IslandHintConfig, used: int) -> int:
	return 0 if used < config.free_per_run else config.coin_cost


static func can_afford(config: IslandHintConfig, used: int, coins: int) -> bool:
	return coins >= cost(config, used)
