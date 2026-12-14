extends Control
## Tiny Island Builder play screen: the board on the left, offers and score on the right.

const GAME_ID: String = "island"
const MENU_SCENE: String = "res://games/island/main.tscn"

@export var rules: IslandRules = preload("res://games/island/data/rules.tres")
@export var hint_config: IslandHintConfig = preload("res://games/island/data/hints.tres")

var game: IslandGame
var daily: bool = false
var _seed: int = 0
var _board: IslandBoard
var _score_label: Label
var _turn_label: Label
var _flood_label: Label
var _offer_buttons: Array[Button] = []
var _offer_group: ButtonGroup
var _preview_label: Label
var _likes_label: Label
var _place_button: Button
var _selected_offer: int = -1
var _preview_cell: Vector2i = Vector2i(-1, -1)
var _overlay: Control
var _coach: UiCoach
var _fx: FxLayer
var _hint_button: Button
var _hints_used: int = 0
var _teaching: bool = false


func _ready() -> void:
	var today: int = IslandGame.daily_seed(Time.get_date_dict_from_system())
	var saved: Dictionary = IslandRunSave.load_run(Save.store, rules, today) if IslandSession.resume else {}
	IslandSession.resume = false
	if not saved.is_empty() and bool(saved["daily"]) != IslandSession.daily:
		saved = {}
	if saved.is_empty():
		daily = IslandSession.daily
		_seed = today if daily else int(Time.get_unix_time_from_system())
		game = IslandGame.new(rules, _seed)
	else:
		daily = saved["daily"]
		_seed = saved["seed"]
		_hints_used = saved["hints_used"]
		game = saved["game"]
	var info: GameInfo = GameCatalog.load_default().find(GAME_ID)
	var column: VBoxContainer = UI.screen(self, info.motif, info.accent)
	var header: HBoxContainer = UI.header(column, Strings.DAILY_ISLAND if daily else info.title, func() -> void: Router.goto(MENU_SCENE))
	_score_label = UI.label("", &"Headline")
	_score_label.accessibility_live = DisplayServer.LIVE_POLITE
	header.add_child(_score_label)

	var body: HBoxContainer = HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(body)
	var board_holder: CenterContainer = CenterContainer.new()
	board_holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(board_holder)
	_board = IslandBoard.new()
	_board.game = game
	_board.cell_size = _fit_cell_size()
	_board.cell_tapped.connect(_on_cell)
	_board.cell_aimed.connect(_on_aim)
	board_holder.add_child(_board)

	var side: VBoxContainer = VBoxContainer.new()
	side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(side)
	_turn_label = UI.label("", &"Title")
	side.add_child(_turn_label)
	_flood_label = UI.label("", &"Danger")
	side.add_child(_flood_label)
	var offers: HBoxContainer = HBoxContainer.new()
	side.add_child(offers)
	_offer_group = ButtonGroup.new()
	for i: int in rules.offers_per_turn:
		var b: Button = UI.button("", _on_offer.bind(i))
		b.toggle_mode = true
		b.button_group = _offer_group
		b.custom_minimum_size = Vector2(UI.px(70.0), UI.min_touch())
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		offers.add_child(b)
		_offer_buttons.append(b)
	_likes_label = UI.label("", &"Muted")
	_likes_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_likes_label.custom_minimum_size.x = UI.px(200.0)
	side.add_child(_likes_label)
	_preview_label = UI.label("")
	_preview_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_preview_label.accessibility_live = DisplayServer.LIVE_POLITE
	side.add_child(_preview_label)
	_place_button = UI.button(Strings.BUILD_HERE, _place, true)
	_place_button.custom_minimum_size = Vector2(UI.px(120.0), UI.min_touch())
	var actions: HBoxContainer = HBoxContainer.new()
	side.add_child(actions)
	_place_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	actions.add_child(_place_button)
	_hint_button = UI.button("", _use_hint)
	_hint_button.custom_minimum_size = Vector2(UI.px(120.0), UI.min_touch())
	_hint_button.alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var bulb: UiGlyph = UiGlyph.new(&"hint", &"accent")
	bulb.custom_minimum_size = Vector2.ONE * UI.px(22.0)
	bulb.scale_factor = 1.0
	bulb.position = Vector2(UI.space(2), (UI.min_touch() - UI.px(22.0)) * 0.5)
	bulb.size = Vector2.ONE * UI.px(22.0)
	_hint_button.add_child(bulb)
	actions.add_child(_hint_button)
	_fx = FxLayer.new()
	add_child(_fx)
	_coach = UiCoach.new()
	add_child(_coach)
	_teaching = not Save.store.is_tutorial_done(GAME_ID)
	Save.store.set_last_played(GAME_ID, 1 if daily else 0)
	_refresh()


## Largest cell size that keeps the whole board (with its water margin) on screen.
func _fit_cell_size() -> float:
	var free_height: float = get_viewport_rect().size.y - UI.min_touch() - UI.space(3) * 3.0
	return floorf(free_height / float(rules.size + 1))


func _on_offer(index: int) -> void:
	_selected_offer = index
	for i: int in _offer_buttons.size():
		_offer_buttons[i].theme_type_variation = &"PrimaryButton" if i == index else &""
	_update_preview()


func _on_cell(cell: Vector2i) -> void:
	if game.over or _overlay != null:
		return
	if cell == _preview_cell and _selected_offer >= 0 and game.at(cell) == IslandGame.EMPTY:
		_place()
		return
	_preview_cell = cell
	_update_preview()


## Dragging over the board only moves the preview; it never builds.
func _on_aim(cell: Vector2i) -> void:
	if game.over or _overlay != null:
		return
	_preview_cell = cell
	_update_preview()


func _place() -> void:
	var water_before: int = _water_count()
	var placed_at: Vector2i = _preview_cell
	if _selected_offer < 0 or not game.place(_selected_offer, _preview_cell):
		return
	_board.animate_place(placed_at)
	_fx.burst(_board.cell_center_global(placed_at), 8, rules.buildings[game.at(placed_at)].color if game.at(placed_at) >= 0 else UI.board().land, 80.0, 4.0, 0.5)
	if _water_count() > water_before:
		var lost: Array[Vector2i] = _new_water(water_before)
		_board.animate_flood(lost)
		Audio.play_sfx("flood")
		Audio.haptic(&"thud")
		for i: int in mini(lost.size(), 6):
			_fx.burst(_board.cell_center_global(lost[int(i * lost.size() / 6.0)]), 4, UI.board().water.lightened(0.4), 60.0, 3.0, 0.6)
	Audio.play_sfx("build")
	Audio.haptic(&"tick")
	_selected_offer = -1
	_preview_cell = Vector2i(-1, -1)
	if _teaching:
		_teaching = false
		Save.store.set_tutorial_done(GAME_ID)
	IslandRunSave.store(Save.store, game, daily, _seed, _hints_used)
	Save.write()
	if game.over:
		_finish()
	_refresh()


func _update_hint_button() -> void:
	var cost: int = IslandHint.cost(hint_config, _hints_used)
	_hint_button.text = Strings.HINT_FREE if cost == 0 else Strings.HINT_COST % cost
	_hint_button.disabled = game.over or not IslandHint.can_afford(hint_config, _hints_used, Economy.coins())
	_hint_button.accessibility_name = Strings.HINT_A11Y_FREE if cost == 0 else Strings.HINT_A11Y_COST % cost


## Picks the best offer and tile for the player and points at it. The first
## hint in a run is free; later ones cost coins.
func _use_hint() -> void:
	var cost: int = IslandHint.cost(hint_config, _hints_used)
	if game.over or not IslandHint.can_afford(hint_config, _hints_used, Economy.coins()):
		return
	var move: Dictionary = IslandHint.best_move(game)
	if move.is_empty():
		return
	if cost > 0 and not Economy.spend(cost):
		return
	_hints_used += 1
	IslandRunSave.store(Save.store, game, daily, _seed, _hints_used)
	Save.write()
	var offer: int = move["offer"]
	_offer_buttons[offer].button_pressed = true
	_on_offer(offer)
	_preview_cell = move["cell"]
	_update_preview()
	_update_hint_button()
	Audio.play_sfx("hint")
	_coach.tap(_board.cell_center_global(_preview_cell), Strings.HINT_RESULT % Strings.signed(int(move["points"])))


func _water_count() -> int:
	return game.cells.count(IslandGame.WATER)


## Cells of the ring that just flooded.
func _new_water(_before: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var ring: int = game.floods_done - 1
	for y: int in rules.size:
		for x: int in rules.size:
			var cell: Vector2i = Vector2i(x, y)
			if game.ring_of(cell) == ring and game.at(cell) == IslandGame.WATER:
				out.append(cell)
	return out


func _refresh() -> void:
	_update_hint_button()
	_board.refresh_cells()
	_score_label.text = Strings.SCORE % game.score()
	_turn_label.text = Strings.TURN_LINE % [game.turn + 1, game.empty_land()]
	var flood: int = game.turns_to_flood()
	if flood <= 0:
		_flood_label.text = Strings.COAST_SAFE
	else:
		_flood_label.text = Strings.FLOOD_IN_ONE if flood == 1 else Strings.FLOOD_IN % flood
	for i: int in _offer_buttons.size():
		var b: Button = _offer_buttons[i]
		b.button_pressed = false
		b.visible = i < game.offers.size()
		if b.visible:
			var def: IslandBuilding = rules.buildings[game.offers[i]]
			b.text = def.display_name
			b.theme_type_variation = &"PrimaryButton" if i == _selected_offer else &""
			if b.get_child_count() == 0:
				var swatch: ColorRect = ColorRect.new()
				swatch.mouse_filter = Control.MOUSE_FILTER_IGNORE
				swatch.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
				swatch.offset_top = -UI.px(4.0)
				b.add_child(swatch)
			(b.get_child(0) as ColorRect).color = def.color
	_update_preview()


func _update_preview() -> void:
	_show_preview()
	_update_coach.call_deferred()


func _show_preview() -> void:
	_board.preview_kind = -1
	_board.preview_neighbours = []
	_place_button.disabled = true
	if _selected_offer < 0 or game.over:
		_likes_label.text = ""
		_preview_label.text = ""
		_board.queue_redraw()
		return
	var kind: int = game.offers[_selected_offer]
	_likes_label.text = _likes_text(kind)
	var p: Dictionary = game.preview(kind, _preview_cell)
	if not p["valid"]:
		_preview_label.text = ""
		_board.queue_redraw()
		return
	var points: int = p["points"]
	_preview_label.text = Strings.POINTS_HERE % Strings.signed(points)
	if game.ring_of(_preview_cell) == game.floods_done and game.turns_to_flood() != -1:
		_preview_label.text += "\n" + Strings.FLOODS_SOON
	_board.preview_cell = _preview_cell
	_board.preview_kind = kind
	_board.preview_neighbours = p["neighbours"]
	_place_button.disabled = false
	_board.queue_redraw()


## First run: pick, tap a tile, build. Later, one warning before the first flood.
func _update_coach() -> void:
	if _coach == null:
		return
	if game.over or _overlay != null:
		_coach.clear()
		return
	if not _teaching:
		if game.turns_to_flood() == 1 and not bool(Save.store.get_game_value(GAME_ID, "flood_hint_done", false)):
			_coach.say(Strings.ISLAND_HINT_FLOOD)
			Save.store.set_game_value(GAME_ID, "flood_hint_done", true)
		elif game.turns_to_flood() != 1:
			_coach.clear()
		return
	if _selected_offer < 0:
		_coach.tap(_offer_buttons[0].get_global_rect().get_center(), Strings.ISLAND_HINT_PICK)
	elif not _place_button.disabled:
		_coach.tap(_place_button.get_global_rect().get_center(), Strings.ISLAND_HINT_BUILD)
	else:
		_coach.tap(_board.cell_center_global(_best_cell(game.offers[_selected_offer])), Strings.ISLAND_HINT_TILE)


## Highest-scoring tile that will not flood, used to point the first-run hint.
func _best_cell(kind: int) -> Vector2i:
	var best: Vector2i = Vector2i(int(rules.size * 0.5), int(rules.size * 0.5))
	var best_points: int = -999
	for y: int in rules.size:
		for x: int in rules.size:
			var cell: Vector2i = Vector2i(x, y)
			if game.ring_of(cell) < rules.flood_rings:
				continue
			var p: Dictionary = game.preview(kind, cell)
			if p["valid"] and int(p["points"]) > best_points:
				best_points = int(p["points"])
				best = cell
	return best


func _likes_text(kind: int) -> String:
	var def: IslandBuilding = rules.buildings[kind]
	var parts: PackedStringArray = []
	parts.append(Strings.ON_ITS_OWN % [def.display_name, def.base_points])
	if def.water_bonus != 0:
		parts.append(Strings.WATER_BONUS % def.water_bonus)
	for other: int in rules.buildings.size():
		var points: int = rules.pair_points(kind, other)
		if points != 0:
			parts.append(Strings.PAIR_POINTS % [rules.buildings[other].display_name, Strings.signed(points)])
	return ", ".join(parts)


func _finish() -> void:
	var score: int = game.score()
	var stars: int = rules.stars_for(score)
	var key: String = "best_daily" if daily else "best_free"
	if daily and int(Save.store.get_game_value(GAME_ID, "daily_seed", 0)) != _seed:
		Save.store.set_game_value(GAME_ID, "daily_seed", _seed)
		Save.store.set_game_value(GAME_ID, key, 0)
	var best: int = int(Save.store.get_game_value(GAME_ID, key, 0))
	var new_best: bool = score > best
	if new_best:
		Save.store.set_game_value(GAME_ID, key, score)
	Save.store.record_result(GAME_ID, score, stars)
	var coins: int = stars * rules.coins_per_star
	Economy.add(coins)
	Save.write()
	var lines: PackedStringArray = [Strings.FINAL_SCORE % score, (Strings.BEST_NEW if new_best else Strings.BEST_LINE) % maxi(best, score)]
	if coins > 0:
		lines.append(Strings.COINS_GAINED % coins)
	_coach.clear()
	_board.celebrate()
	Audio.play_sfx("win")
	Audio.haptic(&"success")
	var width: float = get_viewport_rect().size.x
	var confetti: FxLayer = FxLayer.new(Vector2(0, UI.px(260.0)))
	add_child(confetti)
	for i: int in 5:
		confetti.burst(Vector2(width * (0.1 + 0.2 * i), 0.0), 8, [UI.color(&"accent"), UI.color(&"primary"), UI.color(&"success")][i % 3], 220.0, 5.0, 1.2, Vector2.DOWN, PI * 0.45)
	_overlay = UI.overlay(self, Strings.ISLAND_DONE, lines, [[Strings.PLAY_AGAIN, func() -> void: Router.goto("res://games/island/play.tscn")], [Strings.MENU, func() -> void: Router.goto(MENU_SCENE)]], stars, &"Success")


func handle_back() -> bool:
	Router.goto(MENU_SCENE)
	return true
