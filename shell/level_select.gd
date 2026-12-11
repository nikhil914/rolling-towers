extends Control
## Level map shared by games that use TdLevelList data: maps sit on a toy track,
## done maps show stars, locked maps are dimmed and the current map pulses.

@export var game_id: String = ""
@export var title: String = ""
@export var levels: TdLevelList
@export_file("*.tscn") var play_scene: String = ""

var _map_stars: Dictionary = {}
var _states: Array[LevelProgress.State] = []
var _nodes: Array[Button] = []
var _selected: int = -1
var _detail: VBoxContainer
var _pulse: Tween


func _ready() -> void:
	_map_stars = Save.store.get_game_value(game_id, "map_stars", {})
	_states = LevelProgress.states(levels, _map_stars)
	var info: GameInfo = GameCatalog.load_default().find(game_id)
	var accent: Color = info.accent if info != null else Color(0, 0, 0, 0)
	var column: VBoxContainer = UI.screen(self, info.motif if info != null else &"dots", accent)
	var header: HBoxContainer = UI.header(column, title, Router.goto_menu)
	var earned: int = TdLevelList.total_stars(_map_stars)
	var possible: int = levels.levels.size() * LevelProgress.MAX_STARS
	header.add_child(UI.glyph(&"star", &"accent", 28.0))
	var total: Label = UI.label(Strings.FRACTION % [earned, possible], &"Title")
	total.accessibility_name = UI.stars_text(earned, possible)
	header.add_child(total)

	var body: HBoxContainer = HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", int(UI.space(4)))
	column.add_child(body)
	var path: UiPathContainer = UiPathContainer.new()
	path.accent = accent
	path.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	path.size_flags_stretch_ratio = 2.0
	body.add_child(path)
	var current: int = LevelProgress.current_index(levels, _map_stars)
	path.progress = current
	for i: int in levels.levels.size():
		path.add_child(_make_node(i))
	var card: PanelContainer = PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	body.add_child(card)
	_detail = VBoxContainer.new()
	card.add_child(_detail)
	_select(current)
	_start_pulse(current)


func _make_node(i: int) -> Control:
	var state: LevelProgress.State = _states[i]
	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override("separation", int(UI.space(1)))
	var b: Button = Button.new()
	b.custom_minimum_size = Vector2.ONE * UI.min_touch() * 1.5
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.pivot_offset = b.custom_minimum_size * 0.5
	b.theme_type_variation = &"PrimaryButton" if state == LevelProgress.State.CURRENT else &""
	b.add_theme_font_size_override("font_size", UI.font_px(&"Headline"))
	var level: TdLevel = levels.levels[i]
	if state == LevelProgress.State.LOCKED:
		var lock: UiGlyph = UiGlyph.new(&"lock", &"text_muted")
		lock.set_anchors_preset(Control.PRESET_FULL_RECT)
		lock.scale_factor = 0.4
		b.add_child(lock)
		b.accessibility_name = "%d. %s, %s" % [i + 1, level.map.display_name, Strings.LOCKED]
	else:
		b.text = str(i + 1)
		b.accessibility_name = "%d. %s, %s" % [i + 1, level.map.display_name, UI.stars_text(LevelProgress.stars_for(levels, _map_stars, i))]
	_round(b)
	b.pressed.connect(_on_node.bind(i))
	box.add_child(b)
	_nodes.append(b)
	if state != LevelProgress.State.LOCKED:
		var stars: HBoxContainer = UI.stars_row(LevelProgress.stars_for(levels, _map_stars, i), 3, 16.0)
		stars.alignment = BoxContainer.ALIGNMENT_CENTER
		box.add_child(stars)
	return box


func _round(b: Button) -> void:
	for state: String in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
		var base: StyleBox = UI.make_theme().get_stylebox(state, b.theme_type_variation if b.theme_type_variation != &"" else &"Button")
		var flat: StyleBoxFlat = base.duplicate() as StyleBoxFlat
		if flat == null:
			continue
		flat.set_corner_radius_all(int(b.custom_minimum_size.x))
		b.add_theme_stylebox_override(state, flat)


func _start_pulse(index: int) -> void:
	if UI.reduce_motion():
		return
	var node: Button = _nodes[index]
	_pulse = create_tween().set_loops()
	_pulse.tween_property(node, "scale", Vector2.ONE * 1.08, 0.6).set_trans(Tween.TRANS_SINE)
	_pulse.tween_property(node, "scale", Vector2.ONE, 0.6).set_trans(Tween.TRANS_SINE)


func _on_node(index: int) -> void:
	if index == _selected and _states[index] != LevelProgress.State.LOCKED:
		_play(index)
		return
	_select(index)


func _select(index: int) -> void:
	_selected = index
	for child: Node in _detail.get_children():
		child.queue_free()
	var level: TdLevel = levels.levels[index]
	_detail.add_child(UI.label("%d. %s" % [index + 1, level.map.display_name], &"Title"))
	_detail.add_child(UI.label(Strings.WAVES % level.waves.waves.size(), &"Muted"))
	if _states[index] == LevelProgress.State.LOCKED:
		var row: HBoxContainer = HBoxContainer.new()
		row.add_child(UI.glyph(&"lock", &"text_muted"))
		var missing: int = LevelProgress.stars_missing(levels, _map_stars, index)
		var need: Label = UI.label(Strings.STAR_TO_GO_ONE if missing == 1 else Strings.STARS_TO_GO % missing, &"Muted")
		need.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		need.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(need)
		_detail.add_child(row)
	else:
		_detail.add_child(UI.stars_row(LevelProgress.stars_for(levels, _map_stars, index)))
		var play: Button = UI.button(Strings.PLAY, _play.bind(index), true)
		play.accessibility_name = "%s %s" % [Strings.PLAY, level.map.display_name]
		_detail.add_child(play)


func _play(index: int) -> void:
	LevelSession.index = index
	Router.goto(play_scene)
