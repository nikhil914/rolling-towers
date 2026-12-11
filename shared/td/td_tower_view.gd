class_name TdTowerView
extends Node2D
## Draws one tower as a placeholder shape with its range, level and state.

const RADIUS: float = 34.0

var tower: TdTower
var show_range: bool = false


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if tower == null:
		return
	var def: TdTowerDef = tower.def
	if show_range or tower.get("dragged") == true:
		var reach: float = tower.attack_range()
		draw_circle(Vector2.ZERO, reach, Color(def.color, 0.12))
		draw_arc(Vector2.ZERO, reach, 0.0, TAU, 64, Color(def.color, 0.5), 3.0)
	var body: Color = def.color
	if tower.stunned_left > 0.0:
		body = body.darkened(0.5)
	draw_circle(Vector2.ZERO, RADIUS + 6.0, Color(0, 0, 0, 0.35))
	draw_colored_polygon(_shape(def.id), body)
	for i: int in tower.level:
		draw_circle(Vector2(-12.0 + 24.0 * i, RADIUS + 14.0), 7.0, Color("ffd54f"))
	if tower.get("motor") == true:
		draw_rect(Rect2(-RADIUS - 14.0, -8.0, 10.0, 16.0), Color("90a4ae"))
		draw_rect(Rect2(RADIUS + 4.0, -8.0, 10.0, 16.0), Color("90a4ae"))
	if tower.moving:
		draw_arc(Vector2.ZERO, RADIUS + 10.0, 0.0, TAU, 32, Color.WHITE, 3.0)


func _shape(id: String) -> PackedVector2Array:
	var sides: int = 3
	match id:
		"mortar", "cannon":
			sides = 4
		"frost":
			sides = 6
		"wall":
			sides = 4
	var points: PackedVector2Array = []
	var start: float = -PI / 2.0 if sides != 4 else PI / 4.0
	for i: int in sides:
		var a: float = start + TAU * i / sides
		points.append(Vector2(cos(a), sin(a)) * RADIUS)
	return points
