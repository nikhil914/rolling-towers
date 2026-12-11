extends GutTest

const SCENES: PackedStringArray = [
	"res://shell/main_menu.tscn",
	"res://shell/settings.tscn",
	"res://shell/credits.tscn",
	"res://games/island/main.tscn",
	"res://games/island/play.tscn",
	"res://games/rolling_towers/main.tscn",
	"res://games/friendly_fire/main.tscn",
]


func test_shell_scenes_build_without_errors() -> void:
	for path: String in SCENES:
		var packed: PackedScene = load(path) as PackedScene
		assert_not_null(packed, path)
		var scene: Node = packed.instantiate()
		add_child_autofree(scene)
		assert_gt(scene.get_child_count(), 0, path)
