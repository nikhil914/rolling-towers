extends SceneTree
## Draws the Play Store screenshots in docs/store/screenshots from real play:
## bots build and fight on the live scenes until enough is happening on screen.
## Run with a display and a throwaway user folder, since it changes the save:
## XDG_DATA_HOME=$(mktemp -d) xvfb-run -s "-screen 0 1920x1080x24" godot --path . \
##   --rendering-driver opengl3 --resolution 1920x1080 -s res://tools/store_screenshots.gd

const OUT_DIR: String = "res://docs/store/screenshots"
const JPG_QUALITY: float = 0.92
const SETTLE_FRAMES: int = 45
const MAX_SIM_SECONDS: float = 900.0
const FF_ORDER: PackedStringArray = ["blaster", "frost", "blaster", "cannon", "blaster", "cannon", "frost", "blaster", "cannon"]
const CLEARED: int = 34
const ISLAND_SEED: int = 11
const ISLAND_TURNS: int = 12
const RT_PLAY: String = "res://games/rolling_towers/play.tscn"
const FF_PLAY: String = "res://games/friendly_fire/play.tscn"

var _store: SaveStore


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	_store = root.get_node("Save").get("store") as SaveStore
	DirAccess.make_dir_recursive_absolute(OUT_DIR)
	for id: String in ["rolling_towers", "friendly_fire", "island"]:
		_store.set_tutorial_done(id, true)
		_store.unlock(id)
	_seed_progress(CLEARED)
	_theme("light")
	await _rolling_towers(46, 4, 12, "01_rolling_towers_mid_wave")
	await _friendly_fire(2, 5, 7, "02_friendly_fire_mid_wave")
	await _island("03_island_mid_game")
	await _open("res://games/rolling_towers/main.tscn")
	await _save("04_rolling_towers_levels")
	_store.set_last_played("rolling_towers", CLEARED)
	await _open("res://shell/main_menu.tscn")
	await _save("05_home")
	_theme("dark")
	await _rolling_towers(72, 5, 12, "06_rolling_towers_dark")
	quit()


func _theme(mode: String) -> void:
	_store.set_setting("theme_mode", mode)
	UI.refresh_theme()


## A save with the first levels cleared, as a returning player would have.
func _seed_progress(cleared: int) -> void:
	var list: TdLevelList = load("res://games/rolling_towers/data/levels.tres")
	var stars: Dictionary = {}
	for i: int in cleared:
		stars[list.levels[i].key()] = 2 if i % 4 == 3 else 3
	_store.set_game_value("rolling_towers", "map_stars", stars)
	_store.record_result("rolling_towers", 0, 3)
	_store.record_result("friendly_fire", 0, 2)
	_store.set_coins(640)


func _open(path: String) -> void:
	change_scene_to_file(path)
	for i: int in 3:
		await process_frame


func _save(file_name: String) -> void:
	for i: int in SETTLE_FRAMES:
		await process_frame
	var img: Image = root.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	img.save_jpg(OUT_DIR.path_join(file_name + ".jpg"), JPG_QUALITY)
	print("saved ", file_name)


func _busy(sim: TdSim, wave: int, enemies: int) -> bool:
	return sim.is_over() or (sim.runner.wave_index >= wave and sim.enemies.size() >= enemies and sim.projectiles.size() >= 3)


func _rolling_towers(level_index: int, wave: int, enemies: int, file_name: String) -> void:
	LevelSession.index = level_index
	await _open(RT_PLAY)
	var game: RtGame = current_scene.get("game")
	var bot: RtBot = RtBot.new(game.config, current_scene.get("level") as TdLevel, true)
	bot.game = game
	var steps: int = 0
	while not _busy(game.sim, wave, enemies) and steps < int(MAX_SIM_SECONDS / TdSim.STEP):
		if steps % RtBot.THINK_STEPS == 0:
			bot.call("_think")
		if steps % RtBot.DRAG_STEPS == 0:
			bot.call("_drag")
		game.step(TdSim.STEP)
		steps += 1
	for i: int in range(1, game.towers.size()):
		game.release(game.towers[i])
	print("wave ", game.sim.runner.wave_index + 1, " enemies ", game.sim.enemies.size(), " leaks ", game.sim.leaks, " over ", game.sim.is_over())
	await _save(file_name)


func _friendly_fire(level_index: int, wave: int, enemies: int, file_name: String) -> void:
	LevelSession.index = level_index
	await _open(FF_PLAY)
	var game: FfGame = current_scene.get("game")
	var bought: int = 0
	var steps: int = 0
	while not _busy(game.sim, wave, enemies) and steps < int(MAX_SIM_SECONDS / TdSim.STEP):
		if bought < mini(FF_ORDER.size(), game.map.spots.size()):
			var def: TdTowerDef = game.config.find(FF_ORDER[bought])
			if game.sim.gold >= def.cost and game.buy(def, bought) != null:
				bought += 1
		else:
			for tower: FfTower in game.towers:
				if game.upgrade(tower):
					break
		game.step(TdSim.STEP)
		steps += 1
	print("wave ", game.sim.runner.wave_index + 1, " enemies ", game.sim.enemies.size(), " base ", game.base_hp, " over ", game.sim.is_over())
	await _save(file_name)


## Plays the best-scoring spot each turn, as the in-game hint does, then opens
## the run from the save so the picture is the same every time.
func _island(file_name: String) -> void:
	var rules: IslandRules = load("res://games/island/data/rules.tres")
	var island: IslandGame = IslandGame.new(rules, ISLAND_SEED)
	for turn: int in ISLAND_TURNS:
		var best_offer: int = 0
		var best: Vector2i = Vector2i.ZERO
		var best_points: int = -999
		for offer: int in island.offers.size():
			for y: int in rules.size:
				for x: int in rules.size:
					var cell: Vector2i = Vector2i(x, y)
					var p: Dictionary = island.preview(island.offers[offer], cell)
					if p["valid"] and island.ring_of(cell) >= 2 and int(p["points"]) > best_points:
						best_points = int(p["points"])
						best_offer = offer
						best = cell
		island.place(best_offer, best)
	IslandRunSave.store(_store, island, false, ISLAND_SEED, 0)
	IslandSession.daily = false
	IslandSession.resume = true
	await _open("res://games/island/play.tscn")
	await _save(file_name)
