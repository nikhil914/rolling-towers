extends Control
## Rolling Towers map picker.

const GAME_ID: String = "rolling_towers"
const PLAY_SCENE: String = "res://games/rolling_towers/play.tscn"


func _ready() -> void:
	var list: RtLevelList = RtLevelList.load_default()
	var map_stars: Dictionary = Save.store.get_game_value(GAME_ID, "map_stars", {})
	var column: VBoxContainer = UI.screen(self)
	var header: HBoxContainer = HBoxContainer.new()
	column.add_child(header)
	header.add_child(UI.button("Back", Router.goto_menu))
	var title: Label = UI.label("Rolling Towers", UI.TITLE_SIZE, UI.ACCENT)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	header.add_child(UI.label(UI.stars_text(RtLevelList.total_stars(map_stars), list.levels.size() * 3)))

	var row: HBoxContainer = HBoxContainer.new()
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(row)
	for i: int in list.levels.size():
		var level: RtLevel = list.levels[i]
		var card: PanelContainer = PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(card)
		var box: VBoxContainer = VBoxContainer.new()
		card.add_child(box)
		box.add_child(UI.label("%d. %s" % [i + 1, level.map.display_name], 48))
		box.add_child(UI.label("%d waves" % level.waves.waves.size(), 30, UI.MUTED))
		if list.is_unlocked(i, map_stars):
			box.add_child(UI.label(UI.stars_text(int(map_stars.get(level.map.id, 0))), 32, UI.ACCENT))
			box.add_child(UI.button("Play", _play.bind(i)))
		else:
			box.add_child(UI.label("Needs %d stars" % level.stars_to_unlock, 32, UI.MUTED))
			var locked: Button = UI.button("Locked", func() -> void: pass)
			locked.disabled = true
			box.add_child(locked)


func _play(index: int) -> void:
	RtSession.level_index = index
	Router.goto(PLAY_SCENE)
