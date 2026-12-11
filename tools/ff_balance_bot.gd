extends SceneTree
## Plays a Friendly Fire map by filling spots in order, to sanity check balance.
## Run: godot --headless --path . -s res://tools/ff_balance_bot.gd -- [map number]

const ORDER: PackedStringArray = ["blaster", "frost", "blaster", "cannon", "blaster", "cannon", "frost", "blaster", "cannon", "blaster"]


func _init() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var n: String = args[0] if args.size() > 0 else "01"
	var config: FfConfig = load("res://games/friendly_fire/data/config.tres")
	var waves: TdWaveSet = load("res://games/friendly_fire/data/waves_%s.tres" % n)
	var map: TdMapDef = load("res://games/friendly_fire/data/map_%s.tres" % n)
	for careful: bool in [false, true]:
		var game: FfGame = FfGame.new(config, waves, map, 5)
		var bought: int = 0
		var t: float = 0.0
		var order: Array[int] = _spot_order(game, careful)
		while not game.sim.is_over() and t < 1500.0:
			if bought < order.size():
				var def: TdTowerDef = config.find(ORDER[bought])
				if game.sim.gold >= def.cost and game.buy(def, order[bought]) != null:
					bought += 1
			elif game.sim.runner.wave_index >= 3:
				for tower: FfTower in game.towers:
					if game.upgrade(tower):
						break
			game.step(TdSim.STEP)
			t += TdSim.STEP
		print("careful=%s state=%s wave=%d base=%d strays=%d gold=%d time=%.0f" % [careful, TdSim.State.keys()[game.sim.state], game.sim.runner.wave_index + 1, game.base_hp, game.sim.strays, game.sim.gold, t])
	quit()


## Spots sorted by path coverage. The careful bot also avoids lines of fire into the base.
func _spot_order(game: FfGame, careful: bool) -> Array[int]:
	var order: Array[int] = []
	var score: Dictionary = {}
	for i: int in game.map.spots.size():
		order.append(i)
		var lines: Array[Dictionary] = game.fire_preview(game.map.spots[i], game.config.towers[0])
		var value: float = lines.size()
		if careful:
			for line: Dictionary in lines:
				if int(line["kind"]) == TdObstacle.Kind.BASE:
					value -= 3.0
		score[i] = value
	order.sort_custom(func(a: int, b: int) -> bool: return float(score[a]) > float(score[b]))
	return order
