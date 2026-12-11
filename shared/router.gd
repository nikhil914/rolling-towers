extends CanvasLayer
## Scene changes with a short fade, and the Android back gesture.
## A scene can handle back itself by defining handle_back() -> bool.

const MENU_SCENE: String = "res://shell/main_menu.tscn"
const FADE_SECONDS: float = 0.25

var _fade: ColorRect
var _busy: bool = false
var _quit_sheet: UiSheet


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_fade = ColorRect.new()
	_fade.color = Color.BLACK
	_fade.modulate.a = 0.0
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_fade)


func goto(scene_path: String) -> void:
	if _busy:
		return
	_busy = true
	_fade.mouse_filter = Control.MOUSE_FILTER_STOP
	var tween_out: Tween = create_tween()
	tween_out.tween_property(_fade, "modulate:a", 1.0, FADE_SECONDS)
	await tween_out.finished
	get_tree().paused = false
	Engine.time_scale = 1.0
	get_tree().change_scene_to_file(scene_path)
	await get_tree().process_frame
	var tween_in: Tween = create_tween()
	tween_in.tween_property(_fade, "modulate:a", 0.0, FADE_SECONDS)
	await tween_in.finished
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_busy = false


func goto_menu() -> void:
	goto(MENU_SCENE)


func go_back() -> void:
	if _busy:
		return
	if _quit_sheet != null:
		_close_quit()
		return
	var current: Node = get_tree().current_scene
	if current != null and current.has_method("handle_back") and bool(current.call("handle_back")):
		return
	if current != null and current.scene_file_path == MENU_SCENE:
		_ask_quit()
	else:
		goto_menu()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		go_back()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		go_back()


func _ask_quit() -> void:
	if _quit_sheet != null:
		return
	var holder: Control = Control.new()
	holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(holder)
	move_child(holder, 0)
	_quit_sheet = UI.overlay(holder, Strings.QUIT_TEXT, [], [[Strings.QUIT_CANCEL, _close_quit], [Strings.QUIT_OK, _quit]])
	_quit_sheet.closed.connect(holder.queue_free)


func _close_quit() -> void:
	if _quit_sheet != null:
		_quit_sheet.close()
		_quit_sheet = null


func _quit() -> void:
	Save.write()
	get_tree().quit()
