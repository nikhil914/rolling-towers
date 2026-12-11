class_name GameInfo
extends Resource

@export var id: String = ""
@export var title: String = ""
@export_multiline var tagline: String = ""
@export_file("*.tscn") var scene_path: String = ""
@export var unlock_cost: int = 0
