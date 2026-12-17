extends GutTest
## Slow: a test bot plays every Rolling Towers level to the end.
## Run with: godot --headless -s addons/gut/gut_cmdln.gd -gdir=res://tests/balance -gexit

var list: TdLevelList = load("res://games/rolling_towers/data/levels.tres") as TdLevelList
var towers: RtTowerSet = load("res://games/rolling_towers/data/towers.tres") as RtTowerSet


func test_every_level_can_be_won() -> void:
	for i: int in list.levels.size():
		var stars: int = RtBot.new(towers, list.levels[i], true).run()
		assert_gt(stars, 0, "level %d" % (i + 1))


func test_casual_play_clears_the_first_chapter() -> void:
	for i: int in list.chapter_size:
		var stars: int = RtBot.new(towers, list.levels[i], false).run()
		assert_gt(stars, 0, "level %d" % (i + 1))
