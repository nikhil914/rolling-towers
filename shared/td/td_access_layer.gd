class_name TdAccessLayer
extends Control
## Invisible, focusable buttons over board points, so keyboard, switch and
## screen reader users can place, pick and slide towers. Touch passes through:
## the buttons ignore the mouse, so taps still reach the board.

## Emitted with the index of the target that was activated.
signal chosen(index: int)
## Emitted with the index of the focused target and -1 or 1 for left or right.
signal nudged(index: int, direction: int)

var _buttons: Array[Button] = []
var _slidable: Array[bool] = []


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Lays out one button per target. Each target is {"at": canvas position,
## "name": spoken name, "slides": whether left and right move it}.
## Buttons are reused by index, so focus stays put while targets move.
func sync(targets: Array[Dictionary]) -> void:
	var side: float = UI.min_touch()
	while _buttons.size() < targets.size():
		var b: Button = Button.new()
		b.theme_type_variation = &"FlatButton"
		b.flat = true
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.focus_mode = Control.FOCUS_ALL
		b.custom_minimum_size = Vector2(side, side)
		b.size = Vector2(side, side)
		var index: int = _buttons.size()
		b.pressed.connect(func() -> void: chosen.emit(index))
		b.gui_input.connect(_on_button_input.bind(index))
		add_child(b)
		_buttons.append(b)
		_slidable.append(false)
	while _buttons.size() > targets.size():
		var last: Button = _buttons.pop_back()
		_slidable.pop_back()
		last.queue_free()
	for i: int in targets.size():
		var t: Dictionary = targets[i]
		var b: Button = _buttons[i]
		b.position = (t["at"] as Vector2) - Vector2(side, side) * 0.5
		var spoken: String = String(t["name"])
		if b.accessibility_name != spoken:
			b.accessibility_name = spoken
		_slidable[i] = bool(t.get("slides", false))


func count() -> int:
	return _buttons.size()


func focus_first() -> void:
	if not _buttons.is_empty():
		_buttons[0].grab_focus()


func focus_index(index: int) -> void:
	if index >= 0 and index < _buttons.size():
		_buttons[index].grab_focus()



func _on_button_input(event: InputEvent, index: int) -> void:
	if index >= _slidable.size() or not _slidable[index] or not event.is_pressed():
		return
	if event.is_action("ui_left"):
		nudged.emit(index, -1)
		_buttons[index].accept_event()
	elif event.is_action("ui_right"):
		nudged.emit(index, 1)
		_buttons[index].accept_event()
