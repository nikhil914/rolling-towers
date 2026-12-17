extends SceneTree
## Plays Rolling Towers levels with a careful and a casual bot and prints a line
## per level, to check the difficulty curve.
## Run: godot --headless --path . -s res://tools/rt_level_report.gd -- [first] [last]
## Levels are numbered from 1. Run ranges in parallel to go faster.


func _init() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var list: TdLevelList = load("res://games/rolling_towers/data/levels.tres")
	var towers: RtTowerSet = load("res://games/rolling_towers/data/towers.tres")
	var first: int = int(args[0]) if args.size() > 0 else 1
	var last: int = int(args[1]) if args.size() > 1 else list.levels.size()
	for n: int in range(first, last + 1):
		var level: TdLevel = list.levels[n - 1]
		var started: int = Time.get_ticks_msec()
		var careful: RtBot = RtBot.new(towers, level, true)
		var careful_stars: int = careful.run()
		var casual: RtBot = RtBot.new(towers, level, false)
		var casual_stars: int = casual.run()
		print("%3d %-10s %-14s waves %2d  careful %d stars %2d leaks w%2d  casual %d stars %2d leaks w%2d  %5d ms" % [
			n, level.key(), level.map.id, level.wave_set().waves.size(),
			careful_stars, careful.game.sim.leaks, careful.game.sim.runner.wave_index + 1,
			casual_stars, casual.game.sim.leaks, casual.game.sim.runner.wave_index + 1,
			Time.get_ticks_msec() - started])
	quit()
