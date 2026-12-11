class_name UI
extends RefCounted
## Shared look for placeholder UI. Sizes are in base pixels at 1920x1080,
## where 48 dp is roughly 72 px on a typical phone.

const FONT_SIZE: int = 40
const TITLE_SIZE: int = 72
const MIN_TOUCH: int = 96
const GAP: int = 24
const BG: Color = Color("1d2b3a")
const PANEL: Color = Color("2c3e50")
const ACCENT: Color = Color("f39c12")
const TEXT: Color = Color("ecf0f1")
const MUTED: Color = Color("95a5a6")

static var _theme: Theme


static func make_theme() -> Theme:
	if _theme != null:
		return _theme
	var t: Theme = Theme.new()
	t.default_font_size = FONT_SIZE
	var normal: StyleBoxFlat = _box(PANEL.lightened(0.1))
	var hover: StyleBoxFlat = _box(PANEL.lightened(0.2))
	var pressed: StyleBoxFlat = _box(ACCENT.darkened(0.2))
	var disabled: StyleBoxFlat = _box(PANEL.darkened(0.2))
	for state: String in ["normal", "focus"]:
		t.set_stylebox(state, "Button", normal)
	t.set_stylebox("hover", "Button", hover)
	t.set_stylebox("hover_pressed", "Button", pressed)
	t.set_stylebox("pressed", "Button", pressed)
	t.set_stylebox("disabled", "Button", disabled)
	t.set_color("font_color", "Button", TEXT)
	t.set_color("font_disabled_color", "Button", MUTED)
	t.set_color("font_color", "Label", TEXT)
	t.set_stylebox("panel", "PanelContainer", _box(PANEL))
	t.set_constant("separation", "VBoxContainer", GAP)
	t.set_constant("separation", "HBoxContainer", GAP)
	t.set_constant("h_separation", "GridContainer", GAP)
	t.set_constant("v_separation", "GridContainer", GAP)
	var grabber: StyleBoxFlat = _box(ACCENT)
	t.set_stylebox("grabber_area", "HSlider", grabber)
	t.set_stylebox("grabber_area_highlight", "HSlider", grabber)
	var slider: StyleBoxFlat = _box(PANEL.lightened(0.1))
	slider.content_margin_top = 12
	slider.content_margin_bottom = 12
	t.set_stylebox("slider", "HSlider", slider)
	_theme = t
	return t


static func _box(color: Color) -> StyleBoxFlat:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = color
	box.set_corner_radius_all(16)
	box.set_content_margin_all(20)
	return box


static func screen(root: Control) -> VBoxContainer:
	root.theme = make_theme()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg: ColorRect = ColorRect.new()
	bg.color = BG
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(bg)
	var margin: MarginContainer = MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 48)
	root.add_child(margin)
	var column: VBoxContainer = VBoxContainer.new()
	margin.add_child(column)
	return column


static func label(text: String, size: int = FONT_SIZE, color: Color = TEXT) -> Label:
	var l: Label = Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l


static func button(text: String, on_pressed: Callable) -> Button:
	var b: Button = Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(MIN_TOUCH * 2, MIN_TOUCH)
	b.pressed.connect(on_pressed)
	return b


static func stars_text(stars: int, total: int = 3) -> String:
	return "Stars %d/%d" % [stars, total]


## Converts density-independent pixels to canvas units for the node's viewport.
## Never returns less than value, so targets stay usable on low-density screens.
static func dp(node: CanvasItem, value: float) -> float:
	var density: float = DisplayServer.screen_get_dpi() / 160.0
	var scale: float = node.get_viewport().get_final_transform().get_scale().x
	if scale <= 0.0:
		scale = 1.0
	return maxf(value * density / scale, value)


## Dimmed full-screen panel with a title, lines of text and a row of buttons.
## buttons holds [text, Callable] pairs.
static func overlay(parent: Node, title: String, lines: PackedStringArray, buttons: Array) -> Control:
	var shade: ColorRect = ColorRect.new()
	shade.color = Color(0, 0, 0, 0.5)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.theme = make_theme()
	parent.add_child(shade)
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.add_child(center)
	var panel: PanelContainer = PanelContainer.new()
	center.add_child(panel)
	var box: VBoxContainer = VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(box)
	var heading: Label = label(title, TITLE_SIZE, ACCENT)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(heading)
	for line: String in lines:
		var l: Label = label(line)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(l)
	var row: HBoxContainer = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_child(row)
	for entry: Array in buttons:
		row.add_child(button(entry[0], entry[1]))
	return shade
