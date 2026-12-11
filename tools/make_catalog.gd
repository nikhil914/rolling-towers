extends SceneTree
## Rebuilds res://shared/game_catalog.tres.
## Run: godot --headless --path . -s res://tools/make_catalog.gd

const ENTRIES: Array = [
	["rolling_towers", "Rolling Towers", "Slide towers along rails and drag them mid-wave.", 0, "2a9d8f", "rails", true],
	["friendly_fire", "Friendly Fire Defense", "Missed shots keep flying. Mind your own base.", 500, "e07a5f", "targets", true],
	["island", "Tiny Island Builder", "One building per turn. The coast floods every five turns.", 500, "3a86c8", "waves", true],
	["bridge", "Bridge on a Budget", "Build a bridge under budget, then send heavier trucks.", 1000, "8e7dbe", "beams", false],
	["ants", "Ant Colony Commander", "Steer a colony with scent trails, not orders.", 1000, "b5835a", "dots", false],
]


func _init() -> void:
	var catalog: GameCatalog = GameCatalog.new()
	for entry: Array in ENTRIES:
		var info: GameInfo = GameInfo.new()
		info.id = entry[0]
		info.title = entry[1]
		info.tagline = entry[2]
		info.unlock_cost = entry[3]
		info.accent = Color(entry[4])
		info.motif = StringName(entry[5])
		info.available = entry[6]
		if info.available:
			info.play_path = "res://games/%s/play.tscn" % info.id
		info.scene_path = "res://games/%s/main.tscn" % info.id
		catalog.games.append(info)
	var err: Error = ResourceSaver.save(catalog, GameCatalog.DEFAULT_PATH)
	print("saved catalog: ", error_string(err))
	quit()
