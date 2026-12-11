extends Control
## Stand-in for a game that is not built yet.

@export var title: String = ""


func _ready() -> void:
	var column: VBoxContainer = UI.screen(self)
	UI.header(column, title, Router.goto_menu)
	var soon: Label = UI.label(Strings.COMING_SOON, &"Muted")
	soon.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	soon.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	soon.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(soon)
