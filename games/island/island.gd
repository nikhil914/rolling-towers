extends Control
## Tiny Island Builder play screen: the board on the left, offers and score on the right.

const GAME_ID: String = "island"
const MENU_SCENE: String = "res://games/island/main.tscn"

@export var rules: IslandRules = preload("res://games/island/data/rules.tres")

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


func _ready() -> void:
	daily = IslandSession.daily
	_seed = IslandGame.daily_seed(Time.get_date_dict_from_system()) if daily else int(Time.get_unix_time_from_system())
	game = IslandGame.new(rules, _seed)
	var column: VBoxContainer = UI.screen(self)
	var header: HBoxContainer = HBoxContainer.new()
	column.add_child(header)
	header.add_child(UI.button("Back", func() -> void: Router.goto(MENU_SCENE)))
	var title: Label = UI.label("Daily island" if daily else "Tiny Island Builder", 52, UI.ACCENT)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	_score_label = UI.label("", 48)
	header.add_child(_score_label)

	var body: HBoxContainer = HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(body)
	var board_holder: CenterContainer = CenterContainer.new()
	board_holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(board_holder)
	_board = IslandBoard.new()
	_board.game = game
	_board.cell_size = 88.0
	_board.cell_tapped.connect(_on_cell)
	board_holder.add_child(_board)

	var side: VBoxContainer = VBoxContainer.new()
	side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(side)
	_turn_label = UI.label("")
	side.add_child(_turn_label)
	_flood_label = UI.label("", UI.FONT_SIZE, Color("ffab91"))
	side.add_child(_flood_label)
	side.add_child(UI.label("Pick a building:", 32, UI.MUTED))
	var offers: HBoxContainer = HBoxContainer.new()
	side.add_child(offers)
	_offer_group = ButtonGroup.new()
	for i: int in rules.offers_per_turn:
		var b: Button = UI.button("", _on_offer.bind(i))
		b.toggle_mode = true
		b.button_group = _offer_group
		b.custom_minimum_size = Vector2(220, 120)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		offers.add_child(b)
		_offer_buttons.append(b)
	_likes_label = UI.label("", 28, UI.MUTED)
	_likes_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_likes_label.custom_minimum_size.x = 600
	side.add_child(_likes_label)
	_preview_label = UI.label("Then tap an empty tile.", 36)
	side.add_child(_preview_label)
	_place_button = UI.button("Build here", _place)
	_place_button.custom_minimum_size = Vector2(360, 120)
	side.add_child(_place_button)
	_refresh()


func _on_offer(index: int) -> void:
	_selected_offer = index
	_update_preview()


func _on_cell(cell: Vector2i) -> void:
	if game.over or _overlay != null:
		return
	if cell == _preview_cell and _selected_offer >= 0 and game.at(cell) == IslandGame.EMPTY:
		_place()
		return
	_preview_cell = cell
	_update_preview()


func _place() -> void:
	if _selected_offer < 0 or not game.place(_selected_offer, _preview_cell):
		return
	Audio.play_sfx("place")
	Audio.vibrate(20)
	_selected_offer = -1
	_preview_cell = Vector2i(-1, -1)
	if game.over:
		_finish()
	_refresh()


func _refresh() -> void:
	_score_label.text = "Score %d" % game.score()
	_turn_label.text = "Turn %d   Empty land %d" % [game.turn + 1, game.empty_land()]
	var flood: int = game.turns_to_flood()
	_flood_label.text = "Outer ring floods in %d turn%s" % [flood, "" if flood == 1 else "s"] if flood > 0 else "The coast is safe now"
	for i: int in _offer_buttons.size():
		var b: Button = _offer_buttons[i]
		b.button_pressed = false
		b.visible = i < game.offers.size()
		if b.visible:
			var def: IslandBuilding = rules.buildings[game.offers[i]]
			b.text = def.display_name
			b.add_theme_color_override("font_color", def.color)
			b.add_theme_color_override("font_pressed_color", Color.BLACK)
	_update_preview()


func _update_preview() -> void:
	_board.preview_kind = -1
	_board.preview_neighbours = []
	_place_button.disabled = true
	if _selected_offer < 0 or game.over:
		_likes_label.text = ""
		_preview_label.text = "Pick a building, then tap an empty tile."
		_board.queue_redraw()
		return
	var kind: int = game.offers[_selected_offer]
	_likes_label.text = _likes_text(kind)
	var p: Dictionary = game.preview(kind, _preview_cell)
	if not p["valid"]:
		_preview_label.text = "Tap an empty tile."
		_board.queue_redraw()
		return
	var points: int = p["points"]
	_preview_label.text = "%s%d points here. Tap again to build." % ["+" if points >= 0 else "", points]
	if game.ring_of(_preview_cell) == game.floods_done and game.turns_to_flood() != -1:
		_preview_label.text += "\nThis tile floods soon."
	_board.preview_cell = _preview_cell
	_board.preview_kind = kind
	_board.preview_neighbours = p["neighbours"]
	_place_button.disabled = false
	_board.queue_redraw()


func _likes_text(kind: int) -> String:
	var def: IslandBuilding = rules.buildings[kind]
	var parts: PackedStringArray = []
	parts.append("%s: %d on its own" % [def.display_name, def.base_points])
	if def.water_bonus != 0:
		parts.append("+%d per side on water" % def.water_bonus)
	for other: int in rules.buildings.size():
		var points: int = rules.pair_points(kind, other)
		if points != 0:
			parts.append("%s %s%d" % [rules.buildings[other].display_name, "+" if points > 0 else "", points])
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
	var lines: PackedStringArray = ["Final score %d" % score, UI.stars_text(stars), "Best %d%s" % [maxi(best, score), "  (new)" if new_best else ""]]
	if coins > 0:
		lines.append("+%d coins" % coins)
	_overlay = UI.overlay(self, "Island complete", lines, [["Play again", func() -> void: Router.goto("res://games/island/play.tscn")], ["Menu", func() -> void: Router.goto(MENU_SCENE)]])


func handle_back() -> bool:
	Router.goto(MENU_SCENE)
	return true
