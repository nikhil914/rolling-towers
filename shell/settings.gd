extends Control


func _ready() -> void:
	var column: VBoxContainer = UI.screen(self)
	var header: HBoxContainer = HBoxContainer.new()
	column.add_child(header)
	header.add_child(UI.button("Back", Router.goto_menu))
	var title: Label = UI.label("Settings", UI.TITLE_SIZE, UI.ACCENT)
	header.add_child(title)

	var grid: GridContainer = GridContainer.new()
	grid.columns = 2
	column.add_child(grid)
	_add_slider(grid, "Music volume", "music_volume")
	_add_slider(grid, "Sound effects", "sfx_volume")
	_add_toggle(grid, "Vibration", "haptics")
	_add_toggle(grid, "Slow motion while dragging", "slow_motion")


func _add_slider(grid: GridContainer, text: String, key: String) -> void:
	grid.add_child(UI.label(text))
	var slider: HSlider = HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.05
	slider.value = float(Save.store.get_setting(key))
	slider.custom_minimum_size = Vector2(640, UI.MIN_TOUCH)
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.value_changed.connect(func(v: float) -> void: Save.set_setting(key, v))
	grid.add_child(slider)


func _add_toggle(grid: GridContainer, text: String, key: String) -> void:
	grid.add_child(UI.label(text))
	var toggle: Button = Button.new()
	toggle.toggle_mode = true
	toggle.button_pressed = bool(Save.store.get_setting(key))
	toggle.text = "On" if toggle.button_pressed else "Off"
	toggle.custom_minimum_size = Vector2(UI.MIN_TOUCH * 2, UI.MIN_TOUCH)
	toggle.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	toggle.toggled.connect(func(on: bool) -> void:
		toggle.text = "On" if on else "Off"
		Save.set_setting(key, on))
	grid.add_child(toggle)
