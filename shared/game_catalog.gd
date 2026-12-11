class_name GameCatalog
extends Resource

const DEFAULT_PATH: String = "res://shared/game_catalog.tres"

@export var games: Array[GameInfo] = []


static func load_default() -> GameCatalog:
	return load(DEFAULT_PATH) as GameCatalog


func find(game_id: String) -> GameInfo:
	for game: GameInfo in games:
		if game.id == game_id:
			return game
	return null
