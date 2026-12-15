extends Control
## Level map shared by games that use TdLevelList data: maps sit on a toy track,
## done maps show stars, locked maps are dimmed and the current map pulses.
## Long lists show one chapter of the track at a time.

## Nodes per row when a chapter is too long for one row.
const ROW_SIZE: int = 5

@export var game_id: String = ""
@export var title: String = ""
@export var levels: TdLevelList
@export_file("*.tscn") var play_scene: String = ""

var _map_stars: Dictionary = {}
var _states: Array[LevelProgress.State] = []
var _nodes: Dictionary = {}
var _selected: int = -1
var _current: int = 0
var _chapter: int = 0
var _detail: VBoxContainer
var _path: UiPathContainer
var _chapter_label: Label
var _chapter_stars: Label
var _prev_chapter: Button
var _next_chapter: Button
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

	_current = LevelProgress.current_index(levels, _map_stars)
	_chapter = levels.chapter_of(_current)
	if levels.chapter_count() > 1:
		column.add_child(_make_chapter_bar())

	var body: HBoxContainer = HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", int(UI.space(4)))
	column.add_child(body)
	_path = UiPathContainer.new()
	_path.accent = accent
	_path.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_path.size_flags_stretch_ratio = 2.0
	if levels.chapter_size > ROW_SIZE:
		_path.per_row = ROW_SIZE
		_path.node_half = _node_size() * 0.5
	body.add_child(_path)
	var card: PanelContainer = PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	body.add_child(card)
	_detail = VBoxContainer.new()
	card.add_child(_detail)
	_show_chapter(_chapter)


func _make_chapter_bar() -> Control:
	var row: HBoxContainer = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", int(UI.space(3)))
	_prev_chapter = UI.icon_button(&"back", Strings.CHAPTER_PREVIOUS, func() -> void: _show_chapter(_chapter - 1))
	row.add_child(_prev_chapter)
	_chapter_label = UI.label("", &"Title")
	_chapter_label.accessibility_live = DisplayServer.LIVE_POLITE
	row.add_child(_chapter_label)
	row.add_child(UI.glyph(&"star", &"accent", 20.0))
	_chapter_stars = UI.label("", &"Muted")
	row.add_child(_chapter_stars)
	_next_chapter = UI.icon_button(&"next", Strings.CHAPTER_NEXT, func() -> void: _show_chapter(_chapter + 1))
	row.add_child(_next_chapter)
	return row


func _show_chapter(chapter: int) -> void:
	_chapter = clampi(chapter, 0, levels.chapter_count() - 1)
	if _pulse != null:
		_pulse.kill()
		_pulse = null
	for child: Node in _path.get_children():
		_path.remove_child(child)
		child.queue_free()
	_nodes.clear()
	var span: Vector2i = levels.chapter_range(_chapter)
	for i: int in range(span.x, span.y):
		_path.add_child(_make_node(i))
	_path.progress = clampi(_current - span.x, 0, span.y - span.x) if _current >= span.x else 0
	_path.queue_redraw()
	if _chapter_label != null:
		_chapter_label.text = Strings.CHAPTER % [_chapter + 1, levels.chapter_name(_chapter)]
		var stars: Vector2i = levels.chapter_stars(_chapter, _map_stars)
		_chapter_stars.text = Strings.FRACTION % [stars.x, stars.y]
		_chapter_stars.accessibility_name = UI.stars_text(stars.x, stars.y)
		_prev_chapter.disabled = _chapter == 0
		_next_chapter.disabled = _chapter == levels.chapter_count() - 1
	var pick: int = _current if levels.chapter_of(_current) == _chapter else span.x
	_select(pick)
	if _nodes.has(_current):
		_start_pulse(_current)


func _make_node(i: int) -> Control:
	var state: LevelProgress.State = _states[i]
	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override("separation", int(UI.space(1)))
	var b: Button = Button.new()
	b.custom_minimum_size = Vector2.ONE * _node_size()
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
	_nodes[i] = b
	if state != LevelProgress.State.LOCKED:
		var stars: HBoxContainer = UI.stars_row(LevelProgress.stars_for(levels, _map_stars, i), 3, 16.0)
		stars.alignment = BoxContainer.ALIGNMENT_CENTER
		box.add_child(stars)
	return box


## Chapters show two rows of smaller nodes; short lists keep one row of big ones.
func _node_size() -> float:
	return UI.min_touch() * (1.15 if _path.per_row > 0 else 1.5)


func _round(b: Button) -> void:
	for state: String in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
		var base: StyleBox = UI.make_theme().get_stylebox(state, b.theme_type_variation if b.theme_type_variation != &"" else &"Button")
		var flat: StyleBoxFlat = base.duplicate() as StyleBoxFlat
		if flat == null:
			continue
		flat.set_corner_radius_all(int(b.custom_minimum_size.x))
		if _path.per_row > 0:
			# Keep small nodes round: no padding around the number.
			flat.set_content_margin_all(0.0)
		b.add_theme_stylebox_override(state, flat)


func _start_pulse(index: int) -> void:
	if UI.reduce_motion():
		return
	var node: Button = _nodes[index]
	_pulse = node.create_tween().set_loops()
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
	_detail.add_child(UI.label(Strings.WAVES % level.wave_set().waves.size(), &"Muted"))
	if level.note != "":
		var note: Label = UI.label(level.note)
		note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		note.custom_minimum_size.x = UI.px(240.0)
		_detail.add_child(note)
	if _states[index] == LevelProgress.State.LOCKED:
		var row: HBoxContainer = HBoxContainer.new()
		row.add_child(UI.glyph(&"lock", &"text_muted"))
		var missing: int = LevelProgress.stars_missing(levels, _map_stars, index)
		var reason: String = Strings.STAR_TO_GO_ONE if missing == 1 else Strings.STARS_TO_GO % missing
		if missing == 0 and levels.needs_previous(index, _map_stars):
			reason = Strings.CLEAR_TO_OPEN % index
		var need: Label = UI.label(reason, &"Muted")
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
