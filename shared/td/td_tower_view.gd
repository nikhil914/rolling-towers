class_name TdTowerView
extends Node2D
## Draws one tower as a toy piece: a shadow on the mat, a coloured body that
## lifts, leans, squashes and hops (see PieceMotion), level pips and range.

const RADIUS: float = 34.0
## Where a picture's lower edge sits below the centre, in radii.
const FOOT: float = 1.1
## How much a stunned tower darkens.
const STUN_DIM: float = 0.45

var tower: TdTower
var show_range: bool = false
## A ghost that cannot be placed here draws a cross, so the state does not
## rely on its tint alone.
var blocked: bool = false:
	set(value):
		if value != blocked:
			blocked = value
			queue_redraw()
var motion: PieceMotion = PieceMotion.new(UI.tokens(), UI.reduce_motion())
var _last_global: Vector2 = Vector2.INF
var _was_held: bool = false


func _init() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS


func pop() -> void:
	motion.pop()


func bonk() -> void:
	motion.bonk()


func hop(times: int = 1) -> void:
	motion.hop(times)


func _process(delta: float) -> void:
	var real_dt: float = delta / maxf(Engine.time_scale, 0.01)
	var speed: float = 0.0
	if _last_global != Vector2.INF and real_dt > 0.0:
		speed = (global_position.x - _last_global.x) / real_dt / UI.tokens().px_per_dp
	_last_global = global_position
	var held: bool = tower != null and tower.get("dragged") == true
	if held and not _was_held:
		motion.grab()
	elif not held and _was_held:
		motion.release()
	_was_held = held
	motion.step(real_dt, speed)
	queue_redraw()


func _draw() -> void:
	if tower == null:
		_draw_blocked()
		return
	var b: UiBoardPalette = UI.board()
	var def: TdTowerDef = tower.def
	var rise: float = UI.px(motion.rise_dp())
	if show_range or tower.get("dragged") == true:
		var reach: float = tower.attack_range()
		draw_circle(Vector2.ZERO, reach, Color(def.color, 0.14))
		draw_arc(Vector2.ZERO, reach, 0.0, TAU, 64, Color(def.color, 0.6), UI.px(1.0), true)
	var shadow_scale: float = 1.0 - clampf(rise / UI.px(40.0), 0.0, 0.35)
	draw_set_transform(Vector2(0, RADIUS * 0.45), 0.0, Vector2(1.0, 0.45) * shadow_scale)
	draw_circle(Vector2.ZERO, RADIUS + 4.0, b.shadow)
	draw_set_transform(Vector2(UI.px(motion.shake_dp()), -rise), motion.rotation(), motion.body_scale())
	var body: Color = def.color
	if tower.stunned_left > 0.0:
		body = body.darkened(STUN_DIM)
	if tower.get("motor") == true:
		for side: float in [-1.0, 1.0]:
			draw_circle(Vector2(side * (RADIUS + 4.0), RADIUS * 0.55), 9.0, b.motor)
			draw_circle(Vector2(side * (RADIUS + 4.0), RADIUS * 0.55), 3.5, b.piece_edge)
	if def.sprite != null:
		_draw_sprite(def)
	else:
		_draw_piece(def, body, b)
	if tower.stunned_left > 0.0:
		for i: int in 2:
			draw_arc(Vector2(RADIUS * 0.6 + i * 10.0, -RADIUS - 6.0 - i * 12.0), 6.0 - i, 0.0, PI * 1.5, 10, b.base_text, 2.5, true)
	for i: int in tower.level:
		var pip: Vector2 = Vector2(-12.0 + 24.0 * i, RADIUS + 14.0)
		draw_circle(pip, 7.0, b.level_pip)
		draw_arc(pip, 7.0, 0.0, TAU, 12, b.piece_edge, 2.0, true)
	if tower.moving:
		draw_arc(Vector2.ZERO, RADIUS + 10.0, 0.0, TAU, 32, Color(b.cursor, 0.8), 3.0, true)
	draw_set_transform(Vector2.ZERO)
	_draw_blocked()


## The picture stands on the shadow: its base sits at the bottom of the piece.
func _draw_sprite(def: TdTowerDef) -> void:
	var side: float = def.sprite_size
	var top_left: Vector2 = Vector2(-side * 0.5, RADIUS * FOOT - side)
	var tint: Color = Color.WHITE.darkened(STUN_DIM) if tower.stunned_left > 0.0 else Color.WHITE
	draw_texture_rect(def.sprite, Rect2(top_left, Vector2.ONE * side), false, tint)


func _draw_piece(def: TdTowerDef, body: Color, b: UiBoardPalette) -> void:
	var shape: PackedVector2Array = _shape(def.id)
	draw_colored_polygon(shape, body)
	var outline: PackedVector2Array = shape.duplicate()
	outline.append(shape[0])
	draw_polyline(outline, b.piece_edge, 3.0, true)
	draw_arc(Vector2(-RADIUS * 0.15, -RADIUS * 0.2), RADIUS * 0.45, PI * 1.05, PI * 1.45, 12, b.piece_shine, 5.0, true)


func _draw_blocked() -> void:
	if not blocked:
		return
	var arm: float = RADIUS * 0.8
	var ink: Color = UI.board().piece_edge
	for dir: Vector2 in [Vector2(1, 1), Vector2(1, -1)]:
		draw_line(-dir * arm, dir * arm, Color(ink, 1.0), 9.0, true)
		draw_line(-dir * arm, dir * arm, UI.board().cursor, 4.0, true)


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
