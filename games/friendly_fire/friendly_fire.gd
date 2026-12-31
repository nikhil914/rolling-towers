extends Node2D
## Friendly Fire Defense play scene. Builds the level from data and forwards touch input to FfGame.

const GAME_ID: String = "friendly_fire"
const LEVELS_SCENE: String = "res://games/friendly_fire/main.tscn"
const MAP_SIZE: Vector2 = Vector2(1920, 900)
const SHAKE_SECONDS: float = 0.25
const SHAKE_PIXELS: float = 10.0

@export var config: FfConfig = preload("res://games/friendly_fire/data/config.tres")
@export var levels: TdLevelList = preload("res://games/friendly_fire/data/levels.tres")

var game: FfGame
var wave_set: TdWaveSet
var map_def: TdMapDef
var speed: float = 1.0
var paused: bool = false

var _world: Node2D
var _board: Node2D
var _towers_layer: Node2D
var _tower_nodes: Dictionary = {}
var _entities: TdEntityView
var _hud: CanvasLayer
var _top_bar: Control
var _bottom_bar: Control
var _wave_label: Label
var _base_label: Label
var _gold_label: Label
var _next_button: Button
var _speed_button: Button
var _buy_buttons: Array[Button] = []
var _wall_button: Button
var _select_box: HBoxContainer
var _upgrade_button: Button
var _sell_button: Button
var _coach: UiCoach
var _teaching: bool = false
## Pass "-- --debug-hud" on the command line to show frame and entity counts.
const DEBUG_HUD_ARG: String = "--debug-hud"
var _debug_label: Label
var _ghost: TdTowerView
var _overlay: Control
var _report: TdLossReport
var _highlight_base: bool = false
var _mat: TdMatView
var _fx: FxLayer
var _hud_fx: FxLayer
var _ghost_tween: Tween

var _accumulator: float = 0.0
var _selected: FfTower
var _buy_def: TdTowerDef
var _buying_wall: bool = false
var _drag_index: int = -1
var _ghost_point: Vector2 = Vector2.INF
var _ghost_spot: int = -1
## A tower or wall picked with a tap on its button, waiting for a tap on the board.
var _armed_def: TdTowerDef
var _armed_wall: bool = false
var _touch_frame: int = -1
var _access: TdAccessLayer
var _preview: Array[Dictionary] = []
var _shake_left: float = 0.0
var _fx_rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _world_origin: Vector2 = Vector2.ZERO


func _ready() -> void:
	_world = Node2D.new()
	add_child(_world)
	_hud = CanvasLayer.new()
	add_child(_hud)
	get_viewport().size_changed.connect(_fit_world)
	_start(LevelSession.index)


func _start(index: int) -> void:
	LevelSession.index = index
	var level: TdLevel = levels.levels[index]
	wave_set = level.waves
	map_def = level.map
	for child: Node in _world.get_children():
		child.queue_free()
	for child: Node in _hud.get_children():
		child.queue_free()
	_tower_nodes.clear()
	_buy_buttons.clear()
	_overlay = null
	_selected = null
	_highlight_base = false
	_armed_def = null
	_armed_wall = false
	_cancel_buy()
	_accumulator = 0.0
	_shake_left = 0.0
	paused = false
	speed = 1.0
	game = FfGame.new(config, wave_set, map_def, int(Time.get_unix_time_from_system()))
	game.sim.bounds = Rect2(Vector2.ZERO, MAP_SIZE).grow(120.0)
	game.sim.finished.connect(_on_finished)
	game.base_damaged.connect(_on_base_damaged)
	_report = TdLossReport.new()
	game.sim.enemy_leaked.connect(func(e: TdEnemy) -> void: _report.record_leak(e.path_index, e.def.base_damage))
	game.sim.obstacle_hit.connect(func(o: TdObstacle, _p: TdProjectile) -> void:
		if o.kind == TdObstacle.Kind.BASE:
			_report.record_stray(config.stray_base_damage))
	game.tower_stunned.connect(func(_t: FfTower) -> void: Audio.play_sfx("stun"))
	_teaching = not Save.store.is_tutorial_done(GAME_ID)
	Save.store.set_last_played(GAME_ID, index)
	game.sim.wave_started.connect(func(wave: int) -> void:
		if wave >= 1 and _teaching:
			_finish_teaching())
	_build_map()
	_build_hud()
	_fit_world()
	_apply_time_scale()


func _exit_tree() -> void:
	Engine.time_scale = 1.0


func handle_back() -> bool:
	if (_armed_def != null or _armed_wall) and _overlay == null:
		_disarm()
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
	_world.add_child(mat)
	_board = Node2D.new()
	_board.draw.connect(_draw_board)
	_board.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_world.add_child(_board)
	_towers_layer = Node2D.new()
	_world.add_child(_towers_layer)
	_entities = TdEntityView.new()
	_world.add_child(_entities)
	_entities.bind(game.sim)
	_fx = FxLayer.new()
	_world.add_child(_fx)
	game.sim.enemy_killed.connect(_on_enemy_killed)
	_ghost = TdTowerView.new()
	_ghost.visible = false
	_world.add_child(_ghost)


## A flat oval shadow under a picture's lower edge.
func _draw_foot_shadow(at: Vector2, half: float, color: Color) -> void:
	_board.draw_set_transform(at + Vector2(0, half * 0.7), 0.0, Vector2(1.0, 0.4))
	_board.draw_circle(Vector2.ZERO, half, color)
	_board.draw_set_transform(Vector2.ZERO)


func _draw_board() -> void:
	var b: UiBoardPalette = UI.board()
	var font: Font = UI.make_theme().default_font
	for i: int in map_def.spots.size():
		var color: Color = b.spot_taken if game.spot_taken(i) else b.spot
		if i == _ghost_spot:
			color = b.spot_hover
		_board.draw_circle(map_def.spots[i], config.tower_radius + 12.0, color)
		_board.draw_arc(map_def.spots[i], config.tower_radius + 12.0, 0.0, TAU, 32, Color(color, color.a * 1.5), 3.0, true)
	var base: TdObstacle = game.base
	var base_rect: Rect2 = Rect2(base.position - Vector2.ONE * base.radius, Vector2.ONE * base.radius * 2.0)
	if config.base_sprite != null:
		_draw_foot_shadow(base.position, base.radius * config.base_sprite_scale, b.shadow)
		_board.draw_texture_rect(config.base_sprite, base_rect.grow(base.radius * (config.base_sprite_scale - 1.0)), false)
	else:
		_board.draw_rect(base_rect.grow(-2.0).grow_individual(0, 0, 0, 6.0), b.shadow)
		_board.draw_rect(base_rect, b.base)
		_board.draw_rect(base_rect, b.base_edge, false, 6.0)
	if _highlight_base:
		var pulse: float = 0.5 + 0.5 * sin(Time.get_ticks_msec() / 1000.0 * TAU)
		_board.draw_rect(base_rect.grow(UI.px(4.0) + UI.motion(UI.px(4.0)) * pulse), UI.color(&"danger"), false, UI.px(2.0))
	var label_at: Vector2 = base.position + (config.base_label_offset if config.base_sprite != null else Vector2.ZERO)
	_board.draw_string(font, label_at + Vector2(-base.radius, UI.font_px(&"Hud") * 0.35), str(game.base_hp), HORIZONTAL_ALIGNMENT_CENTER, base.radius * 2.0, UI.font_px(&"Hud"), b.base_text)
	for wall: TdObstacle in game.walls:
		var r: float = wall.radius
		var wall_rect: Rect2 = Rect2(wall.position - Vector2(r, r), Vector2(r, r) * 2.0)
		if config.wall_sprite != null:
			_draw_foot_shadow(wall.position, r, b.shadow)
			_board.draw_texture_rect(config.wall_sprite, wall_rect, false)
		else:
			_board.draw_rect(Rect2(wall_rect.position + Vector2(0, 5), wall_rect.size), b.shadow)
			_board.draw_rect(wall_rect, b.wall)
			_board.draw_rect(wall_rect, b.piece_edge, false, 3.0)
		for k: int in wall.hp:
			_board.draw_circle(wall.position + Vector2(-r + 8.0 + 14.0 * k, -r - 10.0), 5.0, b.wall_pip)
	for line: Dictionary in _preview:
		var kind: int = int(line["kind"])
		var color: Color = _line_color(kind, b)
		_board.draw_line(line["from"], line["to"], color, 3.0 if kind == -1 else 5.0, true)
		if kind != -1:
			_board.draw_circle(line["to"], 10.0, color)


func _line_color(kind: int, b: UiBoardPalette) -> Color:
	match kind:
		TdObstacle.Kind.BASE:
			return b.line_base
		TdObstacle.Kind.TOWER:
			return b.line_tower
		TdObstacle.Kind.WALL:
			return b.line_wall
	return b.line_miss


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
	_base_label = UI.label("", &"Hud")
	_gold_label = UI.label("", &"Hud")
	for l: Label in [_wave_label, _base_label, _gold_label]:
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
	for def: TdTowerDef in config.towers:
		var b: Button = UI.button(Strings.PRICE % [def.display_name, def.cost], func() -> void: pass)
		b.custom_minimum_size = Vector2(UI.px(87.0), UI.min_touch())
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
	_wall_button = UI.button(Strings.WALL_PRICE % config.wall_cost, func() -> void: pass)
	_wall_button.custom_minimum_size = Vector2(UI.px(73.0), UI.min_touch())
	_wall_button.accessibility_description = Strings.WALL_A11Y
	_wall_button.button_down.connect(_begin_wall)
	_wall_button.pressed.connect(_arm_wall)
	row.add_child(_wall_button)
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
	_sell_button = UI.button(Strings.SELL % 0, _sell_selected)
	for b: Button in [_upgrade_button, _sell_button]:
		b.custom_minimum_size = Vector2(UI.px(83.0), UI.min_touch())
		_select_box.add_child(b)

	_access = TdAccessLayer.new()
	_access.chosen.connect(_on_access_chosen)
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
	if _shake_left > 0.0:
		_shake_left -= delta / maxf(Engine.time_scale, 0.01)
		var strength: float = UI.motion(SHAKE_PIXELS) * maxf(_shake_left / SHAKE_SECONDS, 0.0)
		_world.position = _world_origin + Vector2(_fx_rng.randf_range(-1, 1), _fx_rng.randf_range(-1, 1)) * strength
	_sync_towers()
	_update_hud()
	_board.queue_redraw()


func _sync_towers() -> void:
	for tower: TdTower in _tower_nodes.keys():
		if not game.towers.has(tower):
			(_tower_nodes[tower] as Node).queue_free()
			_tower_nodes.erase(tower)
	for tower: FfTower in game.towers:
		var view: TdTowerView = _tower_nodes.get(tower)
		if view == null:
			view = TdTowerView.new()
			view.tower = tower
			view.pop()
			view.position = tower.position
			_towers_layer.add_child(view)
			_tower_nodes[tower] = view
		view.show_range = tower == _selected


func _update_hud() -> void:
	var sim: TdSim = game.sim
	var runner: TdWaveRunner = sim.runner
	_wave_label.text = Strings.WAVE % [runner.wave_index + 1, runner.wave_count()]
	_base_label.text = Strings.BASE_HP % [game.base_hp, config.base_hp]
	_gold_label.text = Strings.GOLD % sim.gold
	var countdown: float = runner.seconds_to_next_wave(sim.time)
	_next_button.visible = countdown > 0.0 and not sim.is_over()
	_next_button.text = Strings.START_WAVE % ceili(countdown)
	for i: int in _buy_buttons.size():
		_buy_buttons[i].disabled = config.towers[i].cost > sim.gold
		_mark_armed(_buy_buttons[i], config.towers[i] == _armed_def)
	_wall_button.disabled = config.wall_cost > sim.gold
	_mark_armed(_wall_button, _armed_wall)
	_sync_access()
	_select_box.visible = _selected != null
	_update_coach()
	if _selected != null:
		var cost: int = _selected.next_upgrade_cost()
		_upgrade_button.text = Strings.UPGRADE % cost if cost >= 0 else Strings.MAX_LEVEL
		_upgrade_button.disabled = cost < 0 or cost > sim.gold
		_sell_button.text = Strings.SELL % _selected.sell_value(config.sell_ratio)
	if _debug_label != null:
		_debug_label.text = "FPS %d  enemies %d  shots %d  strays %d  time x%.2f" % [Engine.get_frames_per_second(), sim.enemies.size(), sim.projectiles.size(), sim.strays, Engine.time_scale]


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
		elif _is_buying() and (touch.index == _drag_index or _drag_index == -1):
			_finish_buy()
	elif event is InputEventScreenDrag:
		var drag: InputEventScreenDrag = event
		if _is_buying():
			if _drag_index == -1:
				_drag_index = drag.index
			if drag.index == _drag_index:
				_update_ghost(_to_world(drag.position))


func _on_press(index: int, screen_pos: Vector2) -> void:
	if _is_buying():
		_drag_index = index
		return
	if _over_hud(screen_pos):
		return
	var point: Vector2 = _to_world(screen_pos)
	if _armed_def != null or _armed_wall:
		if _armed_wall:
			_buying_wall = true
		else:
			_buy_def = _armed_def
			_ghost.tower = TdTower.new(_armed_def)
			_ghost.show_range = true
		_selected = null
		_drag_index = index
		_update_ghost(point)
		_apply_time_scale()
		return
	_selected = game.tower_at(point, UI.dp(self, config.spot_snap_dp))


func _is_buying() -> bool:
	return _buy_def != null or _buying_wall


func _begin_buy(def: TdTowerDef) -> void:
	if def.cost > game.sim.gold:
		return
	_cancel_buy()
	_buy_def = def
	_selected = null
	_ghost.tower = TdTower.new(def)
	_ghost.show_range = true
	_apply_time_scale()


func _begin_wall() -> void:
	if config.wall_cost > game.sim.gold:
		return
	_cancel_buy()
	_buying_wall = true
	_selected = null
	_apply_time_scale()


func _update_ghost(point: Vector2) -> void:
	if _ghost_tween != null:
		_ghost_tween.kill()
		_ghost_tween = null
	_ghost_point = Vector2.INF
	_ghost_spot = -1
	_preview.clear()
	if _buying_wall:
		_ghost.visible = false
		if game.can_place_wall(point):
			_ghost_point = point
		_board.queue_redraw()
		_draw_wall_ghost(point)
		return
	_ghost.visible = true
	var spot: int = game.nearest_free_spot(point, UI.dp(self, config.spot_snap_dp) * 2.0)
	if spot == -1:
		_ghost.position = point
		_ghost.modulate = UI.board().invalid
		_ghost.set("blocked", true)
		return
	_ghost_spot = spot
	_ghost.position = map_def.spots[spot]
	_ghost.modulate = UI.board().valid
	_ghost.set("blocked", false)
	_preview = game.fire_preview(map_def.spots[spot], _buy_def)


func _draw_wall_ghost(point: Vector2) -> void:
	_ghost.visible = true
	_ghost.tower = null
	_ghost.position = point
	_ghost.queue_redraw()
	_ghost.modulate = UI.board().valid if _ghost_point != Vector2.INF else UI.board().invalid
	_ghost.set("blocked", _ghost_point == Vector2.INF)
	if _ghost.get_child_count() == 0 and config.wall_sprite != null:
		var picture: Sprite2D = Sprite2D.new()
		picture.texture = config.wall_sprite
		picture.scale = Vector2.ONE * config.wall_radius * 2.0 / config.wall_sprite.get_width()
		_ghost.add_child(picture)
	elif _ghost.get_child_count() == 0:
		var block: Polygon2D = Polygon2D.new()
		var r: float = config.wall_radius
		block.polygon = PackedVector2Array([Vector2(-r, -r), Vector2(r, -r), Vector2(r, r), Vector2(-r, r)])
		block.color = UI.board().wall
		_ghost.add_child(block)


func _finish_buy() -> void:
	if _buy_def != null and _ghost_spot != -1:
		var tower: FfTower = game.buy(_buy_def, _ghost_spot)
		if tower != null:
			Audio.play_sfx("place")
			Audio.haptic(&"tick")
			_puff(tower.position)
			_selected = tower
			_disarm()
			if _teaching:
				_finish_teaching()
	elif _buying_wall and _ghost_point != Vector2.INF:
		if game.build_wall(_ghost_point) != null:
			Audio.play_sfx("place")
			Audio.haptic(&"tick")
			_disarm()
	elif _ghost.visible:
		var keep: Array[Node] = _ghost.get_children()
		_cancel_buy_state()
		_reject_ghost()
		_ghost_tween.tween_callback(func() -> void:
			for child: Node in keep:
				if is_instance_valid(child):
					child.queue_free())
		_apply_time_scale()
		return
	_cancel_buy()
	_apply_time_scale()


## First run: point from the bar to a free spot, then explain the fire lines
## while the first tower is being placed.
func _update_coach() -> void:
	if (_armed_def != null or _armed_wall) and not _is_buying() and _overlay == null and not game.sim.is_over():
		_coach.say(Strings.FF_ARMED_LINE % _armed_def.display_name if _armed_def != null else Strings.WALL_ARMED_LINE)
		return
	if not _teaching or _overlay != null or game.sim.is_over():
		_coach.clear()
		return
	if _is_buying():
		_coach.say(Strings.FF_HINT_LINES)
		return
	var spot: int = game.nearest_free_spot(map_def.spots[0], INF)
	if spot == -1:
		_coach.clear()
		return
	_coach.drag(_buy_buttons[0].get_global_rect().get_center(), _world.get_global_transform_with_canvas() * map_def.spots[spot], Strings.FF_HINT_BUY)


func _finish_teaching() -> void:
	_teaching = false
	Save.store.set_tutorial_done(GAME_ID)
	Save.write()


## A tap (or key press, or screen reader action) on a tower or wall button
## picks it; the next tap on the board places it. A second tap puts it back.
func _arm(def: TdTowerDef) -> void:
	var again: bool = _armed_def == def
	_cancel_buy()
	_disarm()
	if again or def.cost > game.sim.gold:
		return
	_armed_def = def
	_after_arm()


func _arm_wall() -> void:
	var again: bool = _armed_wall
	_cancel_buy()
	_disarm()
	if again or config.wall_cost > game.sim.gold:
		return
	_armed_wall = true
	_after_arm()


func _after_arm() -> void:
	_selected = null
	Audio.play_sfx("pickup")
	Audio.haptic(&"tick")
	_apply_time_scale()
	if Engine.get_process_frames() != _touch_frame:
		_sync_access()
		_access.focus_first()


func _disarm() -> void:
	_armed_def = null
	_armed_wall = false


func _mark_armed(b: Button, on: bool) -> void:
	var look: StringName = &"PrimaryButton" if on else &""
	if b.theme_type_variation != look:
		b.theme_type_variation = look


## Keyboard and screen reader targets: free spots while a tower is picked,
## otherwise the towers on the board. Walls are placed by touch only.
func _sync_access() -> void:
	if _access == null:
		return
	var xform: Transform2D = _world.get_global_transform_with_canvas()
	var targets: Array[Dictionary] = []
	if not game.sim.is_over() and _overlay == null:
		if _armed_def != null:
			for spot: int in game.free_spots():
				targets.append({"at": xform * map_def.spots[spot], "name": Strings.FF_SPOT_A11Y % [_armed_def.display_name, spot + 1]})
		elif not _armed_wall:
			for tower: FfTower in game.towers:
				targets.append({"at": xform * tower.position, "name": Strings.FF_TOWER_A11Y % [tower.def.display_name, tower.level + 1, tower.spot + 1]})
	_access.sync(targets)


func _on_access_chosen(index: int) -> void:
	if _armed_def != null:
		var spots: PackedInt32Array = game.free_spots()
		if index >= spots.size():
			return
		var tower: FfTower = game.buy(_armed_def, spots[index])
		if tower == null:
			return
		Audio.play_sfx("place")
		Audio.haptic(&"tick")
		_puff(tower.position)
		_disarm()
		_selected = tower
		if _teaching:
			_finish_teaching()
		_sync_access()
		_access.focus_index(game.towers.find(tower))
	elif index < game.towers.size():
		_selected = game.towers[index]
		Audio.play_sfx("tap")


func _cancel_buy_state() -> void:
	_buy_def = null
	_buying_wall = false
	_drag_index = -1
	_ghost_point = Vector2.INF
	_ghost_spot = -1
	_preview.clear()


func _cancel_buy() -> void:
	_buy_def = null
	_buying_wall = false
	_drag_index = -1
	_ghost_point = Vector2.INF
	_ghost_spot = -1
	_preview.clear()
	if _ghost != null:
		_ghost.visible = false
		for child: Node in _ghost.get_children():
			child.queue_free()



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
	var slow: bool = bool(Save.store.get_setting("slow_motion")) and _is_buying()
	Engine.time_scale = speed * (0.5 if slow else 1.0)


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


func _on_base_damaged(_hp: int) -> void:
	Audio.play_sfx("base_hit")
	Audio.haptic(&"thud")
	_shake_left = SHAKE_SECONDS


func _set_paused(on: bool) -> void:
	if game.sim.is_over():
		return
	paused = on
	_cancel_buy()
	_disarm()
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
	_cancel_buy()
	var lost_hp: int = config.base_hp - game.base_hp
	var stars: int = TdStars.from_leaks(lost_hp, wave_set.star_leak_limits) if won else 0
	var coins: int = stars * wave_set.coins_per_star
	var map_stars: Dictionary = Save.store.get_game_value(GAME_ID, "map_stars", {})
	if won:
		Economy.add(coins)
		map_stars[map_def.id] = maxi(int(map_stars.get(map_def.id, 0)), stars)
		Save.store.set_game_value(GAME_ID, "map_stars", map_stars)
	Save.store.record_result(GAME_ID, game.sim.kills, TdLevelList.total_stars(map_stars))
	Save.write()
	var lines: PackedStringArray = [Strings.FF_RESULT_LINE % [game.base_hp, config.base_hp, game.sim.strays]]
	if coins > 0:
		lines.append(Strings.COINS_GAINED % coins)
	if not won:
		match _report.cause():
			TdLossReport.Cause.OWN_FIRE:
				_highlight_base = true
				lines.insert(0, Strings.FF_LOST_OWN_FIRE % [_report.stray_damage, _report.stray_damage + _report.leak_damage()])
			TdLossReport.Cause.PATH:
				_mat.highlight_path = _report.worst_path()
				lines.insert(0, Strings.LOST_ON_PATH if map_def.paths.size() > 1 else Strings.LOST_ON_ONLY_PATH)
	var buttons: Array = [[Strings.RETRY, _retry]]
	var next: int = LevelSession.index + 1
	if won and next < levels.levels.size() and levels.is_unlocked(next, map_stars):
		buttons.push_front([Strings.NEXT_MAP, _start.bind(next)])
	buttons.append([Strings.LEVELS, Router.goto.bind(LEVELS_SCENE)])
	_show_overlay(Strings.FF_WON if won else Strings.FF_LOST, lines, buttons, stars if won else -1, &"Success" if won else &"Danger")


func _show_overlay(title: String, lines: PackedStringArray, buttons: Array, stars: int = -1, tone: StringName = &"") -> void:
	_close_overlay()
	_overlay = UI.overlay(_hud, title, lines, buttons, stars, tone)


func _close_overlay() -> void:
	if _overlay != null:
		(_overlay as UiSheet).close()
		_overlay = null


func _retry() -> void:
	_start(LevelSession.index)
