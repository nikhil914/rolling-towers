extends SceneTree
## Draws the launcher icons and the store feature graphic in the game's own
## style: toy pieces on a felt play mat with a wooden toy track.
## Needs a display (for example xvfb-run):
## godot --path . --rendering-driver opengl3 -s res://tools/make_store_art.gd -- <store_dir>
## Writes res://art/icon/{background,foreground,monochrome,icon_192}.png and, in
## <store_dir>, icon_512.png and feature_graphic.png.

const ICON_DIR: String = "res://art/icon/"
const FEATURE_SIZE: Vector2i = Vector2i(1024, 500)
const ICON_LAYER: int = 432
const ICON_STORE: int = 512

var _tokens: UiTokens = UiTokens.load_default()
var _board: UiBoardPalette = _tokens.board_light
var _pal: UiPalette = _tokens.light
var _towers: Array[TdTowerDef] = []


func _initialize() -> void:
	var tower_set: RtTowerSet = load("res://games/rolling_towers/data/towers.tres") as RtTowerSet
	for def: TdTowerDef in tower_set.towers:
		_towers.append(def)
	_run.call_deferred()


func _run() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var store_dir: String = args[0] if args.size() > 0 else "user://store"
	DirAccess.make_dir_recursive_absolute(store_dir)
	var bg: Image = await _render(Vector2i(ICON_LAYER, ICON_LAYER), _draw_icon_back, false)
	bg.save_png(ICON_DIR + "background.png")
	var fg: Image = await _render(Vector2i(ICON_LAYER, ICON_LAYER), _draw_icon_mark, true)
	fg.save_png(ICON_DIR + "foreground.png")
	var mono: Image = await _render(Vector2i.ONE * ICON_LAYER * 4, _draw_icon_mono, true)
	mono.resize(ICON_LAYER, ICON_LAYER, Image.INTERPOLATE_LANCZOS)
	mono.save_png(ICON_DIR + "monochrome.png")
	var full: Image = await _render(Vector2i(ICON_STORE, ICON_STORE), _draw_icon_full, false)
	full.save_png(store_dir.path_join("icon_512.png"))
	var small: Image = full.duplicate() as Image
	small.resize(192, 192, Image.INTERPOLATE_LANCZOS)
	small.save_png(ICON_DIR + "icon_192.png")
	var feature: Image = await _render(FEATURE_SIZE, _draw_feature, false)
	feature.convert(Image.FORMAT_RGB8)
	feature.save_png(store_dir.path_join("feature_graphic.png"))
	print("store art written")
	quit()


func _render(size: Vector2i, painter: Callable, transparent: bool) -> Image:
	var vp: SubViewport = SubViewport.new()
	vp.size = size
	vp.transparent_bg = transparent
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	var canvas: Node2D = Node2D.new()
	canvas.draw.connect(func() -> void: painter.call(canvas, Vector2(size)))
	vp.add_child(canvas)
	root.add_child(vp)
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img: Image = vp.get_texture().get_image()
	vp.queue_free()
	return img


func _draw_icon_back(c: Node2D, size: Vector2) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, size), _board.ground)
	_stitches(c, Rect2(Vector2.ZERO, size).grow(-size.x * 0.06), size.x * 0.035)


## The mark fits the adaptive icon safe zone: the middle 66 percent.
func _draw_icon_mark(c: Node2D, size: Vector2) -> void:
	var s: float = size.x / ICON_LAYER
	var centre: Vector2 = size * 0.5
	var radius: float = 300.0 * s
	var track_centre: Vector2 = centre + Vector2(0, 80.0 * s + radius)
	_track(c, track_centre, radius, 0.45, 34.0 * s)
	_piece(c, centre + Vector2(0, 10) * s, 96.0 * s, 3, _towers[0].color, 2)


## One-colour version for Android themed icons, which use only its alpha: the
## tower and the track as flat shapes, inside the 66 dp safe zone.
func _draw_icon_mono(c: Node2D, size: Vector2) -> void:
	var s: float = size.x / ICON_LAYER
	var centre: Vector2 = size * 0.5
	var ink: Color = Color.WHITE
	var tower: PackedVector2Array = []
	for i: int in 3:
		var a: float = -PI / 2.0 + TAU * i / 3
		tower.append(centre + (Vector2(0, -14) + Vector2(cos(a), sin(a)) * 88.0) * s)
	c.draw_colored_polygon(tower, ink)
	var radius: float = 300.0 * s
	var track: Vector2 = centre + Vector2(0, 62.0 * s + radius)
	var half_span: float = 0.3
	for rail: float in [-12.0, 12.0]:
		c.draw_arc(track, radius + rail * s, -PI / 2.0 - half_span, -PI / 2.0 + half_span, 64, ink, 9.0 * s, true)
	var ties: int = 8
	for i: int in ties + 1:
		var a: float = -PI / 2.0 + lerpf(-half_span, half_span, float(i) / ties)
		var dir: Vector2 = Vector2(cos(a), sin(a))
		c.draw_line(track + dir * (radius - 21.0 * s), track + dir * (radius + 21.0 * s), ink, 8.0 * s, true)


func _draw_icon_full(c: Node2D, size: Vector2) -> void:
	_draw_icon_back(c, size)
	_draw_icon_mark(c, size)


func _draw_feature(c: Node2D, size: Vector2) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, size), _board.ground)
	_stitches(c, Rect2(Vector2.ZERO, size).grow(-18.0), 22.0)
	# Island tiles on the right, toy track sweeping under the pieces.
	var tile: float = 46.0
	var origin: Vector2 = Vector2(770, 70)
	c.draw_rect(Rect2(origin - Vector2.ONE * tile * 0.6, Vector2.ONE * tile * 5.2), _board.water)
	for y: int in 4:
		for x: int in 4:
			var r: Rect2 = Rect2(origin + Vector2(x, y) * tile, Vector2.ONE * tile).grow(-2.0)
			var ground: Color = _board.land_doomed if (x == 0 or y == 0 or x == 3 or y == 3) else _board.land
			c.draw_rect(r, ground.darkened(0.12))
			c.draw_rect(Rect2(r.position, r.size - Vector2(0, 4)), ground)
	var rules: IslandRules = load("res://games/island/data/rules.tres") as IslandRules
	var placed: Array[Vector2i] = [Vector2i(1, 1), Vector2i(2, 1), Vector2i(1, 2)]
	for i: int in placed.size():
		var def: IslandBuilding = rules.buildings[i % rules.buildings.size()]
		var mid: Vector2 = origin + (Vector2(placed[i]) + Vector2.ONE * 0.5) * tile
		var half: float = tile * 0.36
		c.draw_rect(Rect2(mid - Vector2.ONE * half, Vector2.ONE * half * 2.0), def.color)
		c.draw_rect(Rect2(mid - Vector2.ONE * half, Vector2.ONE * half * 2.0), _board.piece_edge, false, 2.0)
		IslandBuilding.draw_glyph(c, def.id, mid, half * 0.75, _board.building_ink)
	var track_centre: Vector2 = Vector2(450, 1060)
	var radius: float = 700.0
	_track(c, track_centre, radius, 0.42, 40.0)
	var xs: Array[float] = [230.0, 450.0, 670.0]
	for i: int in xs.size():
		var dx: float = xs[i] - track_centre.x
		var on_track: Vector2 = Vector2(xs[i], track_centre.y - sqrt(radius * radius - dx * dx))
		var sides: int = [3, 4, 6][i]
		_piece(c, on_track - Vector2(0, 30), 56.0, sides, _towers[i % _towers.size()].color, i)
	var title_font: Font = _font("res://shared/ui/fonts/Fredoka.ttf", 600)
	var body_font: Font = _font("res://shared/ui/fonts/Nunito.ttf", 700)
	var ink: Color = Color.WHITE
	var shade: Color = Color(_pal.text, 0.35)
	for off: Vector2 in [Vector2(3, 4)]:
		c.draw_string(title_font, Vector2(60, 140) + off, "Rolling Towers", HORIZONTAL_ALIGNMENT_LEFT, -1, 88, shade)
	c.draw_string(title_font, Vector2(60, 140), "Rolling Towers", HORIZONTAL_ALIGNMENT_LEFT, -1, 88, ink)
	c.draw_string(body_font, Vector2(64, 196) + Vector2(2, 2), "Three calm strategy puzzles", HORIZONTAL_ALIGNMENT_LEFT, -1, 36, shade)
	c.draw_string(body_font, Vector2(64, 196), "Three calm strategy puzzles", HORIZONTAL_ALIGNMENT_LEFT, -1, 36, ink)


func _font(path: String, weight: int) -> Font:
	var v: FontVariation = FontVariation.new()
	v.base_font = load(path) as FontFile
	v.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): weight}
	return v


func _stitches(c: Node2D, r: Rect2, step: float) -> void:
	var col: Color = Color(1, 1, 1, 0.22)
	var x: float = r.position.x
	while x < r.end.x - step * 0.5:
		c.draw_line(Vector2(x, r.position.y), Vector2(x + step * 0.5, r.position.y), col, 4.0)
		c.draw_line(Vector2(x, r.end.y), Vector2(x + step * 0.5, r.end.y), col, 4.0)
		x += step
	var y: float = r.position.y
	while y < r.end.y - step * 0.5:
		c.draw_line(Vector2(r.position.x, y), Vector2(r.position.x, y + step * 0.5), col, 4.0)
		c.draw_line(Vector2(r.end.x, y), Vector2(r.end.x, y + step * 0.5), col, 4.0)
		y += step


## A wooden track along the top of a circle, half_span radians each side of
## straight up: bed, edges, ties and two rails.
func _track(c: Node2D, centre: Vector2, radius: float, half_span: float, width: float) -> void:
	var a0: float = -PI / 2.0 - half_span
	var a1: float = -PI / 2.0 + half_span
	c.draw_arc(centre, radius, a0, a1, 96, _board.path_edge, width * 1.25, true)
	c.draw_arc(centre, radius, a0, a1, 96, _board.path, width, true)
	var ties: int = 22
	for i: int in ties + 1:
		var a: float = lerpf(a0, a1, float(i) / ties)
		var dir: Vector2 = Vector2(cos(a), sin(a))
		c.draw_line(centre + dir * (radius - width * 0.42), centre + dir * (radius + width * 0.42), _board.rail_tie, width * 0.16, true)
	for side: float in [-0.24, 0.24]:
		c.draw_arc(centre, radius + width * side, a0, a1, 96, _board.rail, width * 0.09, true)


## A toy piece: shadow, body, outline, shine and level pips, as in play.
func _piece(c: Node2D, at: Vector2, r: float, sides: int, color: Color, level: int) -> void:
	c.draw_set_transform(at + Vector2(0, r * 0.62), 0.0, Vector2(1.0, 0.42))
	c.draw_circle(Vector2.ZERO, r * 1.05, _board.shadow)
	c.draw_set_transform(at)
	var pts: PackedVector2Array = []
	var start: float = -PI / 2.0 if sides != 4 else PI / 4.0
	for i: int in sides:
		var a: float = start + TAU * i / sides
		pts.append(Vector2(cos(a), sin(a)) * r)
	c.draw_colored_polygon(pts, color)
	var ring: PackedVector2Array = pts.duplicate()
	ring.append(pts[0])
	c.draw_polyline(ring, _board.piece_edge, r * 0.07, true)
	var shine_at: Vector2 = Vector2(-r * 0.1, r * 0.05) if sides == 3 else Vector2(-r * 0.15, -r * 0.2)
	var shine_r: float = r * (0.3 if sides == 3 else 0.45)
	c.draw_arc(shine_at, shine_r, PI * 1.05, PI * 1.45, 16, _board.piece_shine, r * 0.1, true)
	for i: int in level:
		var pip: Vector2 = Vector2((i - (level - 1) * 0.5) * r * 0.5, r * 0.95)
		c.draw_circle(pip, r * 0.14, _board.level_pip)
		c.draw_arc(pip, r * 0.14, 0.0, TAU, 16, _board.piece_edge, r * 0.04, true)
	c.draw_set_transform(Vector2.ZERO)
