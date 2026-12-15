extends SceneTree
## Finds, for each generated Rolling Towers level, the enemy hit point scale at
## which the casual bot (no sliding) stops winning, and prints them as
## BOT_CAPACITY lines.
## Run: godot --headless --path . -s res://tools/rt_calibrate.gd -- [first] [last]
## Levels are numbered from 1. Run ranges in parallel and paste the joined
## values into RtLevelMaker.BOT_CAPACITY, then rebuild the data.

const DIR: String = "res://games/rolling_towers/data/"
const LOW: float = 0.1
const HIGH: float = 4.0
const STEPS: int = 8


func _init() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var maker: RtLevelMaker = RtLevelMaker.new(DIR)
	var towers: RtTowerSet = load(DIR + "towers.tres")
	var first: int = int(args[0]) if args.size() > 0 else 1
	var last: int = int(args[1]) if args.size() > 1 else maker.level_count()
	for n: int in range(first - 1, last):
		if RtLevelMaker.ANCHORS.has(n):
			print("capacity %d 0.0" % (n + 1))
			continue
		var level: TdLevel = maker.make_level(n)
		var low: float = LOW
		var high: float = HIGH
		for i: int in STEPS:
			var mid: float = sqrt(low * high)
			level.waves = maker.make_waves(n, mid)
			if RtBot.new(towers, level, false).run() > 0:
				low = mid
			else:
				high = mid
		print("capacity %d %.3f" % [n + 1, low])
	quit()
