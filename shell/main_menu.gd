extends Control

var _catalog: GameCatalog
var _coins_label: Label
var _grid: GridContainer


func _ready() -> void:
	_catalog = GameCatalog.load_default()
	var column: VBoxContainer = UI.screen(self)
	var header: HBoxContainer = HBoxContainer.new()
	column.add_child(header)
	var title: Label = UI.label("Rolling Towers", UI.TITLE_SIZE, UI.ACCENT)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	_coins_label = UI.label("")
	header.add_child(_coins_label)
	header.add_child(UI.button("Settings", func() -> void: Router.goto("res://shell/settings.tscn")))

	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	_grid = GridContainer.new()
	_grid.columns = 3
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_grid)

	Economy.coins_changed.connect(func(_total: int) -> void: _refresh())
	_refresh()


func _refresh() -> void:
	_coins_label.text = "Coins %d" % Economy.coins()
	for child: Node in _grid.get_children():
		child.queue_free()
	for game: GameInfo in _catalog.games:
		_grid.add_child(_make_card(game))


func _make_card(game: GameInfo) -> Control:
	var card: PanelContainer = PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var box: VBoxContainer = VBoxContainer.new()
	card.add_child(box)
	var title: Label = UI.label(game.title, 48)
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(title)
	var tagline: Label = UI.label(game.tagline, 30, UI.MUTED)
	tagline.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tagline.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(tagline)
	var unlocked: bool = Save.store.is_unlocked(game.id)
	if unlocked:
		box.add_child(UI.label("Best stars %d" % Save.store.get_best_stars(game.id), 32, UI.ACCENT))
		box.add_child(UI.button("Play", func() -> void: Router.goto(game.scene_path)))
	else:
		box.add_child(UI.label("Locked", 32, UI.MUTED))
		var buy: Button = UI.button("Unlock for %d coins" % game.unlock_cost, func() -> void: pass)
		buy.pressed.connect(_try_unlock.bind(game, buy))
		box.add_child(buy)
	return card


func _try_unlock(game: GameInfo, buy: Button) -> void:
	if Economy.buy_unlock(game):
		Save.write()
		Audio.play_sfx("unlock")
		_refresh()
	else:
		buy.text = "Need %d more coins" % (game.unlock_cost - Economy.coins())
