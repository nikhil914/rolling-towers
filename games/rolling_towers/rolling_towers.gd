extends Node2D
## Rolling Towers play scene. Builds the level from data and forwards touch input to RtGame.

const GAME_ID: String = "rolling_towers"
const LEVELS_SCENE: String = "res://games/rolling_towers/main.tscn"
const MAP_SIZE: Vector2 = Vector2(1920, 900)
const TAP_SLOP: float = 24.0
const SHAKE_SECONDS: float = 0.25
const SHAKE_PIXELS: float = 10.0

enum Hint { BUY, DRAG, UPGRADE, DONE }

@export var tower_set: RtTowerSet = preload("res://games/rolling_towers/data/towers.tres")

var game: RtGame
var level_list: TdLevelList
var level: TdLevel
var wave_set: TdWaveSet
var map_def: TdMapDef
var speed: float = 1.0
var paused: bool = false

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
var _speed_button: Button
var _buy_buttons: Array[Button] = []
## Towers this level lets the player build, in shop order.
var _shop: Array[TdTowerDef] = []
var _select_box: HBoxContainer
var _upgrade_button: Button
var _motor_button: Button
var _sell_button: Button
var _coach: UiCoach
## Pass "-- --debug-hud" on the command line to show frame and entity counts.
const DEBUG_HUD_ARG: String = "--debug-hud"
var _debug_label: Label
var _ghost: Node2D
var _overlay: Control
var _report: TdLossReport
var _mat: TdMatView
var _fx: FxLayer
var _hud_fx: FxLayer
var _ghost_tween: Tween

var _accumulator: float = 0.0
var _drag_index: int = -1
var _drag_tower: RailTower
var _press_point: Vector2 = Vector2.ZERO
var _press_moved: bool = false
var _selected: RailTower
var _buy_def: TdTowerDef
var _buy_point: Vector2 = Vector2.INF
## A tower picked with a tap on its button, waiting for a tap on the board.
var _armed: TdTowerDef
## True while a buy started on the board from an armed tower, not from a drag.
var _tap_buy: bool = false
var _touch_frame: int = -1
var _access: TdAccessLayer
var _hint: Hint = Hint.DONE
var _shake_left: float = 0.0
var _fx_rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _world_origin: Vector2 = Vector2.ZERO


func _ready() -> void:
	level_list = load("res://games/rolling_towers/data/levels.tres") as TdLevelList
	_world = Node2D.new()
	add_child(_world)
	_hud = CanvasLayer.new()
	add_child(_hud)
	get_viewport().size_changed.connect(_fit_world)
	_start(LevelSession.index)


func _start(index: int) -> void:
	LevelSession.index = index
	level = level_list.levels[index]
	wave_set = level.wave_set()
	map_def = level.map
	_shop.clear()
	for def: TdTowerDef in tower_set.towers:
		if level.allows_tower(def.id):
			_shop.append(def)
	for child: Node in _world.get_children():
		child.queue_free()
	for child: Node in _hud.get_children():
		child.queue_free()
	_rail_nodes.clear()
	_tower_nodes.clear()
	_buy_buttons.clear()
	_overlay = null
	_drag_index = -1
	_drag_tower = null
	_selected = null
	_buy_def = null
	_armed = null
	_tap_buy = false
	_accumulator = 0.0
	_shake_left = 0.0
	paused = false
	speed = 1.0
	game = RtGame.new(tower_set, wave_set, map_def, int(Time.get_unix_time_from_system()))
	game.sim.finished.connect(_on_finished)
	game.sim.enemy_leaked.connect(_on_leak)
	_report = TdLossReport.new()
	game.sim.enemy_leaked.connect(func(e: TdEnemy) -> void: _report.record_leak(e.path_index, 1))
	game.sim.wave_started.connect(_on_wave_started)
	_hint = Hint.DONE if Save.store.is_tutorial_done(GAME_ID) else Hint.BUY
	Save.store.set_last_played(GAME_ID, index)
	_build_map()
	_build_hud()
	_fit_world()
	_apply_time_scale()


func _exit_tree() -> void:
	Engine.time_scale = 1.0


func handle_back() -> bool:
	if _armed != null and _overlay == null:
		_armed = null
		return true
	if _overlay != null:
		Router.goto(LEVELS_SCENE)
	else:
		_set_paused(true)
	return true


func _fit_world() -> void:
	var view: Vector2 = get_viewport_rect().size
	var play_height: float = view.y - _bar_height()
	_world_origin = Vector2((view.x - MAP_SIZE.x) * 0.5, maxf((play_height - MAP_SIZE.y) * 0.5, 0.0))
	_world.position = _world_origin


func _build_map() -> void:
	var mat: TdMatView = TdMatView.new()
	_mat = mat
	mat.rect = Rect2(Vector2.ZERO, MAP_SIZE)
	mat.paths = map_def.paths
	for curve: Curve2D in game.rails:
		mat.tracks.append(curve)
	_world.add_child(mat)
	for i: int in map_def.rails.size():
		var rail: Path2D = Path2D.new()
		rail.curve = game.rails[i]
		_world.add_child(rail)
		_rail_nodes.append(rail)
	_entities = TdEntityView.new()
	_world.add_child(_entities)
	_entities.bind(game.sim)
	_fx = FxLayer.new()
	_world.add_child(_fx)
	game.sim.enemy_killed.connect(_on_enemy_killed)
	_ghost = TdTowerView.new()
	_ghost.visible = false
	_world.add_child(_ghost)


func _outlined(l: Label) -> Label:
	l.theme = UI.make_theme()
	l.add_theme_constant_override("outline_size", int(UI.px(3.0)))
	l.add_theme_color_override("font_outline_color", UI.color(&"bg"))
	return l


func _bar_height() -> float:
	return UI.min_touch() + UI.space(2) * 2.0


func _build_hud() -> void:
	var theme: Theme = UI.make_theme()
	var top: HBoxContainer = HBoxContainer.new()
	top.theme = theme
	top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top.offset_left = UI.space(4)
	top.offset_right = -UI.space(4)
	top.offset_top = UI.space(3)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud.add_child(top)
	_top_bar = top
	top.add_child(UI.icon_button(&"pause", Strings.PAUSE, _set_paused.bind(true)))
	_speed_button = UI.button(Strings.SPEED % 1, _toggle_speed)
	_speed_button.custom_minimum_size.x = UI.min_touch() * 1.5
	top.add_child(_speed_button)
	var stats: PanelContainer = PanelContainer.new()
	stats.theme_type_variation = &"Chip"
	stats.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	stats.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(stats)
	var stat_row: HBoxContainer = HBoxContainer.new()
	stat_row.add_theme_constant_override("separation", int(UI.space(4)))
	stats.add_child(stat_row)
	_wave_label = UI.label("", &"Hud")
	_leak_label = UI.label("", &"Hud")
	_gold_label = UI.label("", &"Hud")
	for l: Label in [_wave_label, _leak_label, _gold_label]:
		l.accessibility_live = DisplayServer.LIVE_POLITE
		stat_row.add_child(l)
	var spacer: Control = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(spacer)
	_next_button = UI.button(Strings.START_WAVE % 0, func() -> void: game.sim.start_next_wave(), true)
	top.add_child(_next_button)

	var bar: PanelContainer = PanelContainer.new()
	bar.theme = theme
	bar.theme_type_variation = &"Bar"
	bar.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bar.offset_top = -_bar_height()
	_hud.add_child(bar)
	_bottom_bar = bar
	var row: HBoxContainer = HBoxContainer.new()
	bar.add_child(row)
	for def: TdTowerDef in _shop:
		var b: Button = UI.button(Strings.PRICE % [def.display_name, def.cost], func() -> void: pass)
		b.custom_minimum_size = Vector2(UI.px(100.0), UI.min_touch())
		var swatch: ColorRect = ColorRect.new()
		swatch.color = def.color
		swatch.mouse_filter = Control.MOUSE_FILTER_IGNORE
		swatch.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
		swatch.offset_top = -UI.px(4.0)
		b.add_child(swatch)
		b.accessibility_description = Strings.BUY_A11Y
		b.button_down.connect(_begin_buy.bind(def))
		b.pressed.connect(_arm.bind(def))
		row.add_child(b)
		_buy_buttons.append(b)
	row.add_child(VSeparator.new())
	var bar_spacer: Control = Control.new()
	bar_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(bar_spacer)
	_select_box = HBoxContainer.new()
	_select_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_select_box.alignment = BoxContainer.ALIGNMENT_END
	row.add_child(_select_box)
	_upgrade_button = UI.button(Strings.UPGRADE % 0, _upgrade_selected, true)
	_motor_button = UI.button(Strings.MOTOR % 0, _motor_selected)
	_sell_button = UI.button(Strings.SELL % 0, _sell_selected)
	for b: Button in [_upgrade_button, _motor_button, _sell_button]:
		b.custom_minimum_size = Vector2(UI.px(83.0), UI.min_touch())
		_select_box.add_child(b)

	_access = TdAccessLayer.new()
	_access.chosen.connect(_on_access_chosen)
	_access.nudged.connect(_on_access_nudged)
	_hud.add_child(_access)

	_coach = UiCoach.new()
	_hud.add_child(_coach)

	if OS.is_debug_build() and OS.get_cmdline_user_args().has(DEBUG_HUD_ARG):
		_debug_label = _outlined(UI.label("", &"Caption"))
		_debug_label.position = Vector2(UI.space(4), UI.min_touch() + UI.space(4) * 2.0)
		_hud.add_child(_debug_label)


func _process(delta: float) -> void:
	if not paused:
		_accumulator += delta
		var steps: int = 0
		while _accumulator >= TdSim.STEP and steps < 8:
			game.step(TdSim.STEP)
			_accumulator -= TdSim.STEP
			steps += 1
		if steps == 8:
			_accumulator = 0.0
	_update_shake(delta)
	_sync_towers()
	_update_hud()


func _update_shake(delta: float) -> void:
	if _shake_left <= 0.0:
		return
	_shake_left -= delta / maxf(Engine.time_scale, 0.01)
	var strength: float = UI.motion(SHAKE_PIXELS) * maxf(_shake_left / SHAKE_SECONDS, 0.0)
	_world.position = _world_origin + Vector2(_fx_rng.randf_range(-1, 1), _fx_rng.randf_range(-1, 1)) * strength


func _sync_towers() -> void:
	for tower: TdTower in _tower_nodes.keys():
		if not game.towers.has(tower):
			(_tower_nodes[tower] as Node).queue_free()
			_tower_nodes.erase(tower)
	for tower: RailTower in game.towers:
		var follow: PathFollow2D = _tower_nodes.get(tower)
		if follow == null:
			follow = PathFollow2D.new()
			follow.rotates = false
			follow.loop = false
			var view: TdTowerView = TdTowerView.new()
			view.tower = tower
			view.pop()
			follow.add_child(view)
			_rail_nodes[tower.rail].add_child(follow)
			_tower_nodes[tower] = follow
		follow.progress = tower.offset
		follow.get_child(0).set("show_range", tower == _selected)


func _update_hud() -> void:
	var sim: TdSim = game.sim
	var runner: TdWaveRunner = sim.runner
	_wave_label.text = Strings.WAVE % [runner.wave_index + 1, runner.wave_count()]
	_leak_label.text = Strings.LEAKS % [sim.leaks, wave_set.leak_limit]
	_gold_label.text = Strings.GOLD % sim.gold
	var countdown: float = runner.seconds_to_next_wave(sim.time)
	_next_button.visible = countdown > 0.0 and not sim.is_over()
	_next_button.text = Strings.START_WAVE % ceili(countdown)
	for i: int in _buy_buttons.size():
		_buy_buttons[i].disabled = _shop[i].cost > sim.gold
		var look: StringName = &"PrimaryButton" if _shop[i] == _armed else &""
		if _buy_buttons[i].theme_type_variation != look:
			_buy_buttons[i].theme_type_variation = look
	_sync_access()
	_select_box.visible = _selected != null
	if _selected != null:
		var cost: int = _selected.next_upgrade_cost()
		_upgrade_button.text = Strings.UPGRADE % cost if cost >= 0 else Strings.MAX_LEVEL
		_upgrade_button.disabled = cost < 0 or cost > sim.gold
		_motor_button.text = Strings.MOTOR % tower_set.motor_cost if not _selected.motor else Strings.MOTOR_FITTED
		_motor_button.disabled = _selected.motor or tower_set.motor_cost > sim.gold
		_sell_button.text = Strings.SELL % _selected.sell_value(tower_set.sell_ratio)
	_update_coach()
	if _debug_label != null:
		_debug_label.text = "FPS %d  enemies %d  shots %d  time x%.2f" % [Engine.get_frames_per_second(), sim.enemies.size(), sim.projectiles.size(), Engine.time_scale]


## One pointing hint at a time on the first run: buy, slide, upgrade.
func _update_coach() -> void:
	if _armed != null and _overlay == null and _buy_def == null:
		_coach.say(Strings.RT_ARMED_LINE % _armed.display_name)
		return
	if _hint == Hint.DONE and level.note != "" and _overlay == null and _buy_def == null and _drag_tower == null and game.sim.runner.wave_index == 0 and not game.sim.runner.started:
		_coach.say(level.note)
		return
	if _hint == Hint.DONE or _overlay != null or _buy_def != null or _drag_tower != null:
		_coach.clear()
		return
	var world_xform: Transform2D = _world.get_global_transform_with_canvas()
	match _hint:
		Hint.BUY:
			var rail: Curve2D = game.rails[0]
			_coach.drag(_buy_buttons[0].get_global_rect().get_center(), world_xform * rail.sample_baked(rail.get_baked_length() * 0.5), Strings.RT_HINT_BUY)
		Hint.DRAG, Hint.UPGRADE:
			if game.towers.is_empty():
				_coach.clear()
				return
			var tower: RailTower = game.towers[0]
			var curve: Curve2D = game.rails[tower.rail]
			var at: Vector2 = world_xform * curve.sample_baked(tower.offset)
			if _hint == Hint.DRAG:
				var reach: float = UI.px(60.0)
				var ahead: float = tower.offset + reach if tower.offset + reach <= curve.get_baked_length() else tower.offset - reach
				_coach.drag(at, world_xform * curve.sample_baked(ahead), Strings.RT_HINT_DRAG)
			elif _selected == tower:
				_coach.tap(_upgrade_button.get_global_rect().get_center(), Strings.RT_HINT_UPGRADE)
			else:
				_coach.tap(at, Strings.RT_HINT_UPGRADE)


func _advance_hint(done: Hint) -> void:
	if _hint == done:
		_hint = (done + 1) as Hint
		if _hint == Hint.DONE:
			_finish_hints()


func _finish_hints() -> void:
	_hint = Hint.DONE
	Save.store.set_tutorial_done(GAME_ID)
	Save.write()


func _on_wave_started(index: int) -> void:
	if index >= 1 and _hint != Hint.DONE:
		_finish_hints()


func _on_leak(_enemy: TdEnemy) -> void:
	Audio.play_sfx("leak")
	Audio.haptic(&"thud")
	_shake_left = SHAKE_SECONDS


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
	if game.sim.is_over() or paused:
		return
	if event is InputEventScreenTouch:
		var touch: InputEventScreenTouch = event
		_touch_frame = Engine.get_process_frames()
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
	if _over_hud(screen_pos) or _drag_index != -1:
		return
	if _armed != null:
		_buy_def = _armed
		_buy_point = Vector2.INF
		_tap_buy = true
		_drag_index = index
		_press_point = screen_pos
		_ghost.set("tower", RailTower.new(_armed, 0, 0.0, 0.0, 1.0))
		_ghost.set("show_range", true)
		_update_ghost(_to_world(screen_pos))
		_apply_time_scale()
		return
	var point: Vector2 = _to_world(screen_pos)
	_drag_index = index
	_press_point = screen_pos
	_press_moved = false
	var tower: RailTower = game.grab(point, UI.dp(self, tower_set.grab_dp), UI.dp(self, tower_set.rail_grab_dp))
	if tower != null:
		_drag_tower = tower
		Audio.play_sfx("pickup")
		Audio.haptic(&"tick")
		_selected = tower
	_apply_time_scale()


func _on_drag(index: int, screen_pos: Vector2) -> void:
	if _buy_def != null and _drag_index == -1:
		_drag_index = index
	if index != _drag_index:
		return
	if screen_pos.distance_to(_press_point) > TAP_SLOP:
		_press_moved = true
	var point: Vector2 = _to_world(screen_pos) if _tap_buy else _lifted(_to_world(screen_pos))
	if _buy_def != null:
		_update_ghost(point)
	elif _drag_tower != null and _press_moved:
		game.drag_to(_drag_tower, point)


func _on_release(index: int) -> void:
	if index != _drag_index and not (_buy_def != null and _drag_index == -1):
		return
	if _buy_def != null:
		_finish_buy()
	elif _drag_tower != null:
		if _press_moved:
			_advance_hint(Hint.DRAG)
			Audio.play_sfx("land")
		game.release(_drag_tower)
		_drag_tower = null
	elif not _press_moved:
		_selected = null
	_drag_index = -1
	_apply_time_scale()


func _begin_buy(def: TdTowerDef) -> void:
	if def.cost > game.sim.gold or _drag_tower != null:
		return
	_buy_def = def
	_buy_point = Vector2.INF
	_selected = null
	_ghost.set("tower", RailTower.new(def, 0, 0.0, 0.0, 1.0))
	_ghost.set("show_range", true)
	_apply_time_scale()


func _update_ghost(point: Vector2) -> void:
	if _ghost_tween != null:
		_ghost_tween.kill()
		_ghost_tween = null
	var hit: Array = game.nearest_rail(point, UI.dp(self, tower_set.rail_grab_dp) * 3.0)
	_ghost.visible = true
	if hit.is_empty():
		_ghost.position = point
		_ghost.modulate = UI.board().invalid
		_ghost.set("blocked", true)
		_buy_point = Vector2.INF
		return
	var rail: int = hit[0]
	var off: float = hit[1]
	_ghost.position = game.rails[rail].sample_baked(off)
	var ok: bool = game.can_place(_buy_def, rail, off)
	_ghost.modulate = UI.board().valid if ok else UI.board().invalid
	_ghost.set("blocked", not ok)
	_buy_point = Vector2(rail, off) if ok else Vector2.INF


func _finish_buy() -> void:
	if _buy_point != Vector2.INF:
		var tower: RailTower = game.buy(_buy_def, int(_buy_point.x), _buy_point.y)
		if tower != null:
			Audio.play_sfx("place")
			Audio.haptic(&"tick")
			_puff(game.rails[tower.rail].sample_baked(tower.offset))
			_selected = tower
			_armed = null
			_advance_hint(Hint.BUY)
		_ghost.visible = false
	elif _ghost.visible:
		_reject_ghost()
	_buy_def = null
	_buy_point = Vector2.INF
	_tap_buy = false


## A tap (or key press, or screen reader action) on a tower button picks that
## tower; the next tap on the board places it. A second tap puts it back.
func _arm(def: TdTowerDef) -> void:
	_buy_def = null
	_buy_point = Vector2.INF
	_tap_buy = false
	if _armed == def or def.cost > game.sim.gold:
		_armed = null
		_apply_time_scale()
		return
	_armed = def
	_selected = null
	_ghost.visible = false
	Audio.play_sfx("pickup")
	Audio.haptic(&"tick")
	_apply_time_scale()
	if Engine.get_process_frames() != _touch_frame:
		_sync_access()
		_access.focus_first()


## Keyboard and screen reader targets: free spots while a tower is picked,
## otherwise the towers on the board.
func _sync_access() -> void:
	if _access == null:
		return
	var xform: Transform2D = _world.get_global_transform_with_canvas()
	var targets: Array[Dictionary] = []
	if game.sim.is_over() or _overlay != null:
		_access.sync(targets)
		return
	if _armed != null:
		var per_rail: Dictionary = {}
		for spot: Vector2 in game.place_spots(_armed):
			var rail: int = int(spot.x)
			per_rail[rail] = int(per_rail.get(rail, 0)) + 1
			targets.append({"at": xform * game.rails[rail].sample_baked(spot.y), "name": Strings.RT_SPOT_A11Y % [_armed.display_name, rail + 1, per_rail[rail]]})
	else:
		for tower: RailTower in game.towers:
			targets.append({"at": xform * tower.position, "name": Strings.RT_TOWER_A11Y % [tower.def.display_name, tower.level + 1, tower.rail + 1], "slides": true})
	_access.sync(targets)


func _on_access_chosen(index: int) -> void:
	if _armed != null:
		var spots: Array[Vector2] = game.place_spots(_armed)
		if index >= spots.size():
			return
		var tower: RailTower = game.buy(_armed, int(spots[index].x), spots[index].y)
		if tower == null:
			return
		Audio.play_sfx("place")
		Audio.haptic(&"tick")
		_puff(game.rails[tower.rail].sample_baked(tower.offset))
		_armed = null
		_selected = tower
		_advance_hint(Hint.BUY)
		_sync_access()
		_access.focus_index(game.towers.find(tower))
	elif index < game.towers.size():
		_selected = game.towers[index]
		Audio.play_sfx("tap")


func _on_access_nudged(index: int, direction: int) -> void:
	if _armed != null or index >= game.towers.size():
		return
	var tower: RailTower = game.towers[index]
	_selected = tower
	game.nudge(tower, direction * tower_set.min_spacing * 0.5)
	_advance_hint(Hint.DRAG)



func _view_of(tower: TdTower) -> TdTowerView:
	var node: Node = _tower_nodes.get(tower)
	if node == null:
		return null
	return (node if node is TdTowerView else node.get_child(0)) as TdTowerView


## Shakes the ghost where it was dropped, then fades it out.
func _reject_ghost() -> void:
	_ghost.bonk()
	Audio.play_sfx("invalid")
	Audio.haptic(&"double")
	if _ghost_tween != null:
		_ghost_tween.kill()
	_ghost_tween = create_tween()
	_ghost_tween.tween_property(_ghost, "modulate:a", 0.0, UI.tokens().piece_bonk_seconds)
	_ghost_tween.tween_callback(func() -> void: _ghost.visible = false)


func _on_enemy_killed(enemy: TdEnemy) -> void:
	Audio.play_sfx("kill")
	_fx.burst(enemy.position, 6, enemy.def.color, 90.0, 3.0, 0.45)


func _puff(at: Vector2) -> void:
	_fx.burst(at, 8, UI.board().path, 70.0, 4.0, 0.5)


## Confetti from the top of the screen in the game's accent colours.
func _confetti() -> void:
	if _hud_fx == null or not is_instance_valid(_hud_fx):
		_hud_fx = FxLayer.new(Vector2(0, UI.px(260.0)))
		_hud.add_child(_hud_fx)
	var width: float = get_viewport_rect().size.x
	var colours: Array[Color] = [UI.color(&"accent"), UI.color(&"primary"), UI.color(&"success")]
	for i: int in 5:
		_hud_fx.burst(Vector2(width * (0.1 + 0.2 * i), 0.0), 8, colours[i % colours.size()], 220.0, 5.0, 1.2, Vector2.DOWN, PI * 0.45)


func _celebrate() -> void:
	Audio.play_sfx("win")
	Audio.haptic(&"success")
	_confetti()
	for tower: TdTower in game.towers:
		var view: TdTowerView = _view_of(tower)
		if view != null:
			view.hop(3)


func _upgrade_selected() -> void:
	if _selected != null and game.upgrade(_selected):
		Audio.play_sfx("upgrade")
		Audio.haptic(&"tick")
		_view_of(_selected).hop()
		_advance_hint(Hint.UPGRADE)


func _motor_selected() -> void:
	if _selected != null and game.buy_motor(_selected):
		Audio.play_sfx("upgrade")
		Audio.haptic(&"tick")


func _sell_selected() -> void:
	if _selected != null:
		game.sell(_selected)
		Audio.play_sfx("sell")
		_selected = null


func _toggle_speed() -> void:
	speed = 2.0 if speed < 2.0 else 1.0
	_speed_button.text = Strings.SPEED % int(speed)
	_apply_time_scale()


func _apply_time_scale() -> void:
	var slow: bool = bool(Save.store.get_setting("slow_motion")) and (_drag_tower != null or _buy_def != null)
	Engine.time_scale = speed * (tower_set.slow_motion_scale if slow else 1.0)


func _over_hud(screen_pos: Vector2) -> bool:
	if _overlay != null or _bottom_bar.get_global_rect().has_point(screen_pos):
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


func _set_paused(on: bool) -> void:
	if game.sim.is_over():
		return
	paused = on
	if _drag_tower != null:
		game.release(_drag_tower)
		_drag_tower = null
	_drag_index = -1
	_buy_def = null
	_armed = null
	_tap_buy = false
	_ghost.visible = false
	if on:
		Engine.time_scale = 1.0
		_show_overlay(Strings.PAUSED, [], [[Strings.RESUME, _set_paused.bind(false)], [Strings.RETRY, _retry], [Strings.LEVELS, Router.goto.bind(LEVELS_SCENE)]])
	else:
		_close_overlay()
		_apply_time_scale()


func _on_finished(won: bool) -> void:
	Engine.time_scale = 1.0
	if won:
		_celebrate()
	else:
		Audio.play_sfx("lose")
	var stars: int = TdStars.from_leaks(game.sim.leaks, wave_set.star_leak_limits) if won else 0
	var coins: int = stars * wave_set.coins_per_star
	var map_stars: Dictionary = Save.store.get_game_value(GAME_ID, "map_stars", {})
	if won:
		Economy.add(coins)
		map_stars[level.key()] = maxi(int(map_stars.get(level.key(), 0)), stars)
		Save.store.set_game_value(GAME_ID, "map_stars", map_stars)
	Save.store.record_result(GAME_ID, game.sim.kills, TdLevelList.total_stars(map_stars))
	Save.write()
	var lines: PackedStringArray = [Strings.RT_RESULT_LINE % [game.sim.leaks, game.sim.kills]]
	if coins > 0:
		lines.append(Strings.COINS_GAINED % coins)
	if not won and _report.worst_path() != -1:
		_mat.highlight_path = _report.worst_path()
		lines.insert(0, Strings.LOST_ON_PATH if map_def.paths.size() > 1 else Strings.LOST_ON_ONLY_PATH)
	var buttons: Array = [[Strings.RETRY, _retry]]
	var next: int = LevelSession.index + 1
	if won and next < level_list.levels.size() and level_list.is_unlocked(next, map_stars):
		buttons.push_front([Strings.NEXT_MAP, _start.bind(next)])
	buttons.append([Strings.LEVELS, Router.goto.bind(LEVELS_SCENE)])
	_show_overlay(Strings.RT_WON if won else Strings.RT_LOST, lines, buttons, stars if won else -1, &"Success" if won else &"Danger")


func _show_overlay(title: String, lines: PackedStringArray, buttons: Array, stars: int = -1, tone: StringName = &"") -> void:
	_close_overlay()
	_overlay = UI.overlay(_hud, title, lines, buttons, stars, tone)


func _close_overlay() -> void:
	if _overlay != null:
		(_overlay as UiSheet).close()
		_overlay = null


func _retry() -> void:
	_start(LevelSession.index)
