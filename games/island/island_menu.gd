extends Control
## Tiny Island Builder start screen: free play or today's daily island.

const GAME_ID: String = "island"
const PLAY_SCENE: String = "res://games/island/play.tscn"


func _ready() -> void:
	var column: VBoxContainer = UI.screen(self)
	var header: HBoxContainer = HBoxContainer.new()
	column.add_child(header)
	header.add_child(UI.button("Back", Router.goto_menu))
	header.add_child(UI.label("Tiny Island Builder", UI.TITLE_SIZE, UI.ACCENT))
	var rules: Label = UI.label("Place one building per turn. Neighbours change the score. Every 5 turns the outer ring of land floods, twice, and takes its buildings with it. The game ends when no empty land is left.", 34, UI.MUTED)
	rules.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(rules)
	var row: HBoxContainer = HBoxContainer.new()
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_child(row)
	row.add_child(_card("Free play", "A new island every time.", int(Save.store.get_game_value(GAME_ID, "best_free", 0)), false))
	var today: int = IslandGame.daily_seed(Time.get_date_dict_from_system())
	var daily_best: int = int(Save.store.get_game_value(GAME_ID, "best_daily", 0))
	if int(Save.store.get_game_value(GAME_ID, "daily_seed", 0)) != today:
		daily_best = 0
	row.add_child(_card("Daily island", "Same offers for everyone today.", daily_best, true))


func _card(title: String, text: String, best: int, daily: bool) -> Control:
	var card: PanelContainer = PanelContainer.new()
	card.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	card.custom_minimum_size.x = 640
	var box: VBoxContainer = VBoxContainer.new()
	card.add_child(box)
	box.add_child(UI.label(title, 52))
	box.add_child(UI.label(text, 30, UI.MUTED))
	box.add_child(UI.label("Best %d" % best, 32, UI.ACCENT))
	box.add_child(UI.button("Play", _play.bind(daily)))
	return card


func _play(daily: bool) -> void:
	IslandSession.daily = daily
	Router.goto(PLAY_SCENE)
