extends SceneTree
## Saves a PNG of each listed scene for review and store pages.
## Run with a display (for example under xvfb-run):
## godot --path . --rendering-driver opengl3 --resolution 1920x1080 -s res://tools/screenshots.gd -- <out_dir> <light|dark> [scene ...]

const DEFAULT_SCENES: PackedStringArray = [
	"res://shell/main_menu.tscn",
	"res://shell/settings.tscn",
	"res://games/rolling_towers/main.tscn",
	"res://games/rolling_towers/play.tscn",
	"res://games/friendly_fire/main.tscn",
	"res://games/friendly_fire/play.tscn",
	"res://games/island/main.tscn",
	"res://games/island/play.tscn",
]
const SETTLE_FRAMES: int = 45


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var out_dir: String = args[0] if args.size() > 0 else "user://screenshots"
	var mode: String = args[1] if args.size() > 1 else "light"
	var scenes: PackedStringArray = args.slice(2) if args.size() > 2 else DEFAULT_SCENES
	DirAccess.make_dir_recursive_absolute(out_dir)
	var save: Node = root.get_node("Save")
	(save.get("store") as SaveStore).set_setting("theme_mode", mode)
	UI.refresh_theme()
	for path: String in scenes:
		change_scene_to_file(path)
		for i: int in SETTLE_FRAMES:
			await process_frame
		var img: Image = root.get_texture().get_image()
		var name: String = path.trim_prefix("res://").replace("/", "_").trim_suffix(".tscn")
		img.save_png(out_dir.path_join("%s_%s.png" % [name, mode]))
		print("saved ", name)
	quit()
