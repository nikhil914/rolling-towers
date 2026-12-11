extends Control
## Tiny Island Builder start screen: free play or today's daily island.

const GAME_ID: String = "island"
const PLAY_SCENE: String = "res://games/island/play.tscn"


func _ready() -> void:
	var info: GameInfo = GameCatalog.load_default().find(GAME_ID)
	var column: VBoxContainer = UI.screen(self, info.motif, info.accent)
	UI.header(column, info.title, Router.goto_menu)
	var rules: Label = UI.label(Strings.ISLAND_RULES, &"Muted")
	rules.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(rules)
	var row: HBoxContainer = HBoxContainer.new()
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_child(row)
	row.add_child(_card(Strings.FREE_PLAY, Strings.FREE_PLAY_TEXT, int(Save.store.get_game_value(GAME_ID, "best_free", 0)), false))
	var today: int = IslandGame.daily_seed(Time.get_date_dict_from_system())
	var daily_best: int = int(Save.store.get_game_value(GAME_ID, "best_daily", 0))
	if int(Save.store.get_game_value(GAME_ID, "daily_seed", 0)) != today:
		daily_best = 0
	row.add_child(_card(Strings.DAILY_ISLAND, Strings.DAILY_TEXT, daily_best, true))


func _card(title: String, text: String, best: int, daily: bool) -> Control:
	var card: PanelContainer = PanelContainer.new()
	card.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	card.custom_minimum_size.x = UI.px(220.0)
	var box: VBoxContainer = VBoxContainer.new()
	card.add_child(box)
	box.add_child(UI.label(title, &"Title"))
	box.add_child(UI.label(text, &"Muted"))
	box.add_child(UI.label(Strings.BEST % best, &"Primary"))
	box.add_child(UI.button(Strings.PLAY, _play.bind(daily), true))
	return card


func _play(daily: bool) -> void:
	IslandSession.daily = daily
	Router.goto(PLAY_SCENE)
