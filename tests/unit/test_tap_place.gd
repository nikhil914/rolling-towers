extends GutTest
## Tap-to-place and the keyboard and screen reader targets of both defence games.


func _scene(path: String) -> Node:
	LevelSession.index = 0
	var scene: Node = (load(path) as PackedScene).instantiate()
	add_child_autofree(scene)
	return scene


func _canvas(scene: Node, world_point: Vector2) -> Vector2:
	var world: Node2D = scene.get("_world")
	return world.get_global_transform_with_canvas() * world_point


func test_rolling_towers_keyboard_place_and_slide() -> void:
	var scene: Node = _scene("res://games/rolling_towers/play.tscn")
	await wait_frames(2)
	var game: RtGame = scene.get("game")
	game.sim.gold = 10000
	var def: TdTowerDef = scene.get("tower_set").towers[0]
	scene.call("_arm", def)
	var access: TdAccessLayer = scene.get("_access")
	assert_eq(access.count(), game.place_spots(def).size())
	access.chosen.emit(0)
	assert_eq(game.towers.size(), 1)
	assert_null(scene.get("_armed"))
	scene.call("_sync_access")
	assert_eq(access.count(), 1)
	var tower: RailTower = game.towers[0]
	var before: float = tower.target_offset
	access.nudged.emit(0, 1)
	assert_gt(tower.target_offset, before)


func test_rolling_towers_tap_button_then_board() -> void:
	var scene: Node = _scene("res://games/rolling_towers/play.tscn")
	await wait_frames(2)
	var game: RtGame = scene.get("game")
	game.sim.gold = 10000
	var def: TdTowerDef = scene.get("tower_set").towers[0]
	scene.call("_arm", def)
	scene.call("_arm", def)
	assert_null(scene.get("_armed"), "a second tap puts the tower back")
	scene.call("_arm", def)
	var target: Vector2 = Vector2.INF
	for spot: Vector2 in game.place_spots(def):
		var at: Vector2 = _canvas(scene, game.rails[int(spot.x)].sample_baked(spot.y))
		if not scene.call("_over_hud", at):
			target = at
			break
	assert_ne(target, Vector2.INF)
	scene.call("_on_press", 0, target)
	scene.call("_on_release", 0)
	assert_eq(game.towers.size(), 1)
	assert_null(scene.get("_armed"))


func test_rolling_towers_tap_off_track_stays_armed() -> void:
	var scene: Node = _scene("res://games/rolling_towers/play.tscn")
	await wait_frames(2)
	var game: RtGame = scene.get("game")
	game.sim.gold = 10000
	var def: TdTowerDef = scene.get("tower_set").towers[0]
	scene.call("_arm", def)
	var far: Vector2 = _canvas(scene, Vector2(-5000, -5000))
	scene.call("_on_press", 0, Vector2(far.x, 400.0))
	scene.call("_on_release", 0)
	assert_eq(game.towers.size(), 0)
	assert_eq(scene.get("_armed"), def)


func test_friendly_fire_keyboard_and_tap_place() -> void:
	var scene: Node = _scene("res://games/friendly_fire/play.tscn")
	await wait_frames(2)
	var game: FfGame = scene.get("game")
	game.sim.gold = 10000
	var def: TdTowerDef = scene.get("config").towers[0]
	scene.call("_arm", def)
	var access: TdAccessLayer = scene.get("_access")
	assert_eq(access.count(), game.free_spots().size())
	access.chosen.emit(0)
	assert_eq(game.towers.size(), 1)
	scene.call("_arm", def)
	var spot: int = game.free_spots()[0]
	scene.call("_on_press", 0, _canvas(scene, game.map.spots[spot]))
	scene.call("_finish_buy")
	assert_eq(game.towers.size(), 2)
	assert_null(scene.get("_armed_def"))
	scene.call("_sync_access")
	assert_eq(access.count(), 2)
	access.chosen.emit(1)
	assert_eq(scene.get("_selected"), game.towers[1])
