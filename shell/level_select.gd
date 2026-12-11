extends Control
## Map picker shared by games that use TdLevelList data.

@export var game_id: String = ""
@export var title: String = ""
@export var levels: TdLevelList
@export_file("*.tscn") var play_scene: String = ""


func _ready() -> void:
	var map_stars: Dictionary = Save.store.get_game_value(game_id, "map_stars", {})
	var column: VBoxContainer = UI.screen(self)
	var header: HBoxContainer = HBoxContainer.new()
	column.add_child(header)
	header.add_child(UI.button("Back", Router.goto_menu))
	var heading: Label = UI.label(title, UI.TITLE_SIZE, UI.ACCENT)
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(heading)
	header.add_child(UI.label(UI.stars_text(TdLevelList.total_stars(map_stars), levels.levels.size() * 3)))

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
		box.add_child(UI.label("%d. %s" % [i + 1, level.map.display_name], 48))
		box.add_child(UI.label("%d waves" % level.waves.waves.size(), 30, UI.MUTED))
		if levels.is_unlocked(i, map_stars):
			box.add_child(UI.label(UI.stars_text(int(map_stars.get(level.map.id, 0))), 32, UI.ACCENT))
			box.add_child(UI.button("Play", _play.bind(i)))
		else:
			box.add_child(UI.label("Needs %d stars" % level.stars_to_unlock, 32, UI.MUTED))
			var locked: Button = UI.button("Locked", func() -> void: pass)
			locked.disabled = true
			box.add_child(locked)


func _play(index: int) -> void:
	LevelSession.index = index
	Router.goto(play_scene)
