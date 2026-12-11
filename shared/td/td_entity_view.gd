class_name TdEntityView
extends Node2D
## Draws every enemy and projectile of a TdSim in one pass, plus entry warnings.

const WARNING_COLOR: Color = Color("ffca28")

var sim: TdSim
var _warnings: Array[Dictionary] = []
var _font: Font


func _ready() -> void:
	_font = ThemeDB.fallback_font


func bind(td_sim: TdSim) -> void:
	sim = td_sim
	_warnings.clear()
	sim.warning.connect(_on_warning)


func _on_warning(path_index: int, seconds_left: float) -> void:
	_warnings.append({"path": path_index, "until": sim.time + seconds_left})


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if sim == null:
		return
	for enemy: TdEnemy in sim.enemies:
		if not enemy.alive:
			continue
		var r: float = enemy.def.radius
		var body: Color = Color.WHITE if enemy.flash > 0.0 else enemy.def.color
		draw_circle(enemy.position, r, body)
		if enemy.slow_left > 0.0:
			draw_arc(enemy.position, r + 4.0, 0.0, TAU, 24, Color("b39ddb"), 4.0)
		var frac: float = clampf(enemy.hp / enemy.max_hp, 0.0, 1.0)
		var bar: Rect2 = Rect2(enemy.position + Vector2(-r, -r - 14.0), Vector2(r * 2.0, 6.0))
		draw_rect(bar, Color(0, 0, 0, 0.6))
		draw_rect(Rect2(bar.position, Vector2(bar.size.x * frac, bar.size.y)), Color("66bb6a"))
	for p: TdProjectile in sim.projectiles:
		if p.alive:
			draw_circle(p.position, 9.0 if p.splash_radius > 0.0 else 6.0, p.color.lightened(0.3))
	_draw_warnings()


func _draw_warnings() -> void:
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
		var color: Color = Color(WARNING_COLOR, pulse)
		draw_colored_polygon(PackedVector2Array([tip + dir * 30.0, tip - dir * 20.0 + side * 34.0, tip - dir * 20.0 - side * 34.0]), color)
		draw_string(_font, tip + side * 50.0 + Vector2(-20, 12), "%.1f" % left, HORIZONTAL_ALIGNMENT_LEFT, -1, 36, WARNING_COLOR)
