extends Control
## Stand-in for a game that is not built yet.

@export var title: String = ""


func _ready() -> void:
	var column: VBoxContainer = UI.screen(self)
	column.add_child(UI.button("Back", Router.goto_menu))
	var heading: Label = UI.label(title, UI.TITLE_SIZE, UI.ACCENT)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.size_flags_vertical = Control.SIZE_EXPAND_FILL
	heading.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	column.add_child(heading)
	column.add_child(UI.label("Coming soon", UI.FONT_SIZE, UI.MUTED))
