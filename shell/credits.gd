extends Control
## Credits: who made the engine, fonts, sounds and art, with their licences.

const SETTINGS_SCENE: String = "res://shell/settings.tscn"


func _ready() -> void:
	var column: VBoxContainer = UI.screen(self)
	UI.header(column, Strings.CREDITS, func() -> void: Router.goto(SETTINGS_SCENE))
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	var card: PanelContainer = PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(card)
	var list: VBoxContainer = VBoxContainer.new()
	list.add_theme_constant_override("separation", int(UI.space(4)))
	card.add_child(list)
	var intro: Label = UI.label(Strings.CREDITS_INTRO, &"Muted")
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	list.add_child(intro)
	for entry: Dictionary in Credits.entries():
		list.add_child(_entry(entry))
	var engine_title: Label = UI.label(Strings.CREDITS_LICENCE % "Godot Engine", &"Title")
	list.add_child(engine_title)
	var engine_text: Label = UI.label(Engine.get_license_text(), &"Caption")
	engine_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	list.add_child(engine_text)
	var parts: PackedStringArray = []
	for info: Dictionary in Engine.get_copyright_info():
		parts.append(str(info["name"]))
	var includes: Label = UI.label(Strings.CREDITS_ENGINE_PARTS % ", ".join(parts), &"Caption")
	includes.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	list.add_child(includes)


func _entry(entry: Dictionary) -> Control:
	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override("separation", 0)
	box.add_child(UI.label(str(entry["role"]), &"Caption"))
	box.add_child(UI.label(str(entry["name"]), &"Title"))
	var spoken: PackedStringArray = [str(entry["role"]), str(entry["name"])]
	if str(entry["by"]) != "":
		box.add_child(UI.label(str(entry["by"]), &"Body"))
		spoken.append(str(entry["by"]))
	if str(entry["licence"]) != "":
		var licence: String = Strings.CREDITS_LICENCE % str(entry["licence"])
		box.add_child(UI.label(licence, &"Muted"))
		spoken.append(licence)
	if str(entry["file"]) != "":
		var file: FileAccess = FileAccess.open(str(entry["file"]), FileAccess.READ)
		if file != null:
			var first: String = file.get_line()
			box.add_child(UI.label(first, &"Muted"))
	box.accessibility_name = ", ".join(spoken)
	return box


func handle_back() -> bool:
	Router.goto(SETTINGS_SCENE)
	return true
