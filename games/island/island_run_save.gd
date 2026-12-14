class_name IslandRunSave
extends RefCounted
## Keeps a Tiny Island run in progress in the save, so it survives the app
## being closed. Stored as a game value, so the save format stays version 1.

const GAME_ID: String = "island"
const KEY: String = "run"


static func store(save: SaveStore, game: IslandGame, daily: bool, seed_value: int, hints_used: int) -> void:
	if game.over:
		clear(save)
		return
	save.set_game_value(GAME_ID, KEY, {
		"daily": daily,
		"seed": str(seed_value),
		"hints_used": hints_used,
		"game": game.to_dict(),
	})


static func clear(save: SaveStore) -> void:
	save.set_game_value(GAME_ID, KEY, {})


## The saved run as {"game", "daily", "seed", "hints_used"}, or {} when there is
## none, it no longer fits the rules, it is over, or it is an older day's daily.
static func load_run(save: SaveStore, rules: IslandRules, today_seed: int) -> Dictionary:
	var raw: Variant = save.get_game_value(GAME_ID, KEY, {})
	if not raw is Dictionary or (raw as Dictionary).is_empty():
		return {}
	var data: Dictionary = raw
	var game_data: Variant = data.get("game")
	if not game_data is Dictionary:
		return {}
	var game: IslandGame = IslandGame.from_dict(rules, game_data)
	if game == null or game.over:
		return {}
	var daily: bool = bool(data.get("daily", false))
	var seed_value: int = String(data.get("seed", "0")).to_int()
	if daily and seed_value != today_seed:
		return {}
	return {"game": game, "daily": daily, "seed": seed_value, "hints_used": maxi(0, int(data.get("hints_used", 0)))}
