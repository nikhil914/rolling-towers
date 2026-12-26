class_name TdEntityView
extends Node2D
## Draws every enemy and projectile of a TdSim in one pass, plus entry warnings.

var sim: TdSim
var _warnings: Array[Dictionary] = []
var _font: Font


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_font = UI.make_theme().default_font


func bind(td_sim: TdSim) -> void:
	sim = td_sim
	_warnings.clear()
	sim.warning.connect(_on_warning)


func _on_warning(path_index: int, seconds_left: float) -> void:
	_warnings.append({"path": path_index, "until": sim.time + seconds_left})


var _drew_something: bool = false


## Redraws only while something is on the board, plus one frame to clear it.
func _process(_delta: float) -> void:
	if sim == null:
		return
	var busy: bool = not sim.enemies.is_empty() or not sim.projectiles.is_empty() or not _warnings.is_empty()
	if busy or _drew_something:
		queue_redraw()
	_drew_something = busy


func _draw() -> void:
	if sim == null:
		return
	var b: UiBoardPalette = UI.board()
	for enemy: TdEnemy in sim.enemies:
		if not enemy.alive:
			continue
		var r: float = enemy.def.radius
		var body: Color = Color.WHITE if enemy.flash > 0.0 else enemy.def.color
		draw_set_transform(enemy.position + Vector2(0, r * 0.55), 0.0, Vector2(1.0, 0.45))
		draw_circle(Vector2.ZERO, r, b.shadow)
		draw_set_transform(Vector2.ZERO)
		if enemy.def.sprite != null and enemy.flash <= 0.0:
			var side: float = r * 2.0 * enemy.def.sprite_scale
			draw_texture_rect(enemy.def.sprite, Rect2(enemy.position - Vector2.ONE * side * 0.5, Vector2.ONE * side), false)
		else:
			draw_circle(enemy.position, r, body)
			draw_arc(enemy.position, r, 0.0, TAU, 24, b.piece_edge, 2.0, true)
			draw_circle(enemy.position + Vector2(-r, -r) * 0.3, r * 0.3, b.piece_shine)
			_draw_traits(enemy, r, b)
		if enemy.slow_left > 0.0:
			draw_arc(enemy.position, r + 4.0, 0.0, TAU, 24, b.slowed, 4.0, true)
		var frac: float = clampf(enemy.hp / enemy.max_hp, 0.0, 1.0)
		var bar: Rect2 = Rect2(enemy.position + Vector2(-r, -r - 14.0), Vector2(r * 2.0, 6.0))
		draw_rect(bar, b.hp_back)
		draw_rect(Rect2(bar.position, Vector2(bar.size.x * frac, bar.size.y)), b.hp_fill)
	for p: TdProjectile in sim.projectiles:
		if p.alive:
			draw_circle(p.position, 9.0 if p.splash_radius > 0.0 else 6.0, p.color.lightened(0.3))
	_draw_warnings(b)


## Marks that tell enemy kinds apart without colour: a plate ring for armour,
## a cross for healing and dots for enemies that split.
func _draw_traits(enemy: TdEnemy, r: float, b: UiBoardPalette) -> void:
	var def: TdEnemyDef = enemy.def
	if def.armor > 0.0:
		draw_arc(enemy.position, r * 0.62, 0.0, TAU, 20, b.piece_edge, 3.0, true)
	if def.regen > 0.0:
		var arm: float = r * 0.4
		draw_line(enemy.position - Vector2(arm, 0), enemy.position + Vector2(arm, 0), b.piece_edge, 3.0)
		draw_line(enemy.position - Vector2(0, arm), enemy.position + Vector2(0, arm), b.piece_edge, 3.0)
	if def.split_into != "":
		for i: int in 3:
			draw_circle(enemy.position + Vector2.from_angle(TAU * i / 3.0 - PI * 0.5) * r * 0.45, r * 0.14, b.piece_edge)


func _draw_warnings(b: UiBoardPalette) -> void:
	for i: int in range(_warnings.size() - 1, -1, -1):
		var left: float = float(_warnings[i]["until"]) - sim.time
		if left <= 0.0:
			_warnings.remove_at(i)
			continue
		var curve: Curve2D = sim.curves[int(_warnings[i]["path"])]
		var tip: Vector2 = curve.sample_baked(90.0)
		var back: Vector2 = curve.sample_baked(10.0)
		var dir: Vector2 = (tip - back).normalized()
		var side: Vector2 = dir.orthogonal()
		var pulse: float = 0.6 + 0.4 * sin(sim.time * 10.0)
		var color: Color = Color(b.warning, pulse)
		draw_colored_polygon(PackedVector2Array([tip + dir * 30.0, tip - dir * 20.0 + side * 34.0, tip - dir * 20.0 - side * 34.0]), color)
		draw_string(_font, tip + side * 50.0 + Vector2(-20, 12), "%.1f" % left, HORIZONTAL_ALIGNMENT_LEFT, -1, UI.font_px(&"Hud"), b.warning)
