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
	var err: Error = ResourceSaver.save(t, UiTokens.DEFAULT_PATH)
	print("saved tokens: ", error_string(err))
	quit()


func _palette(hex: Dictionary, scrim: Color, motif_alpha: float) -> UiPalette:
	var p: UiPalette = UiPalette.new()
	for key: String in hex:
		p.set(key, Color(hex[key]))
	p.scrim = scrim
	p.motif_alpha = motif_alpha
	return p
