extends GutTest

var tokens: UiTokens


func before_each() -> void:
	tokens = UiTokens.load_default()


func _palettes() -> Array[UiPalette]:
	return [tokens.light, tokens.dark]


func test_text_contrast_meets_aa_on_every_surface() -> void:
	for p: UiPalette in _palettes():
		for surface: Color in [p.bg, p.surface, p.surface_alt]:
			assert_gte(UiPalette.contrast(p.text, surface), 4.5, "text on surface")
		for surface: Color in [p.bg, p.surface]:
			assert_gte(UiPalette.contrast(p.text_muted, surface), 4.5, "muted text on surface")
			assert_gte(UiPalette.contrast(p.primary, surface), 4.5, "primary text on surface")


func test_button_ink_contrast_meets_aa() -> void:
	for p: UiPalette in _palettes():
		assert_gte(UiPalette.contrast(p.on_primary, p.primary), 4.5, "on_primary")
		assert_gte(UiPalette.contrast(p.on_accent, p.accent), 4.5, "on_accent")
		assert_gte(UiPalette.contrast(p.text, p.surface_alt), 4.5, "tonal button")


func test_status_colours_meet_large_text_contrast() -> void:
	for p: UiPalette in _palettes():
		for surface: Color in [p.bg, p.surface]:
			assert_gte(UiPalette.contrast(p.success, surface), 3.0, "success")
			assert_gte(UiPalette.contrast(p.danger, surface), 3.0, "danger")


func test_contrast_maths_matches_known_values() -> void:
	assert_almost_eq(UiPalette.contrast(Color.BLACK, Color.WHITE), 21.0, 0.01)
	assert_almost_eq(UiPalette.contrast(Color.WHITE, Color.WHITE), 1.0, 0.001)


func test_spacing_scale_is_4_8_12_16_24() -> void:
	assert_eq(Array(tokens.spacing_dp), [4.0, 8.0, 12.0, 16.0, 24.0])
	assert_eq(tokens.space(0), tokens.px(4.0))
	assert_eq(tokens.space(99), tokens.px(24.0), "steps clamp to the largest")


func test_touch_target_is_at_least_48dp_on_a_360dp_tall_screen() -> void:
	# The canvas is 1080 px tall. On a 360 dp tall phone one dp is 3 px.
	var px_per_dp_on_small_phone: float = 1080.0 / 360.0
	assert_gte(tokens.px(tokens.min_touch_dp), 48.0 * px_per_dp_on_small_phone)


func test_type_scale_grows_and_respects_text_size() -> void:
	var order: Array[StringName] = [&"Caption", &"Body", &"Title", &"Headline", &"Display"]
	for i: int in range(1, order.size()):
		assert_gt(tokens.font_px(order[i]), tokens.font_px(order[i - 1]), String(order[i]))
	assert_gt(tokens.font_px(&"Body", tokens.text_scales[2]), tokens.font_px(&"Body"))
	assert_gte(tokens.font_px(&"Caption"), 36, "captions stay readable")


func test_unknown_style_falls_back_to_body() -> void:
	assert_eq(tokens.font_px(&"Nope"), tokens.font_px(&"Body"))


func test_theme_builds_for_both_modes() -> void:
	for mode: String in ["light", "dark"]:
		var store: SaveStore = Save.store
		var before: Variant = store.get_setting("theme_mode")
		store.set_setting("theme_mode", mode)
		UI.refresh_theme()
		assert_eq(UI.is_dark(), mode == "dark")
		var theme: Theme = UI.make_theme()
		assert_true(theme.has_stylebox("normal", "PrimaryButton"))
		assert_eq(theme.get_color("font_color", "Label"), UI.pal().text)
		store.set_setting("theme_mode", before)
	UI.refresh_theme()


func test_every_icon_name_draws() -> void:
	var canvas: Control = Control.new()
	add_child_autofree(canvas)
	for icon: String in UiIcons.NAMES:
		var g: UiGlyph = UiGlyph.new(StringName(icon))
		g.size = Vector2(64, 64)
		canvas.add_child(g)
	await wait_process_frames(2)
	assert_eq(canvas.get_child_count(), UiIcons.NAMES.size())


func test_color_aid_swaps_only_listed_roles_and_keeps_alpha() -> void:
	for dark: bool in [false, true]:
		var base: UiBoardPalette = tokens.board(dark)
		var aided: UiBoardPalette = tokens.board(dark, true)
		assert_ne(aided, base, "aid returns a copy")
		assert_false(tokens.board_aid.is_empty(), "aid has colours")
		for role: String in tokens.board_aid:
			assert_true(role in base, role + " is a board role")
			var want: Color = tokens.board_aid[role]
			var got: Color = aided.get(role) as Color
			assert_almost_eq(got.r, want.r, 0.001, role)
			assert_almost_eq(got.a, (base.get(role) as Color).a, 0.001, role + " alpha")
		assert_eq(aided.ground, base.ground, "other roles unchanged")
		assert_ne(base.line_base, tokens.board_aid["line_base"] as Color, "base palette not changed")


func test_color_aid_damage_lines_differ_in_lightness() -> void:
	# Lightness survives every kind of colour blindness, so the three damage
	# lines must differ in it, not only in hue.
	var lines: Array[Color] = []
	for role: String in ["line_base", "line_tower", "line_wall"]:
		lines.append(tokens.board_aid[role] as Color)
	for i: int in lines.size():
		for j: int in range(i + 1, lines.size()):
			assert_gte(UiPalette.contrast(lines[i], lines[j]), 1.5, "lines %d and %d" % [i, j])
