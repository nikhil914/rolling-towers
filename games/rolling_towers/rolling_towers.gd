extends Node2D
## Rolling Towers play scene. Builds the map from data and forwards touch input to RtGame.

const GAME_ID: String = "rolling_towers"
const MAP_SIZE: Vector2 = Vector2(1920, 900)
const TowerView: GDScript = preload("res://games/rolling_towers/tower_view.gd")

@export var tower_set: RtTowerSet = preload("res://games/rolling_towers/data/towers.tres")
@export var wave_set: TdWaveSet = preload("res://games/rolling_towers/data/waves_01.tres")
@export var map_def: TdMapDef = preload("res://games/rolling_towers/data/map_01.tres")

var game: RtGame
var speed: float = 1.0

var _world: Node2D
var _rail_nodes: Array[Path2D] = []
var _tower_nodes: Dictionary = {}
var _entities: TdEntityView
var _hud: CanvasLayer
var _top_bar: Control
var _bottom_bar: Control
var _wave_label: Label
var _leak_label: Label
var _gold_label: Label
var _next_button: Button
var _buy_buttons: Array[Button] = []
var _debug_label: Label
var _ghost: Node2D
var _result_panel: Control

var _accumulator: float = 0.0
var _drag_index: int = -1
var _drag_tower: RailTower
var _buy_def: TdTowerDef
var _buy_point: Vector2 = Vector2.INF
var _touches: Dictionary = {}


func _ready() -> void:
	_world = Node2D.new()
	add_child(_world)
	_hud = CanvasLayer.new()
	add_child(_hud)
	get_viewport().size_changed.connect(_fit_world)
	_start()


func _start() -> void:
	for child: Node in _world.get_children():
		child.queue_free()
	for child: Node in _hud.get_children():
		child.queue_free()
	_rail_nodes.clear()
	_tower_nodes.clear()
	_buy_buttons.clear()
	_touches.clear()
	_drag_index = -1
	_drag_tower = null
	_buy_def = null
	_accumulator = 0.0
	speed = 1.0
	game = RtGame.new(tower_set, wave_set, map_def, int(Time.get_unix_time_from_system()))
	game.sim.finished.connect(_on_finished)
	game.sim.enemy_leaked.connect(func(_e: TdEnemy) -> void: Audio.play_sfx("leak"))
	_build_map()
	_build_hud()
	_fit_world()
	_apply_time_scale()


func _exit_tree() -> void:
	Engine.time_scale = 1.0


func _fit_world() -> void:
	var view: Vector2 = get_viewport_rect().size
	var play_height: float = view.y - _bar_height()
	_world.position = Vector2((view.x - MAP_SIZE.x) * 0.5, maxf((play_height - MAP_SIZE.y) * 0.5, 0.0))


func _bar_height() -> float:
	return 180.0


func _build_map() -> void:
	var ground: Polygon2D = Polygon2D.new()
	ground.color = Color("3e5f3a")
	ground.polygon = PackedVector2Array([Vector2(-400, -200), Vector2(2320, -200), Vector2(2320, 1100), Vector2(-400, 1100)])
	_world.add_child(ground)
	for points: PackedVector2Array in map_def.paths:
		var path: Path2D = Path2D.new()
		path.curve = TdMapDef.make_curve(points)
		_world.add_child(path)
		var line: Line2D = Line2D.new()
		line.points = points
		line.width = 64.0
		line.default_color = Color("c2a477")
		line.joint_mode = Line2D.LINE_JOINT_ROUND
		path.add_child(line)
	for i: int in map_def.rails.size():
		var rail: Path2D = Path2D.new()
		rail.curve = game.rails[i]
		_world.add_child(rail)
		var line: Line2D = Line2D.new()
		line.points = map_def.rails[i]
		line.width = 16.0
		line.default_color = Color("455a64")
		line.begin_cap_mode = Line2D.LINE_CAP_ROUND
		line.end_cap_mode = Line2D.LINE_CAP_ROUND
		line.joint_mode = Line2D.LINE_JOINT_ROUND
		rail.add_child(line)
		_rail_nodes.append(rail)
	_entities = TdEntityView.new()
	_world.add_child(_entities)
	_entities.bind(game.sim)
	_ghost = TowerView.new()
	_ghost.visible = false
	_ghost.modulate = Color(1, 1, 1, 0.6)
	_world.add_child(_ghost)


func _build_hud() -> void:
	var theme: Theme = UI.make_theme()
	var top: HBoxContainer = HBoxContainer.new()
	top.theme = theme
	top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top.offset_left = 24
	top.offset_right = -24
	top.offset_top = 16
	_hud.add_child(top)
	_top_bar = top
	top.add_child(UI.button("Back", Router.goto_menu))
	_wave_label = UI.label("")
	_leak_label = UI.label("")
	_gold_label = UI.label("", UI.FONT_SIZE, UI.ACCENT)
	for l: Label in [_wave_label, _leak_label, _gold_label]:
		l.add_theme_constant_override("outline_size", 8)
		l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.7))
		top.add_child(l)
	var spacer: Control = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(spacer)
	_next_button = UI.button("Start wave", func() -> void: game.sim.start_next_wave())
	top.add_child(_next_button)

	var bar: PanelContainer = PanelContainer.new()
	bar.theme = theme
	bar.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bar.offset_top = -_bar_height()
	_hud.add_child(bar)
	_bottom_bar = bar
	var row: HBoxContainer = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	bar.add_child(row)
	for def: TdTowerDef in tower_set.towers:
		var b: Button = UI.button("%s  %d" % [def.display_name, def.cost], func() -> void: pass)
		b.custom_minimum_size = Vector2(360, 120)
		b.add_theme_color_override("font_color", def.color.lightened(0.3))
		b.button_down.connect(_begin_buy.bind(def))
		row.add_child(b)
		_buy_buttons.append(b)
	var hint: Label = UI.label("Drag a tower onto a rail. Drag towers along rails.", 28, UI.MUTED)
	row.add_child(hint)

	if OS.is_debug_build():
		_debug_label = UI.label("", 24, Color.WHITE)
		_debug_label.position = Vector2(24, 140)
		_debug_label.add_theme_constant_override("outline_size", 6)
		_debug_label.add_theme_color_override("font_outline_color", Color.BLACK)
		_hud.add_child(_debug_label)


func _process(delta: float) -> void:
	_accumulator += delta
	var steps: int = 0
	while _accumulator >= TdSim.STEP and steps < 8:
		game.step(TdSim.STEP)
		_accumulator -= TdSim.STEP
		steps += 1
	if steps == 8:
		_accumulator = 0.0
	_sync_towers()
	_update_hud()


func _sync_towers() -> void:
	for tower: RailTower in game.towers:
		var follow: PathFollow2D = _tower_nodes.get(tower)
		if follow == null:
			follow = PathFollow2D.new()
			follow.rotates = false
			follow.loop = false
			var view: Node2D = TowerView.new()
			view.set("tower", tower)
			follow.add_child(view)
			_rail_nodes[tower.rail].add_child(follow)
			_tower_nodes[tower] = follow
		follow.progress = tower.offset


func _update_hud() -> void:
	var sim: TdSim = game.sim
	var runner: TdWaveRunner = sim.runner
	_wave_label.text = "Wave %d/%d" % [runner.wave_index + 1, runner.wave_count()]
	_leak_label.text = "Leaks %d/%d" % [sim.leaks, wave_set.leak_limit]
	_gold_label.text = "Gold %d" % sim.gold
	var countdown: float = runner.seconds_to_next_wave(sim.time)
	_next_button.visible = countdown > 0.0 and not sim.is_over()
	_next_button.text = "Start wave (%d)" % ceili(countdown)
	for i: int in _buy_buttons.size():
		_buy_buttons[i].disabled = tower_set.towers[i].cost > sim.gold
	if _debug_label != null:
		_debug_label.text = "FPS %d  enemies %d  shots %d  time x%.2f" % [Engine.get_frames_per_second(), sim.enemies.size(), sim.projectiles.size(), Engine.time_scale]


func _unhandled_key_input(event: InputEvent) -> void:
	if not OS.is_debug_build() or not event.is_pressed() or event.is_echo():
		return
	var key: InputEventKey = event as InputEventKey
	match key.keycode:
		KEY_N:
			game.sim.start_next_wave()
		KEY_1:
			speed = 1.0
		KEY_2:
			speed = 2.0
		KEY_3:
			speed = 3.0
	_apply_time_scale()


func _input(event: InputEvent) -> void:
	if game.sim.is_over():
		return
	if event is InputEventScreenTouch:
		var touch: InputEventScreenTouch = event
		if touch.pressed:
			_on_press(touch.index, touch.position)
		else:
			_on_release(touch.index)
	elif event is InputEventScreenDrag:
		var drag: InputEventScreenDrag = event
		_on_drag(drag.index, drag.position)


func _on_press(index: int, screen_pos: Vector2) -> void:
	if _buy_def != null:
		_drag_index = index
		return
	if _over_hud(screen_pos):
		return
	_touches[index] = true
	var point: Vector2 = _to_world(screen_pos)
	if _drag_tower == null:
		var tower: RailTower = game.grab(point, UI.dp(self, tower_set.grab_dp), UI.dp(self, tower_set.rail_grab_dp))
		if tower != null:
			_drag_tower = tower
			_drag_index = index
			game.drag_to(tower, _lifted(point))
	_apply_time_scale()


func _on_drag(index: int, screen_pos: Vector2) -> void:
	if _buy_def != null and _drag_index == -1:
		_drag_index = index
	if index != _drag_index:
		return
	var point: Vector2 = _lifted(_to_world(screen_pos))
	if _buy_def != null:
		_update_ghost(point)
	elif _drag_tower != null:
		game.drag_to(_drag_tower, point)


func _on_release(index: int) -> void:
	_touches.erase(index)
	if index == _drag_index or (_buy_def != null and _drag_index == -1):
		if _buy_def != null:
			_finish_buy()
		elif _drag_tower != null:
			game.release(_drag_tower)
			_drag_tower = null
		_drag_index = -1
	_apply_time_scale()


func _begin_buy(def: TdTowerDef) -> void:
	if def.cost > game.sim.gold or _drag_tower != null:
		return
	_buy_def = def
	_buy_point = Vector2.INF
	_ghost.set("tower", RailTower.new(def, 0, 0.0, 0.0, 1.0))
	_ghost.set("show_range", true)
	_apply_time_scale()


func _update_ghost(point: Vector2) -> void:
	var hit: Array = game.nearest_rail(point, UI.dp(self, tower_set.rail_grab_dp) * 3.0)
	if hit.is_empty():
		_ghost.visible = true
		_ghost.position = point
		_ghost.modulate = Color(1, 0.4, 0.4, 0.5)
		_buy_point = Vector2.INF
		return
	var rail: int = hit[0]
	var off: float = hit[1]
	_ghost.visible = true
	_ghost.position = game.rails[rail].sample_baked(off)
	var ok: bool = game.can_place(_buy_def, rail, off)
	_ghost.modulate = Color(1, 1, 1, 0.7) if ok else Color(1, 0.4, 0.4, 0.5)
	_buy_point = Vector2(rail, off) if ok else Vector2.INF


func _finish_buy() -> void:
	if _buy_point != Vector2.INF:
		var tower: RailTower = game.buy(_buy_def, int(_buy_point.x), _buy_point.y)
		if tower != null:
			Audio.play_sfx("place")
			Audio.vibrate(20)
	_buy_def = null
	_ghost.visible = false
	_buy_point = Vector2.INF


func _apply_time_scale() -> void:
	var slow: bool = bool(Save.store.get_setting("slow_motion")) and (_drag_tower != null or _buy_def != null)
	Engine.time_scale = speed * (tower_set.slow_motion_scale if slow else 1.0)


func _over_hud(screen_pos: Vector2) -> bool:
	if _result_panel != null or _bottom_bar.get_global_rect().has_point(screen_pos):
		return true
	for child: Node in _top_bar.find_children("*", "Button", true, false):
		var b: Button = child as Button
		if b.visible and b.get_global_rect().has_point(screen_pos):
			return true
	return false


func _to_world(screen_pos: Vector2) -> Vector2:
	return _world.get_global_transform_with_canvas().affine_inverse() * screen_pos


func _lifted(point: Vector2) -> Vector2:
	return point - Vector2(0, UI.dp(self, tower_set.lift_dp))


func _on_finished(won: bool) -> void:
	Engine.time_scale = 1.0
	var stars: int = TdStars.from_leaks(game.sim.leaks, wave_set.star_leak_limits) if won else 0
	if won:
		Economy.add(stars * wave_set.coins_per_star)
		var map_stars: Dictionary = Save.store.get_game_value(GAME_ID, "map_stars", {})
		map_stars[map_def.id] = maxi(int(map_stars.get(map_def.id, 0)), stars)
		Save.store.set_game_value(GAME_ID, "map_stars", map_stars)
	Save.store.record_result(GAME_ID, game.sim.kills, stars)
	Save.write()
	_show_result(won, stars)


func _show_result(won: bool, stars: int) -> void:
	var panel: PanelContainer = PanelContainer.new()
	panel.theme = UI.make_theme()
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	_hud.add_child(panel)
	_result_panel = panel
	var box: VBoxContainer = VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(box)
	box.add_child(UI.label("Map cleared" if won else "Too many leaks", UI.TITLE_SIZE, UI.ACCENT))
	box.add_child(UI.label(UI.stars_text(stars)))
	box.add_child(UI.label("Leaks %d  Kills %d" % [game.sim.leaks, game.sim.kills], UI.FONT_SIZE, UI.MUTED))
	var row: HBoxContainer = HBoxContainer.new()
	box.add_child(row)
	row.add_child(UI.button("Retry", _retry))
	row.add_child(UI.button("Menu", Router.goto_menu))


func _retry() -> void:
	_result_panel = null
	_start()
