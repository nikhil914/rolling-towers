class_name UiCoach
extends Control
## First-run teaching overlay: a pointing marker that taps or drags between two
## screen points, plus one short line of text. Never blocks input.

const LOOP_SECONDS: float = 1.6

var _from: Vector2 = Vector2.INF
var _to: Vector2 = Vector2.INF
var _time: float = 0.0
var _chip: PanelContainer
var _label: Label


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)


func _ready() -> void:
	theme = UI.make_theme()
	_chip = PanelContainer.new()
	_chip.theme_type_variation = &"Chip"
	_chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_chip.visible = false
	add_child(_chip)
	_label = UI.label("", &"Title")
	_label.accessibility_live = DisplayServer.LIVE_POLITE
	_chip.add_child(_label)


## Shows a tap marker at a screen point.
func tap(at: Vector2, text: String) -> void:
	_show(at, at, text)


## Shows a marker that moves from one screen point to another, then repeats.
func drag(from: Vector2, to: Vector2, text: String) -> void:
	_show(from, to, text)


## Shows only the line of text, near the top of the screen.
func say(text: String) -> void:
	_from = Vector2.INF
	_to = Vector2.INF
	_label.text = text
	_chip.visible = text != ""
	_chip.reset_size()
	var chip_size: Vector2 = _chip.get_combined_minimum_size()
	_chip.position = Vector2((size.x - chip_size.x) * 0.5, UI.min_touch() + UI.space(4) * 2.0)
	queue_redraw()


func clear() -> void:
	_from = Vector2.INF
	_to = Vector2.INF
	if _chip != null:
		_chip.visible = false
	queue_redraw()


func is_showing() -> bool:
	return _from != Vector2.INF


func _show(from: Vector2, to: Vector2, text: String) -> void:
	if from != _from or to != _to:
		_time = 0.0
	_from = from
	_to = to
	_label.text = text
	_chip.visible = text != ""
	_chip.reset_size()
	var chip_size: Vector2 = _chip.get_combined_minimum_size()
	var anchor: Vector2 = (from + to) * 0.5
	var above: bool = anchor.y > size.y * 0.5
	var y: float = anchor.y - UI.min_touch() - chip_size.y if above else anchor.y + UI.min_touch()
	_chip.position = Vector2(clampf(anchor.x - chip_size.x * 0.5, UI.space(4), size.x - chip_size.x - UI.space(4)), clampf(y, UI.space(4), size.y - chip_size.y - UI.space(4)))
	queue_redraw()


func _process(delta: float) -> void:
	if is_showing():
		_time = fmod(_time + delta / maxf(Engine.time_scale, 0.01), LOOP_SECONDS)
		queue_redraw()


func _draw() -> void:
	if not is_showing():
		return
	var ink: Color = UI.color(&"accent")
	var edge: Color = UI.color(&"on_accent")
	var t: float = _time / LOOP_SECONDS
	var r: float = UI.px(14.0)
	if _from.is_equal_approx(_to):
		var press: float = clampf(sin(t * TAU) * 0.5 + 0.5, 0.0, 1.0)
		var ring: float = r * (1.2 + UI.motion(1.0) * t * 1.6)
		draw_arc(_to, ring, 0.0, TAU, 48, Color(ink, 1.0 - t), UI.px(2.0), true)
		draw_circle(_to, r * (1.0 - 0.15 * press), Color(ink, 0.9))
		draw_arc(_to, r * (1.0 - 0.15 * press), 0.0, TAU, 40, edge, UI.px(1.5), true)
		return
	var move: float = clampf((t - 0.15) / 0.6, 0.0, 1.0)
	move = move * move * (3.0 - 2.0 * move)
	var at: Vector2 = _from.lerp(_to, move)
	var fade: float = 1.0 - clampf((t - 0.85) / 0.15, 0.0, 1.0)
	var dashes: int = 12
	for i: int in dashes:
		if i % 2 == 0:
			draw_line(_from.lerp(_to, float(i) / dashes), _from.lerp(_to, float(i + 1) / dashes), Color(ink, 0.5), UI.px(2.0), true)
	draw_circle(at, r, Color(ink, 0.9 * fade))
	draw_arc(at, r, 0.0, TAU, 40, Color(edge, fade), UI.px(1.5), true)
