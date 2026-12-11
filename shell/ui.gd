class_name UI
extends RefCounted
## Shared look built from UiTokens. Screens use these helpers instead of
## hard-coded sizes and colours. Label and button looks are theme type
## variations, so a theme change restyles every open screen at once.

const DISPLAY_FONT: String = "res://shared/ui/fonts/Fredoka.ttf"
const BODY_FONT: String = "res://shared/ui/fonts/Nunito.ttf"
## Label styles, each a theme type variation of Label.
const LABEL_STYLES: PackedStringArray = ["Caption", "Body", "Muted", "Hud", "Title", "Headline", "Display", "Primary", "Success", "Danger"]

## Cached state lives in Engine metadata: script static variables that hold
## objects keep their scripts alive past exit and show up as leaks.
const _META: StringName = &"ui_state"


static func _state() -> Dictionary:
	if not Engine.has_meta(_META):
		Engine.set_meta(_META, {"tokens": UiTokens.load_default(), "theme": null, "dark": false, "text_scale": 1.0})
	return Engine.get_meta(_META) as Dictionary


static func tokens() -> UiTokens:
	return _state()["tokens"] as UiTokens


static func px(dp: float) -> float:
	return tokens().px(dp)


static func space(step: int) -> float:
	return tokens().space(step)


static func min_touch() -> float:
	return px(tokens().min_touch_dp)


static func font_px(style: StringName) -> int:
	return tokens().font_px(style, float(_state()["text_scale"]))


static func pal() -> UiPalette:
	return tokens().palette(bool(_state()["dark"]))


static func board() -> UiBoardPalette:
	var state: Dictionary = _state()
	if not state.has("board"):
		state["board"] = tokens().board(is_dark(), bool(_setting("color_aid", false)))
	return state["board"] as UiBoardPalette


static func color(role: StringName) -> Color:
	return pal().get(role) as Color


static func is_dark() -> bool:
	return bool(_state()["dark"])


static func _setting(key: String, fallback: Variant) -> Variant:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	var save: Node = tree.root.get_node_or_null("Save") if tree != null else null
	if save == null:
		return fallback
	return (save.get("store") as SaveStore).get_setting(key)


## True when the player or the system asks for less motion.
static func reduce_motion() -> bool:
	return bool(_setting("reduce_motion", false)) or DisplayServer.accessibility_should_reduce_animation()


## Scales a duration or distance down when reduce motion is on.
static func motion(value: float) -> float:
	return value * (tokens().reduce_motion_factor if reduce_motion() else 1.0)


static func make_theme() -> Theme:
	if _state()["theme"] == null:
		refresh_theme()
	return _state()["theme"] as Theme


## Re-reads the theme and text size settings and restyles the shared Theme in place.
static func refresh_theme() -> void:
	var mode: String = str(_setting("theme_mode", "system"))
	var state: Dictionary = _state()
	state["dark"] = mode == "dark" or (mode == "system" and DisplayServer.is_dark_mode_supported() and DisplayServer.is_dark_mode())
	state["text_scale"] = float(_setting("text_scale", 1.0))
	state.erase("board")
	if state["theme"] == null:
		state["theme"] = Theme.new()
	_build(state["theme"] as Theme)


## Drops the cached theme and tokens so nothing is held at exit.
static func release() -> void:
	if Engine.has_meta(_META):
		Engine.remove_meta(_META)


static func _font(path: String, weight: int) -> Font:
	var base: FontFile = load(path) as FontFile
	var v: FontVariation = FontVariation.new()
	v.base_font = base
	v.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): weight}
	return v


static func _build(t: Theme) -> void:
	var tk: UiTokens = tokens()
	var p: UiPalette = pal()
	var dark: bool = is_dark()
	var body: Font = _font(BODY_FONT, tk.body_weight)
	var display: Font = _font(DISPLAY_FONT, tk.display_weight)
	t.default_font = body
	t.default_font_size = font_px(&"Body")

	# Labels
	t.set_color("font_color", "Label", p.text)
	t.set_font_size("font_size", "Label", font_px(&"Body"))
	for style: String in LABEL_STYLES:
		t.set_type_variation(style, "Label")
	t.set_font_size("font_size", "Caption", font_px(&"Caption"))
	t.set_color("font_color", "Caption", p.text_muted)
	t.set_color("font_color", "Muted", p.text_muted)
	t.set_font_size("font_size", "Hud", font_px(&"Hud"))
	t.set_font("font", "Hud", display)
	t.set_color("font_color", "Hud", p.text)
	for style: String in ["Title", "Headline", "Display"]:
		t.set_font("font", style, display)
		t.set_font_size("font_size", style, font_px(StringName(style)))
	t.set_color("font_color", "Display", p.primary)
	t.set_color("font_color", "Headline", p.text)
	t.set_color("font_color", "Primary", p.primary)
	t.set_color("font_color", "Success", p.success)
	t.set_color("font_color", "Danger", p.danger)

	# Buttons: tonal by default, filled for PrimaryButton.
	var r: float = px(tk.radius_dp)
	_button_styles(t, "Button", p.surface_alt, p.text, p.outline, r)
	t.set_type_variation("PrimaryButton", "Button")
	_button_styles(t, "PrimaryButton", p.primary, p.on_primary, p.primary, r)
	t.set_type_variation("FlatButton", "Button")
	_button_styles(t, "FlatButton", Color(p.surface_alt, 0.0), p.text, Color(p.outline, 0.0), r)
	for type: String in ["Button", "PrimaryButton", "FlatButton"]:
		t.set_font("font", type, display)
		t.set_font_size("font_size", type, font_px(&"Button"))
		t.set_constant("h_separation", type, int(space(2)))

	# Panels
	var card: StyleBoxFlat = _box(p.surface, px(tk.radius_large_dp), space(3))
	card.shadow_color = Color(0, 0, 0, 0.12 if not dark else 0.35)
	card.shadow_size = int(px(tk.elevation_dp))
	card.shadow_offset = Vector2(0, px(tk.elevation_dp) * 0.5)
	t.set_stylebox("panel", "PanelContainer", card)
	t.set_type_variation("Bar", "PanelContainer")
	var bar: StyleBoxFlat = _box(Color(p.surface, 0.94), 0.0, space(2))
	bar.content_margin_left = space(4)
	bar.content_margin_right = space(4)
	t.set_stylebox("panel", "Bar", bar)
	t.set_type_variation("Sheet", "PanelContainer")
	var sheet: StyleBoxFlat = _box(p.surface, px(tk.radius_large_dp), space(4))
	sheet.corner_radius_bottom_left = 0
	sheet.corner_radius_bottom_right = 0
	sheet.content_margin_bottom = space(3)
	sheet.shadow_color = Color(0, 0, 0, 0.2)
	sheet.shadow_size = int(px(tk.elevation_dp) * 2.0)
	t.set_stylebox("panel", "Sheet", sheet)
	t.set_type_variation("Chip", "PanelContainer")
	var chip: StyleBoxFlat = _box(Color(p.surface, 0.92), px(tk.radius_large_dp), space(2))
	chip.content_margin_left = space(3)
	chip.content_margin_right = space(3)
	t.set_stylebox("panel", "Chip", chip)

	# Containers
	for type: String in ["VBoxContainer", "HBoxContainer"]:
		t.set_constant("separation", type, int(space(3)))
	t.set_constant("h_separation", "GridContainer", int(space(3)))
	t.set_constant("v_separation", "GridContainer", int(space(3)))

	# Sliders
	var track: StyleBoxFlat = _box(p.surface_alt, px(tk.radius_small_dp), 0.0)
	track.content_margin_top = px(3.0)
	track.content_margin_bottom = px(3.0)
	t.set_stylebox("slider", "HSlider", track)
	var fill: StyleBoxFlat = _box(p.primary, px(tk.radius_small_dp), 0.0)
	fill.content_margin_top = px(3.0)
	fill.content_margin_bottom = px(3.0)
	t.set_stylebox("grabber_area", "HSlider", fill)
	t.set_stylebox("grabber_area_highlight", "HSlider", fill)
	var knob: Texture2D = _circle_texture(int(px(22.0)), p.primary)
	t.set_icon("grabber", "HSlider", knob)
	t.set_icon("grabber_highlight", "HSlider", knob)
	t.set_icon("grabber_disabled", "HSlider", knob)
	t.set_constant("center_grabber", "HSlider", 1)
	var focus: StyleBoxFlat = _focus_ring(p.primary, px(tk.radius_small_dp))
	t.set_stylebox("focus", "HSlider", focus)

	# Scroll bars stay thin and out of the way.
	var grab: StyleBoxFlat = _box(Color(p.text_muted, 0.5), px(4.0), 0.0)
	grab.content_margin_left = px(2.0)
	grab.content_margin_right = px(2.0)
	t.set_stylebox("grabber", "VScrollBar", grab)
	t.set_stylebox("grabber_highlight", "VScrollBar", grab)
	t.set_stylebox("grabber_pressed", "VScrollBar", grab)
	t.set_stylebox("scroll", "VScrollBar", StyleBoxEmpty.new())

	# Dialogs
	t.set_stylebox("panel", "AcceptDialog", _box(p.surface, px(tk.radius_large_dp), space(4)))
	t.set_stylebox("embedded_border", "Window", _box(p.surface, px(tk.radius_large_dp), space(4)))
	t.set_color("title_color", "Window", p.text)
	t.set_font("title_font", "Window", display)
	t.set_font_size("title_font_size", "Window", font_px(&"Title"))


static func _button_styles(t: Theme, type: String, fill: Color, ink: Color, edge: Color, radius: float) -> void:
	var tk: UiTokens = tokens()
	var pad: float = space(1)
	var normal: StyleBoxFlat = _box(fill, radius, pad)
	normal.content_margin_left = space(4)
	normal.content_margin_right = space(4)
	normal.border_color = edge
	normal.set_border_width_all(int(px(tk.outline_dp)))
	var hover: StyleBoxFlat = normal.duplicate() as StyleBoxFlat
	hover.bg_color = fill.lerp(ink, 0.08) if fill.a > 0.0 else Color(ink, 0.08)
	var pressed: StyleBoxFlat = normal.duplicate() as StyleBoxFlat
	pressed.bg_color = fill.lerp(ink, 0.18) if fill.a > 0.0 else Color(ink, 0.16)
	pressed.content_margin_top = pad + px(1.0)
	pressed.content_margin_bottom = pad - px(1.0)
	var disabled: StyleBoxFlat = normal.duplicate() as StyleBoxFlat
	disabled.bg_color = Color(fill, fill.a * 0.45)
	disabled.border_color = Color(edge, edge.a * 0.45)
	t.set_stylebox("normal", type, normal)
	t.set_stylebox("hover", type, hover)
	t.set_stylebox("pressed", type, pressed)
	t.set_stylebox("hover_pressed", type, pressed)
	t.set_stylebox("disabled", type, disabled)
	t.set_stylebox("focus", type, _focus_ring(pal().primary if type != "PrimaryButton" else pal().text, radius))
	t.set_color("font_color", type, ink)
	t.set_color("font_hover_color", type, ink)
	t.set_color("font_pressed_color", type, ink)
	t.set_color("font_hover_pressed_color", type, ink)
	t.set_color("font_focus_color", type, ink)
	t.set_color("font_disabled_color", type, Color(ink, 0.45))
	t.set_color("icon_normal_color", type, ink)


static func _focus_ring(color: Color, radius: float) -> StyleBoxFlat:
	var ring: StyleBoxFlat = StyleBoxFlat.new()
	ring.draw_center = false
	ring.border_color = color
	ring.set_border_width_all(int(px(tokens().focus_ring_dp)))
	ring.set_corner_radius_all(int(radius))
	ring.set_expand_margin_all(px(2.0))
	return ring


static func _box(color: Color, radius: float, margin: float) -> StyleBoxFlat:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = color
	box.set_corner_radius_all(int(radius))
	box.set_content_margin_all(margin)
	box.anti_aliasing = true
	return box


static func _circle_texture(diameter: int, color: Color) -> Texture2D:
	var img: Image = Image.create(diameter, diameter, false, Image.FORMAT_RGBA8)
	var r: float = diameter * 0.5
	for y: int in diameter:
		for x: int in diameter:
			var d: float = Vector2(x + 0.5 - r, y + 0.5 - r).length()
			img.set_pixel(x, y, Color(color, clampf(r - d, 0.0, 1.0)))
	return ImageTexture.create_from_image(img)


## Fills root with a themed backdrop and a padded column, and returns the column.
static func screen(root: Control, motif: StringName = &"dots", accent: Color = Color(0, 0, 0, 0)) -> VBoxContainer:
	root.theme = make_theme()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(UiBackdrop.new(motif, accent))
	var margin: MarginContainer = MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "right"]:
		margin.add_theme_constant_override("margin_" + side, int(space(4)))
	for side: String in ["top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, int(space(3)))
	root.add_child(margin)
	var column: VBoxContainer = VBoxContainer.new()
	column.add_theme_constant_override("separation", int(space(3)))
	margin.add_child(column)
	focus_first.call_deferred(column)
	return column


## Gives keyboard and switch users a starting point. The focus ring stays
## hidden until they move focus, so touch users never see it.
static func focus_first(target: Variant) -> void:
	if not is_instance_valid(target) or not (target as Control).is_inside_tree():
		return
	var root: Control = target as Control
	var focused: Control = root.get_viewport().gui_get_focus_owner()
	if focused != null:
		return
	var first: Control = root.find_next_valid_focus()
	if first != null and root.is_ancestor_of(first):
		first.grab_focus(true)


## Header row with an optional back button and a title. Returns the row so
## callers can add trailing actions.
static func header(column: Container, title: String, on_back: Callable = Callable()) -> HBoxContainer:
	var row: HBoxContainer = HBoxContainer.new()
	column.add_child(row)
	if on_back.is_valid():
		row.add_child(icon_button(&"back", Strings.BACK, on_back))
	var heading: Label = label(title, &"Headline")
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	heading.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	row.add_child(heading)
	return row


static func label(text: String, style: StringName = &"") -> Label:
	var l: Label = Label.new()
	l.text = text
	if style != &"":
		l.theme_type_variation = style
	return l


static func button(text: String, on_pressed: Callable, primary: bool = false) -> Button:
	var b: Button = Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(min_touch() * 2.0, min_touch())
	if primary:
		b.theme_type_variation = &"PrimaryButton"
	b.pressed.connect(tap_feedback)
	b.pressed.connect(on_pressed)
	return b


## Short click sound for buttons.
static func tap_feedback() -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	var audio: Node = tree.root.get_node_or_null("Audio") if tree != null else null
	if audio != null:
		audio.call("play_sfx", "tap")


## Square icon button. The text becomes its tooltip and screen-reader name.
static func icon_button(icon: StringName, text: String, on_pressed: Callable, primary: bool = false) -> Button:
	var b: Button = Button.new()
	b.custom_minimum_size = Vector2.ONE * min_touch()
	b.tooltip_text = text
	b.accessibility_name = text
	if primary:
		b.theme_type_variation = &"PrimaryButton"
	var glyph: UiGlyph = UiGlyph.new(icon, &"on_primary" if primary else &"text")
	glyph.set_anchors_preset(Control.PRESET_FULL_RECT)
	b.add_child(glyph)
	b.pressed.connect(tap_feedback)
	b.pressed.connect(on_pressed)
	return b


## A small icon drawn inline, for example a star or coin next to a number.
static func glyph(icon: StringName, role: StringName = &"text", size_dp: float = 20.0) -> UiGlyph:
	var g: UiGlyph = UiGlyph.new(icon, role)
	g.custom_minimum_size = Vector2.ONE * px(size_dp)
	g.scale_factor = 1.0
	return g


## Row of filled and empty stars.
static func stars_row(stars: int, total: int = 3, size_dp: float = 20.0) -> HBoxContainer:
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", int(space(0)))
	row.accessibility_name = stars_text(stars, total)
	for i: int in total:
		row.add_child(glyph(&"star" if i < stars else &"star_empty", &"accent" if i < stars else &"text_muted", size_dp))
	return row


static func stars_text(stars: int, total: int = 3) -> String:
	return Strings.STARS % [stars, total]


## Converts density-independent pixels to canvas units for the node's viewport.
## Never returns less than value, so targets stay usable on low-density screens.
static func dp(node: CanvasItem, value: float) -> float:
	var density: float = DisplayServer.screen_get_dpi() / 160.0
	var scale: float = node.get_viewport().get_final_transform().get_scale().x
	if scale <= 0.0:
		scale = 1.0
	return maxf(value * density / scale, value)


## Bottom sheet with a title, optional stars, lines of text and a row of
## buttons. buttons holds [text, Callable] pairs; the first is the primary
## action. stars >= 0 shows a row of stars that pop in one by one.
## tone colours the title: &"Success", &"Danger" or &"" for plain.
static func overlay(parent: Node, title: String, lines: PackedStringArray, buttons: Array, stars: int = -1, tone: StringName = &"") -> UiSheet:
	var sheet: UiSheet = UiSheet.new()
	parent.add_child(sheet)
	var box: VBoxContainer = sheet.body
	var heading: Label = label(title, &"Headline")
	if tone != &"":
		heading.add_theme_color_override("font_color", color(&"success" if tone == &"Success" else &"danger"))
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.accessibility_live = DisplayServer.LIVE_ASSERTIVE
	box.add_child(heading)
	if stars >= 0:
		var row: HBoxContainer = stars_row(stars, 3, 36.0)
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		box.add_child(row)
		_pop_stars(row, stars)
	for line: String in lines:
		var l: Label = label(line, &"Muted")
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = px(320.0)
		box.add_child(l)
	var buttons_row: HBoxContainer = HBoxContainer.new()
	buttons_row.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_child(buttons_row)
	for i: int in buttons.size():
		var entry: Array = buttons[i]
		var b: Button = button(entry[0], entry[1], i == 0)
		buttons_row.add_child(b)
		if i == 0:
			b.grab_focus.call_deferred(true)
	return sheet


static func _star_chime(index: int) -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	var audio: Node = tree.root.get_node_or_null("Audio") if tree != null else null
	if audio != null:
		audio.call("play_sfx", "star", pow(2.0, index * 4.0 / 12.0))


## Earned stars grow in one after another; skipped with reduce motion.
static func _pop_stars(row: HBoxContainer, earned: int) -> void:
	if reduce_motion() or earned <= 0:
		return
	var step: float = tokens().motion_fast
	for i: int in earned:
		var star: Control = row.get_child(i) as Control
		star.pivot_offset = star.custom_minimum_size * 0.5
		star.scale = Vector2.ZERO
		var t: Tween = star.create_tween()
		t.tween_interval(tokens().motion_slow + step * i * 2.0)
		t.tween_callback(_star_chime.bind(i))
		t.tween_property(star, "scale", Vector2.ONE * 1.25, step).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_property(star, "scale", Vector2.ONE, step)
