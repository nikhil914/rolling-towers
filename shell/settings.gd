extends Control

const THEME_MODES: PackedStringArray = ["system", "light", "dark"]
const CREDITS_SCENE: String = "res://shell/credits.tscn"


func _ready() -> void:
	var column: VBoxContainer = UI.screen(self)
	UI.header(column, Strings.SETTINGS, Router.goto_menu)

	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	var card: PanelContainer = PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(card)
	var grid: GridContainer = GridContainer.new()
	grid.columns = 2
	card.add_child(grid)
	_add_slider(grid, Strings.MUSIC_VOLUME, "music_volume")
	_add_slider(grid, Strings.SFX_VOLUME, "sfx_volume")
	_add_toggle(grid, Strings.VIBRATION, "haptics")
	_add_toggle(grid, Strings.SLOW_MOTION, "slow_motion")
	_add_toggle(grid, Strings.REDUCE_MOTION, "reduce_motion")
	_add_toggle(grid, Strings.COLOR_AID, "color_aid").accessibility_description = Strings.COLOR_AID_NOTE
	_add_choice(grid, Strings.THEME, "theme_mode", [Strings.THEME_SYSTEM, Strings.THEME_LIGHT, Strings.THEME_DARK], Array(THEME_MODES))
	var scales: Array = []
	for s: float in UI.tokens().text_scales:
		scales.append(s)
	_add_choice(grid, Strings.TEXT_SIZE, "text_scale", Array(Strings.TEXT_SIZES), scales)
	_row_label(grid, Strings.TUTORIAL)
	var reset: Button = UI.button(Strings.TUTORIAL_RESET, func() -> void: pass)
	reset.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	reset.pressed.connect(func() -> void:
		Save.store.reset_tutorials()
		Save.write()
		reset.text = Strings.TUTORIAL_RESET_DONE
		reset.disabled = true)
	grid.add_child(reset)

	_row_label(grid, Strings.ABOUT)
	var about: HBoxContainer = HBoxContainer.new()
	about.add_theme_constant_override("separation", int(UI.space(1)))
	var privacy: Button = UI.button(Strings.PRIVACY_POLICY, func() -> void: OS.shell_open(Strings.PRIVACY_URL))
	privacy.accessibility_description = Strings.OPENS_BROWSER
	about.add_child(privacy)
	about.add_child(UI.button(Strings.CREDITS, func() -> void: Router.goto(CREDITS_SCENE)))
	grid.add_child(about)
	grid.add_child(Control.new())
	grid.add_child(UI.label(Strings.VERSION_LINE % str(ProjectSettings.get_setting("application/config/version")), &"Muted"))


func _row_label(grid: GridContainer, text: String) -> Label:
	var l: Label = UI.label(text)
	l.custom_minimum_size.x = UI.px(200.0)
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	grid.add_child(l)
	return l


func _add_slider(grid: GridContainer, text: String, key: String) -> void:
	_row_label(grid, text)
	var slider: HSlider = HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.05
	slider.value = float(Save.store.get_setting(key))
	slider.custom_minimum_size = Vector2(UI.px(240.0), UI.min_touch())
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.accessibility_name = text
	# Dragging applies the volume at once but writes the save only on release;
	# keyboard and screen reader steps write straight away.
	var dragging: Array[bool] = [false]
	slider.drag_started.connect(func() -> void: dragging[0] = true)
	slider.drag_ended.connect(func(_changed: bool) -> void:
		dragging[0] = false
		Save.set_setting(key, slider.value))
	slider.value_changed.connect(func(v: float) -> void:
		if dragging[0]:
			Save.preview_setting(key, v)
		else:
			Save.set_setting(key, v))
	grid.add_child(slider)


func _add_toggle(grid: GridContainer, text: String, key: String) -> Button:
	_row_label(grid, text)
	var toggle: Button = Button.new()
	toggle.toggle_mode = true
	toggle.button_pressed = bool(Save.store.get_setting(key))
	toggle.text = Strings.ON if toggle.button_pressed else Strings.OFF
	toggle.theme_type_variation = &"PrimaryButton" if toggle.button_pressed else &""
	toggle.accessibility_name = text
	toggle.custom_minimum_size = Vector2(UI.min_touch() * 2.0, UI.min_touch())
	toggle.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	toggle.toggled.connect(func(on: bool) -> void:
		toggle.text = Strings.ON if on else Strings.OFF
		toggle.theme_type_variation = &"PrimaryButton" if on else &""
		Save.set_setting(key, on))
	grid.add_child(toggle)
	return toggle


## Segmented row of buttons; exactly one is selected.
func _add_choice(grid: GridContainer, text: String, key: String, labels: Array, values: Array) -> void:
	_row_label(grid, text)
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", int(UI.space(1)))
	var group: ButtonGroup = ButtonGroup.new()
	var current: Variant = Save.store.get_setting(key)
	for i: int in labels.size():
		var b: Button = Button.new()
		b.text = labels[i]
		b.toggle_mode = true
		b.button_group = group
		b.accessibility_name = "%s: %s" % [text, labels[i]]
		b.custom_minimum_size = Vector2(UI.min_touch() * 2.0, UI.min_touch())
		var selected: bool = str(values[i]) == str(current) or (values[i] is float and is_equal_approx(float(values[i]), float(current)))
		b.button_pressed = selected
		b.theme_type_variation = &"PrimaryButton" if selected else &""
		var value: Variant = values[i]
		b.toggled.connect(func(on: bool) -> void:
			b.theme_type_variation = &"PrimaryButton" if on else &""
			if on:
				Save.set_setting(key, value))
		row.add_child(b)
	grid.add_child(row)
