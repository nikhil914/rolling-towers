extends Control

var _catalog: GameCatalog
var _coins_label: Label
var _grid: GridContainer


func _ready() -> void:
	_catalog = GameCatalog.load_default()
	var column: VBoxContainer = UI.screen(self)
	var header: HBoxContainer = HBoxContainer.new()
	column.add_child(header)
	var title: Label = UI.label(Strings.APP_TITLE, &"Display")
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	header.add_child(_coin_chip())
	header.add_child(UI.icon_button(&"settings", Strings.SETTINGS, func() -> void: Router.goto("res://shell/settings.tscn")))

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


func _coin_chip() -> Control:
	var chip: PanelContainer = PanelContainer.new()
	chip.theme_type_variation = &"Chip"
	chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", int(UI.space(1)))
	chip.add_child(row)
	row.add_child(UI.glyph(&"coin", &"accent", 22.0))
	_coins_label = UI.label("", &"Title")
	row.add_child(_coins_label)
	return chip


func _refresh() -> void:
	_coins_label.text = Strings.COINS_SHORT % Economy.coins()
	_coins_label.get_parent().get_parent().set("accessibility_name", Strings.COINS % Economy.coins())
	for child: Node in _grid.get_children():
		child.queue_free()
	for game: GameInfo in _catalog.games:
		_grid.add_child(_make_card(game))


func _make_card(game: GameInfo) -> Control:
	var card: PanelContainer = PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var box: VBoxContainer = VBoxContainer.new()
	card.add_child(box)
	var stripe: ColorRect = ColorRect.new()
	stripe.color = game.accent
	stripe.custom_minimum_size.y = UI.px(6.0)
	stripe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(stripe)
	var title: Label = UI.label(game.title, &"Title")
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(title)
	var tagline: Label = UI.label(game.tagline, &"Muted")
	tagline.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tagline.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(tagline)
	var unlocked: bool = Save.store.is_unlocked(game.id)
	if unlocked:
		box.add_child(UI.stars_row(Save.store.get_best_stars(game.id)))
		box.add_child(UI.button(Strings.PLAY, func() -> void: Router.goto(game.scene_path), true))
	else:
		var row: HBoxContainer = HBoxContainer.new()
		row.add_child(UI.glyph(&"lock", &"text_muted"))
		row.add_child(UI.label(Strings.LOCKED, &"Muted"))
		box.add_child(row)
		var buy: Button = UI.button(Strings.UNLOCK_FOR % game.unlock_cost, func() -> void: pass)
		buy.pressed.connect(_try_unlock.bind(game, buy))
		box.add_child(buy)
	return card


func _try_unlock(game: GameInfo, buy: Button) -> void:
	if Economy.buy_unlock(game):
		Save.write()
		Audio.play_sfx("unlock")
		_refresh()
	else:
		buy.text = Strings.NEED_MORE_COINS % (game.unlock_cost - Economy.coins())
