extends SceneTree
## Plays a map with two simple bots and prints the outcome, to sanity check balance.
## Run: godot --headless --path . -s res://tools/balance_bot.gd -- [map number]

const ORDER: PackedStringArray = ["bolt", "frost", "bolt", "mortar", "bolt", "mortar", "frost", "bolt", "mortar"]
const UPGRADE_FROM_WAVE: int = 3


func _init() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var n: String = args[0] if args.size() > 0 else "01"
	var towers: RtTowerSet = load("res://games/rolling_towers/data/towers.tres")
	var waves: TdWaveSet = load("res://games/rolling_towers/data/waves_%s.tres" % n)
	var map: TdMapDef = load("res://games/rolling_towers/data/map_%s.tres" % n)
	for drag: bool in [false, true]:
		var game: RtGame = RtGame.new(towers, waves, map, 3)
		var bought: int = 0
		var t: float = 0.0
		while not game.sim.is_over() and t < 1200.0:
			if bought < ORDER.size():
				var def: TdTowerDef = towers.find(ORDER[bought])
				if game.sim.gold >= def.cost and _place(game, def, bought):
					bought += 1
			elif drag and game.sim.runner.wave_index >= UPGRADE_FROM_WAVE:
				for tower: RailTower in game.towers:
					if game.upgrade(tower):
						break
			if drag:
				_drag(game)
			game.step(TdSim.STEP)
			t += TdSim.STEP
		print("drag=%s state=%s wave=%d leaks=%d gold=%d towers=%d time=%.0f" % [drag, TdSim.State.keys()[game.sim.state], game.sim.runner.wave_index + 1, game.sim.leaks, game.sim.gold, game.towers.size(), t])
	quit()


func _place(game: RtGame, def: TdTowerDef, n: int) -> bool:
	var rail: int = n % game.rails.size()
	var length: float = game.rail_length(rail)
	for k: int in 9:
		var off: float = length * (0.5 + (0.1 * ((k + 1) / 2)) * (1 if k % 2 == 0 else -1))
		if game.buy(def, rail, off) != null:
			return true
	return false


func _drag(game: RtGame) -> void:
	var lead: TdEnemy = null
	for e: TdEnemy in game.sim.enemies:
		if e.alive and (lead == null or e.offset > lead.offset):
			lead = e
	if lead == null:
		return
	for tower: RailTower in game.towers:
		var spot: float = RailRules.closest_offset(game.rails[tower.rail], lead.position)
		if game.rails[tower.rail].sample_baked(spot).distance_to(lead.position) < tower.def.attack_range * 1.3:
			game.drag_to(tower, lead.position)
