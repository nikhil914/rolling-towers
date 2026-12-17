extends SceneTree
## Saves a PNG of each listed scene for review and store pages.
## Run with a display (for example under xvfb-run):
## godot --path . --rendering-driver opengl3 --resolution 1920x1080 -s res://tools/screenshots.gd -- <out_dir> <light|dark> [scene ...]

## A scene path may end in @stage to set up a mid-game state first, for
## example res://games/rolling_towers/play.tscn@mid.
const DEFAULT_SCENES: PackedStringArray = [
	"res://shell/main_menu.tscn",
	"res://shell/settings.tscn",
	"res://games/rolling_towers/main.tscn",
	"res://games/rolling_towers/play.tscn@mid",
	"res://games/friendly_fire/main.tscn",
	"res://games/friendly_fire/play.tscn@mid",
	"res://games/island/main.tscn",
	"res://games/island/play.tscn@mid",
]
const SETTLE_FRAMES: int = 45


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var out_dir: String = args[0] if args.size() > 0 else "user://screenshots"
	var mode: String = args[1] if args.size() > 1 else "light"
	var scenes: PackedStringArray = args.slice(2) if args.size() > 2 else DEFAULT_SCENES
	DirAccess.make_dir_recursive_absolute(out_dir)
	var save: Node = root.get_node("Save")
	(save.get("store") as SaveStore).set_setting("theme_mode", mode)
	UI.refresh_theme()
	for entry: String in scenes:
		var parts: PackedStringArray = entry.split("@")
		var path: String = parts[0]
		var stage: String = parts[1] if parts.size() > 1 else ""
		(save.get("store") as SaveStore).set_tutorial_done("rolling_towers", stage != "")
		(save.get("store") as SaveStore).set_tutorial_done("friendly_fire", stage != "")
		(save.get("store") as SaveStore).set_tutorial_done("island", stage != "")
		if stage == "resume":
			_seed_island_run(save.get("store") as SaveStore)
		change_scene_to_file(path)
		for i: int in 3:
			await process_frame
		if stage != "" and stage != "resume":
			await _stage(current_scene, stage)
		for i: int in SETTLE_FRAMES:
			await process_frame
		var img: Image = root.get_texture().get_image()
		var file_name: String = path.trim_prefix("res://").replace("/", "_").trim_suffix(".tscn")
		if stage != "":
			file_name += "_" + stage
		img.save_png(out_dir.path_join("%s_%s.png" % [file_name, mode]))
		print("saved ", file_name)
	quit()


func _stage(scene: Node, stage: String) -> void:
	var game: Variant = scene.get("game")
	if game is RtGame:
		var rt: RtGame = game
		var level: TdLevel = scene.get("level")
		var shop: Array[TdTowerDef] = []
		for def: TdTowerDef in rt.config.towers:
			if level == null or level.allows_tower(def.id):
				shop.append(def)
		rt.sim.gold += 400
		for i: int in mini(rt.rails.size(), 3):
			var def: TdTowerDef = shop[i % shop.size()]
			var tower: RailTower = rt.buy(def, i, rt.rails[i].get_baked_length() * 0.4)
			if tower != null and i == 0:
				rt.upgrade(tower)
		_run_sim(rt, 9.0)
	elif game is FfGame:
		var ff: FfGame = game
		ff.sim.gold += 400
		for i: int in mini(ff.map.spots.size(), 3):
			ff.buy(ff.config.towers[i % ff.config.towers.size()], i * 2)
		_run_sim(ff, 9.0)
	elif game is IslandGame:
		var island: IslandGame = game
		var rng: RandomNumberGenerator = RandomNumberGenerator.new()
		rng.seed = 7
		for turn: int in 7:
			var best: Array = [0, Vector2i(4, 4)]
			var best_points: int = -999
			for y: int in island.rules.size:
				for x: int in island.rules.size:
					var p: Dictionary = island.preview(island.offers[0], Vector2i(x, y))
					if p["valid"] and island.ring_of(Vector2i(x, y)) >= 1 and int(p["points"]) + rng.randi_range(0, 2) > best_points:
						best_points = int(p["points"])
						best = [0, Vector2i(x, y)]
			island.place(best[0], best[1])
		scene.call("_refresh")
	if stage == "win":
		if scene.has_method("_on_finished"):
			scene.call("_on_finished", true)
		else:
			scene.call("_finish")
	elif stage == "armed":
		var shop: Variant = scene.get("_shop")
		var defs: Array = shop if shop != null else (game.get("config") as Object).get("towers")
		scene.set("_touch_frame", Engine.get_process_frames())
		scene.call("_arm", defs[mini(1, defs.size() - 1)])
	elif stage == "lose":
		var report: TdLossReport = scene.get("_report")
		report.record_leak(0, 9)
		(game.get("sim") as TdSim).lose()
	await process_frame


## A Tiny Island run six turns in, saved as if the app had been closed.
func _seed_island_run(store: SaveStore) -> void:
	var rules: IslandRules = load("res://games/island/data/rules.tres")
	var island: IslandGame = IslandGame.new(rules, 7)
	for turn: int in 6:
		var best: Vector2i = Vector2i(4, 4)
		var best_points: int = -999
		for y: int in rules.size:
			for x: int in rules.size:
				var p: Dictionary = island.preview(island.offers[0], Vector2i(x, y))
				if p["valid"] and island.ring_of(Vector2i(x, y)) >= 1 and int(p["points"]) > best_points:
					best_points = int(p["points"])
					best = Vector2i(x, y)
		island.place(0, best)
	IslandRunSave.store(store, island, false, 7, 0)
	store.unlock("island")
	store.set_last_played("island", 0)


func _run_sim(game: Object, seconds: float) -> void:
	var sim: TdSim = game.get("sim")
	sim.start_next_wave()
	for i: int in int(seconds / TdSim.STEP):
		game.call("step", TdSim.STEP)
