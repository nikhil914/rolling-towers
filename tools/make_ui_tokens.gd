extends SceneTree
## Rebuilds res://shared/ui/tokens.tres.
## Run: godot --headless --path . -s res://tools/make_ui_tokens.gd


func _init() -> void:
	var t: UiTokens = UiTokens.new()
	t.type_scale_sp = {
		"Caption": 12.0,
		"Body": 14.0,
		"Button": 15.0,
		"Hud": 15.0,
		"Title": 18.0,
		"Headline": 22.0,
		"Display": 32.0,
	}
	t.light = _palette({
		"bg": "f4efe6", "surface": "fffdf8", "surface_alt": "ebe4d6", "outline": "d3c9b6",
		"primary": "1d6a63", "on_primary": "ffffff", "accent": "f2a541", "on_accent": "2a2733",
		"success": "2e7d4f", "danger": "b23a2b", "text": "2a2733", "text_muted": "5c5866",
	}, Color(0.16, 0.15, 0.2, 0.45), 0.07)
	t.dark = _palette({
		"bg": "191c22", "surface": "242830", "surface_alt": "2f343e", "outline": "414857",
		"primary": "5cc2b5", "on_primary": "0f1f1d", "accent": "f5b455", "on_accent": "1e1a12",
		"success": "6cc58e", "danger": "ef7a66", "text": "f2eee6", "text_muted": "aeabb6",
	}, Color(0, 0, 0, 0.6), 0.06)
	t.board_light = _board({
		"ground": "8fae7e", "path": "ead7ac", "path_edge": "c7a874", "rail": "5d4c3d", "rail_tie": "b08458",
		"base": "5464b8", "base_edge": "e8eaf6", "base_text": "ffffff", "wall": "8795a1", "wall_pip": "f2f5f7",
		"hp_fill": "43a047", "slowed": "7e57c2", "warning": "f29e1f", "level_pip": "ffca28", "motor": "78909c",
		"water": "5aa6d6", "deep": "3f8bbd", "land": "ecdcae", "land_doomed": "e0a465", "highlight": "fff3a0",
		"cursor": "ffffff",
	}, {"ground_stitch": Color(1, 1, 1, 0.12), "spot": Color(1, 1, 1, 0.38), "spot_taken": Color(1, 1, 1, 0.12),
		"spot_hover": Color(1, 1, 1, 0.65), "shadow": Color(0.12, 0.18, 0.1, 0.25), "piece_edge": Color(0.1, 0.1, 0.15, 0.45),
		"piece_shine": Color(1, 1, 1, 0.4), "hp_back": Color(0, 0, 0, 0.4), "line_miss": Color(1, 1, 1, 0.45),
		"line_base": Color(0.8, 0.12, 0.1, 0.9), "line_tower": Color(0.95, 0.6, 0.05, 0.85), "line_wall": Color(0.2, 0.45, 0.85, 0.8),
		"valid": Color(1, 1, 1, 0.8), "invalid": Color(1, 0.35, 0.35, 0.6), "grid": Color(0.35, 0.25, 0.1, 0.18),
		"building_ink": Color(0.16, 0.15, 0.2, 0.85)})
	t.board_dark = _board({
		"ground": "3d5243", "path": "8c7655", "path_edge": "6a5940", "rail": "1d1813", "rail_tie": "7a5a3c",
		"base": "6f7fd6", "base_edge": "c5cae9", "base_text": "ffffff", "wall": "6d7a86", "wall_pip": "d7dee4",
		"hp_fill": "66bb6a", "slowed": "b39ddb", "warning": "ffb74d", "level_pip": "ffd54f", "motor": "90a4ae",
		"water": "2f6f99", "deep": "245a80", "land": "a89a73", "land_doomed": "b9824a", "highlight": "fff59d",
		"cursor": "ffffff",
	}, {"ground_stitch": Color(1, 1, 1, 0.06), "spot": Color(1, 1, 1, 0.22), "spot_taken": Color(1, 1, 1, 0.07),
		"spot_hover": Color(1, 1, 1, 0.45), "shadow": Color(0, 0, 0, 0.35), "piece_edge": Color(0, 0, 0, 0.5),
		"piece_shine": Color(1, 1, 1, 0.25), "hp_back": Color(0, 0, 0, 0.55), "line_miss": Color(1, 1, 1, 0.3),
		"line_base": Color(1, 0.35, 0.3, 0.9), "line_tower": Color(1, 0.78, 0.25, 0.8), "line_wall": Color(0.6, 0.8, 1, 0.75),
		"valid": Color(1, 1, 1, 0.75), "invalid": Color(1, 0.45, 0.45, 0.55), "grid": Color(0, 0, 0, 0.2),
		"building_ink": Color(0.08, 0.08, 0.1, 0.85)})
	t.board_aid = {
		"line_base": Color("d55e00"), "line_tower": Color("f0e442"), "line_wall": Color("56b4e9"),
		"invalid": Color("e69f00"), "warning": Color("f0e442"), "hp_fill": Color("0072b2"),
		"land_doomed": Color("e69f00"), "slowed": Color("cc79a7"),
	}
	var err: Error = ResourceSaver.save(t, UiTokens.DEFAULT_PATH)
	print("saved tokens: ", error_string(err))
	quit()


func _board(hex: Dictionary, colors: Dictionary) -> UiBoardPalette:
	var b: UiBoardPalette = UiBoardPalette.new()
	for key: String in hex:
		b.set(key, Color(hex[key]))
	for key: String in colors:
		b.set(key, colors[key])
	return b


func _palette(hex: Dictionary, scrim: Color, motif_alpha: float) -> UiPalette:
	var p: UiPalette = UiPalette.new()
	for key: String in hex:
		p.set(key, Color(hex[key]))
	p.scrim = scrim
	p.motif_alpha = motif_alpha
	return p
