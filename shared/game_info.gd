class_name GameInfo
extends Resource

@export var id: String = ""
@export var title: String = ""
@export_multiline var tagline: String = ""
@export_file("*.tscn") var scene_path: String = ""
@export var unlock_cost: int = 0
## Accent colour of the game's chapter: card stripe and background motif.
@export var accent: Color = Color("2a9d8f")
## Background motif drawn behind the game's screens. See UiBackdrop.
@export var motif: StringName = &"dots"
