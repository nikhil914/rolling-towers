extends Control
## Map picker shared by games that use TdLevelList data.

@export var game_id: String = ""
@export var title: String = ""
@export var levels: TdLevelList
@export_file("*.tscn") var play_scene: String = ""


func _ready() -> void:
	var map_stars: Dictionary = Save.store.get_game_value(game_id, "map_stars", {})
	var info: GameInfo = GameCatalog.load_default().find(game_id)
	var column: VBoxContainer = UI.screen(self, info.motif if info != null else &"dots", info.accent if info != null else Color(0, 0, 0, 0))
	var header: HBoxContainer = UI.header(column, title, Router.goto_menu)
	var total: Label = UI.label(Strings.FRACTION % [TdLevelList.total_stars(map_stars), levels.levels.size() * 3], &"Title")
	total.accessibility_name = UI.stars_text(TdLevelList.total_stars(map_stars), levels.levels.size() * 3)
	header.add_child(UI.glyph(&"star", &"accent", 28.0))
	header.add_child(total)

	var row: HBoxContainer = HBoxContainer.new()
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(row)
	for i: int in levels.levels.size():
		var level: TdLevel = levels.levels[i]
		var card: PanelContainer = PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(card)
		var box: VBoxContainer = VBoxContainer.new()
		card.add_child(box)
		box.add_child(UI.label("%d. %s" % [i + 1, level.map.display_name], &"Title"))
		box.add_child(UI.label(Strings.WAVES % level.waves.waves.size(), &"Muted"))
		if levels.is_unlocked(i, map_stars):
			box.add_child(UI.stars_row(int(map_stars.get(level.map.id, 0))))
			box.add_child(UI.button(Strings.PLAY, _play.bind(i), true))
		else:
			var lock_row: HBoxContainer = HBoxContainer.new()
			lock_row.add_child(UI.glyph(&"lock", &"text_muted"))
			lock_row.add_child(UI.label(Strings.NEEDS_STARS % level.stars_to_unlock, &"Muted"))
			box.add_child(lock_row)


func _play(index: int) -> void:
	LevelSession.index = index
	Router.goto(play_scene)
