class_name UiSheet
extends Control
## Bottom sheet over a dimmed screen. Slides up on open and down on close;
## with reduce motion it only fades. Add content to `body`.

signal closed

var body: VBoxContainer
var _panel: PanelContainer
var _scrim: ColorRect
var _closing: bool = false


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP


func _ready() -> void:
	theme = UI.make_theme()
	_scrim = ColorRect.new()
	_scrim.color = UI.pal().scrim
	_scrim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_scrim)
	var anchor: MarginContainer = MarginContainer.new()
	anchor.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	anchor.grow_vertical = Control.GROW_DIRECTION_BEGIN
	anchor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(anchor)
	var center: CenterContainer = CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	anchor.add_child(center)
	_panel = PanelContainer.new()
	_panel.theme_type_variation = &"Sheet"
	_panel.custom_minimum_size.x = UI.px(360.0)
	center.add_child(_panel)
	body = VBoxContainer.new()
	body.alignment = BoxContainer.ALIGNMENT_CENTER
	_panel.add_child(body)
	_animate_in.call_deferred()


func _animate_in() -> void:
	var seconds: float = UI.tokens().motion_slow
	_scrim.modulate.a = 0.0
	var t: Tween = create_tween().set_parallel().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	t.tween_property(_scrim, "modulate:a", 1.0, seconds)
	if UI.reduce_motion():
		_panel.modulate.a = 0.0
		t.tween_property(_panel, "modulate:a", 1.0, seconds)
	else:
		var rest: float = _panel.position.y
		_panel.position.y = rest + _panel.size.y + UI.space(4)
		t.tween_property(_panel, "position:y", rest, seconds)


func close() -> void:
	if _closing:
		return
	_closing = true
	var seconds: float = UI.tokens().motion_normal
	var t: Tween = create_tween().set_parallel().set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
	t.tween_property(_scrim, "modulate:a", 0.0, seconds)
	if UI.reduce_motion():
		t.tween_property(_panel, "modulate:a", 0.0, seconds)
	else:
		t.tween_property(_panel, "position:y", _panel.position.y + _panel.size.y + UI.space(4), seconds)
	t.chain().tween_callback(func() -> void:
		closed.emit()
		queue_free())
