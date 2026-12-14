extends Control
## Tiny Island Builder start screen: free play or today's daily island.

const GAME_ID: String = "island"
const PLAY_SCENE: String = "res://games/island/play.tscn"

var rules: IslandRules = preload("res://games/island/data/rules.tres")
var _card_width: float = 0.0


func _ready() -> void:
	var info: GameInfo = GameCatalog.load_default().find(GAME_ID)
	var column: VBoxContainer = UI.screen(self, info.motif, info.accent)
	UI.header(column, info.title, Router.goto_menu)
	var tagline: Label = UI.label(info.tagline, &"Muted")
	tagline.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(tagline)
	var row: HBoxContainer = HBoxContainer.new()
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_child(row)
	var today_seed: int = IslandGame.daily_seed(Time.get_date_dict_from_system())
	var saved: Dictionary = IslandRunSave.load_run(Save.store, rules, today_seed)
	_card_width = UI.px(180.0 if not saved.is_empty() else 220.0)
	if not saved.is_empty():
		var run: IslandGame = saved["game"]
		row.add_child(_resume_card(Strings.DAILY_ISLAND if saved["daily"] else Strings.ISLAND_RESUME, Strings.ISLAND_RESUME_TEXT % [run.turn, run.score()], saved["daily"]))
	row.add_child(_card(Strings.FREE_PLAY, Strings.FREE_PLAY_TEXT, int(Save.store.get_game_value(GAME_ID, "best_free", 0)), false))
	var today: int = IslandGame.daily_seed(Time.get_date_dict_from_system())
	var daily_best: int = int(Save.store.get_game_value(GAME_ID, "best_daily", 0))
	if int(Save.store.get_game_value(GAME_ID, "daily_seed", 0)) != today:
		daily_best = 0
	row.add_child(_card(Strings.DAILY_ISLAND, Strings.DAILY_TEXT, daily_best, true))
	if not saved.is_empty():
		var note: Label = UI.label(Strings.ISLAND_NEW_NOTE, &"Muted")
		note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		column.add_child(note)


func _card(title: String, text: String, best: int, daily: bool) -> Control:
	var card: PanelContainer = PanelContainer.new()
	card.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	card.custom_minimum_size.x = _card_width
	var box: VBoxContainer = VBoxContainer.new()
	card.add_child(box)
	box.add_child(UI.label(title, &"Title"))
	var line: Label = UI.label(text, &"Muted")
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.custom_minimum_size.x = _card_width - UI.space(4) * 2.0
	box.add_child(line)
	box.add_child(UI.label(Strings.BEST % best, &"Primary"))
	box.add_child(UI.button(Strings.PLAY, _play.bind(daily), true))
	return card


func _resume_card(title: String, text: String, daily: bool) -> Control:
	var card: PanelContainer = PanelContainer.new()
	card.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	card.custom_minimum_size.x = _card_width
	var box: VBoxContainer = VBoxContainer.new()
	card.add_child(box)
	box.add_child(UI.label(Strings.CONTINUE, &"Caption"))
	box.add_child(UI.label(title, &"Title"))
	var line: Label = UI.label(text, &"Muted")
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.custom_minimum_size.x = _card_width - UI.space(4) * 2.0
	box.add_child(line)
	box.add_child(UI.button(Strings.CONTINUE, _resume.bind(daily), true))
	return card


func _play(daily: bool) -> void:
	IslandSession.daily = daily
	IslandSession.resume = false
	Router.goto(PLAY_SCENE)


func _resume(daily: bool) -> void:
	IslandSession.daily = daily
	IslandSession.resume = true
	Router.goto(PLAY_SCENE)
