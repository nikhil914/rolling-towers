extends Control
## Home: a Continue card for the next thing to play, and the list of games.

const LEVELS_PATH: String = "res://games/%s/data/levels.tres"
const ISLAND_ID: String = "island"
const ISLAND_RULES: IslandRules = preload("res://games/island/data/rules.tres")
const FIRST_GAME: String = "rolling_towers"

var _catalog: GameCatalog
var _coins_label: Label
var _coin_chip: PanelContainer
var _games: VBoxContainer
var _continue_box: VBoxContainer


func _ready() -> void:
	_catalog = GameCatalog.load_default()
	var column: VBoxContainer = UI.screen(self)
	var header: HBoxContainer = HBoxContainer.new()
	column.add_child(header)
	var title: Label = UI.label(Strings.APP_TITLE, &"Display")
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	header.add_child(_make_coin_chip())
	header.add_child(UI.icon_button(&"settings", Strings.SETTINGS, func() -> void: Router.goto("res://shell/settings.tscn")))

	var body: HBoxContainer = HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", int(UI.space(4)))
	column.add_child(body)
	var hero: PanelContainer = PanelContainer.new()
	hero.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hero.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	body.add_child(hero)
	_continue_box = VBoxContainer.new()
	hero.add_child(_continue_box)

	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_stretch_ratio = 1.3
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body.add_child(scroll)
	_games = VBoxContainer.new()
	_games.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_games)

	Economy.coins_changed.connect(func(_total: int) -> void: _refresh())
	_refresh()


func _make_coin_chip() -> Control:
	_coin_chip = PanelContainer.new()
	_coin_chip.theme_type_variation = &"Chip"
	_coin_chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", int(UI.space(1)))
	_coin_chip.add_child(row)
	row.add_child(UI.glyph(&"coin", &"accent", 22.0))
	_coins_label = UI.label("", &"Title")
	row.add_child(_coins_label)
	return _coin_chip


func _refresh() -> void:
	_coins_label.text = Strings.COINS_SHORT % Economy.coins()
	_coin_chip.accessibility_name = Strings.COINS % Economy.coins()
	_build_continue()
	for child: Node in _games.get_children():
		child.queue_free()
	var soon: PackedStringArray = []
	for game: GameInfo in _catalog.games:
		if game.available:
			_games.add_child(_make_card(game))
		else:
			soon.append(game.title)
	if not soon.is_empty():
		var l: Label = UI.label(Strings.COMING_SOON_LIST % ", ".join(soon), &"Caption")
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_games.add_child(l)


## The game and level Continue starts: the last played game if it is still
## open, else the first game. TD games resume at their current map.
func continue_target() -> Dictionary:
	var last: Dictionary = Save.store.get_last_played()
	var game: GameInfo = _catalog.find(str(last["game"]))
	var fresh: bool = game == null
	if game == null or not game.available or not Save.store.is_unlocked(game.id):
		game = _catalog.find(FIRST_GAME)
		fresh = true
	var level: int = maxi(int(last["level"]), 0) if not fresh else 0
	var list: TdLevelList = _levels_for(game.id)
	if list != null:
		level = LevelProgress.current_index(list, Save.store.get_game_value(game.id, "map_stars", {}))
	return {"game": game, "level": level, "fresh": fresh and Save.store.get_best_stars(game.id) == 0, "list": list}


func _levels_for(game_id: String) -> TdLevelList:
	var path: String = LEVELS_PATH % game_id
	return load(path) as TdLevelList if ResourceLoader.exists(path) else null


func _build_continue() -> void:
	for child: Node in _continue_box.get_children():
		child.queue_free()
	var target: Dictionary = continue_target()
	var game: GameInfo = target["game"]
	var stripe: ColorRect = ColorRect.new()
	stripe.color = game.accent
	stripe.custom_minimum_size.y = UI.px(6.0)
	stripe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_continue_box.add_child(stripe)
	_continue_box.add_child(UI.label(Strings.START_HERE if target["fresh"] else Strings.CONTINUE, &"Caption"))
	var title_label: Label = UI.label(game.title, &"Headline")
	title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_continue_box.add_child(title_label)
	var list: TdLevelList = target["list"]
	var level: int = target["level"]
	var detail: String = ""
	if list != null:
		detail = Strings.MAP_LINE % [level + 1, list.levels[level].map.display_name]
	else:
		detail = Strings.DAILY_ISLAND if level == 1 else Strings.FREE_PLAY
		var saved: Dictionary = IslandRunSave.load_run(Save.store, ISLAND_RULES, IslandGame.daily_seed(Time.get_date_dict_from_system()))
		if not saved.is_empty() and bool(saved["daily"]) == (level == 1):
			var run: IslandGame = saved["game"]
			detail = Strings.ISLAND_TURN_LINE % [detail, run.turn, run.score()]
	_continue_box.add_child(UI.label(detail, &"Muted"))
	var play: Button = UI.button(Strings.PLAY, _launch.bind(game, level), true)
	play.accessibility_name = "%s %s, %s" % [Strings.PLAY, game.title, detail]
	play.custom_minimum_size.y = UI.min_touch() * 1.25
	_continue_box.add_child(play)


func _launch(game: GameInfo, level: int) -> void:
	if game.id == ISLAND_ID:
		IslandSession.daily = level == 1
		IslandSession.resume = true
	else:
		LevelSession.index = level
	Router.goto(game.play_path)


func _make_card(game: GameInfo) -> Control:
	var card: PanelContainer = PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var row: HBoxContainer = HBoxContainer.new()
	card.add_child(row)
	var stripe: ColorRect = ColorRect.new()
	stripe.color = game.accent
	stripe.custom_minimum_size.x = UI.px(6.0)
	stripe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(stripe)
	var text: VBoxContainer = VBoxContainer.new()
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.add_theme_constant_override("separation", int(UI.space(0)))
	row.add_child(text)
	text.add_child(UI.label(game.title, &"Title"))
	var tagline: Label = UI.label(game.tagline, &"Caption")
	tagline.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.add_child(tagline)
	var unlocked: bool = Save.store.is_unlocked(game.id)
	if unlocked:
		text.add_child(UI.stars_row(Save.store.get_best_stars(game.id), 3, 16.0))
		var open: Button = UI.icon_button(&"next", "%s %s" % [Strings.PLAY, game.title], func() -> void: Router.goto(game.scene_path))
		open.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(open)
	else:
		var buy: Button = UI.button(Strings.UNLOCK_FOR % game.unlock_cost, func() -> void: pass)
		buy.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		buy.pressed.connect(_try_unlock.bind(game, buy))
		row.add_child(buy)
	return card


func _try_unlock(game: GameInfo, buy: Button) -> void:
	if Economy.buy_unlock(game):
		Save.write()
		Audio.play_sfx("unlock")
		_refresh()
	else:
		buy.text = Strings.NEED_MORE_COINS % (game.unlock_cost - Economy.coins())
