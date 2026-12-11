class_name Credits
extends RefCounted
## Everything the app ships that someone else made, plus what was made for it.
## Keep in step with third_party/LICENSES.md.

const FONT_DIR: String = "res://shared/ui/fonts/"


## Each entry: role, name, by, licence, and the shipped licence file or "".
static func entries() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	out.append({
		"role": Strings.CREDITS_ENGINE,
		"name": "Godot Engine",
		"by": "Juan Linietsky, Ariel Manzur and contributors",
		"licence": "MIT",
		"file": "",
	})
	out.append({
		"role": Strings.CREDITS_FONT,
		"name": "Fredoka",
		"by": "The Fredoka Project Authors",
		"licence": "SIL Open Font License 1.1",
		"file": FONT_DIR + "Fredoka-OFL.txt",
	})
	out.append({
		"role": Strings.CREDITS_FONT,
		"name": "Nunito",
		"by": "The Nunito Project Authors",
		"licence": "SIL Open Font License 1.1",
		"file": FONT_DIR + "Nunito-OFL.txt",
	})
	out.append({
		"role": Strings.CREDITS_AUDIO,
		"name": Strings.CREDITS_AUDIO_BY,
		"by": "",
		"licence": "",
		"file": "",
	})
	out.append({
		"role": Strings.CREDITS_ART,
		"name": Strings.CREDITS_ART_BY,
		"by": "",
		"licence": "",
		"file": "",
	})
	return out


## Font files the app ships, so a test can check each one is credited.
static func shipped_fonts() -> PackedStringArray:
	var out: PackedStringArray = []
	for file: String in DirAccess.get_files_at(FONT_DIR):
		if file.get_extension().to_lower() in ["ttf", "otf", "woff", "woff2"]:
			out.append(file.get_basename())
	return out
