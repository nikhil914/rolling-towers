class_name UiPathContainer
extends Container
## Lays its children out along a winding toy track from left to right and draws
## the track between them. Segments before `progress` use the accent colour.

## Child index up to which the track counts as travelled.
var progress: int = 0
var accent: Color = Color(0, 0, 0, 0)
## Vertical swing of the track as a fraction of the height.
var swing: float = 0.28
## Nodes per row. 0 keeps every node on one row; more rows wind back and forth.
var per_row: int = 0
## Distance from a child's top edge to the centre of its node. 0 uses the
## default node size.
var node_half: float = 0.0


func _notification(what: int) -> void:
	if what == NOTIFICATION_SORT_CHILDREN:
		var kids: Array[Control] = _kids()
		for i: int in kids.size():
			var c: Control = kids[i]
			var s: Vector2 = c.get_combined_minimum_size()
			fit_child_in_rect(c, Rect2(point(i, kids.size()) - Vector2(s.x * 0.5, _node_half()), s))
		queue_redraw()
	elif what == NOTIFICATION_THEME_CHANGED:
		queue_redraw()


func _kids() -> Array[Control]:
	var out: Array[Control] = []
	for child: Node in get_children():
		var c: Control = child as Control
		if c != null and c.visible and not c.top_level:
			out.append(c)
	return out


func _node_half() -> float:
	return node_half if node_half > 0.0 else UI.min_touch() * 0.75


func _rows(count: int) -> int:
	return 1 if per_row <= 0 else maxi(ceili(count / float(per_row)), 1)


## Centre of the node at index i of count, in local coordinates.
func point(i: int, count: int) -> Vector2:
	if _rows(count) > 1:
		return _row_point(i, count)
	var margin: float = UI.min_touch()
	var t: float = (i + 0.5) / float(maxi(count, 1))
	var x: float = lerpf(margin, size.x - margin, t)
	var y: float = size.y * 0.5 + size.y * swing * (-1.0 if i % 2 == 0 else 1.0) * (0.0 if count == 1 else 1.0)
	return Vector2(x, y)


## Rows run left to right, then right to left, with a small swing inside a row.
func _row_point(i: int, count: int) -> Vector2:
	var rows: int = _rows(count)
	var row: int = i / per_row
	var col: int = i % per_row
	if row % 2 == 1:
		col = per_row - 1 - col
	var margin: float = UI.min_touch() * 0.75
	var x: float = lerpf(margin, size.x - margin, (col + 0.5) / float(per_row))
	var band: float = size.y / float(rows)
	var y: float = band * (row + 0.5) + band * swing * 0.25 * (-1.0 if col % 2 == 0 else 1.0)
	return Vector2(x, y)


func _get_minimum_size() -> Vector2:
	var rows: int = _rows(_kids().size())
	if rows > 1:
		return Vector2(UI.min_touch() * 3.0, (_node_half() * 2.0 + UI.min_touch() * 0.6) * rows)
	return Vector2(UI.min_touch() * 3.0, UI.min_touch() * 3.5)


func _draw() -> void:
	var count: int = _kids().size()
	var gauge: float = UI.px(5.0)
	var w: float = UI.px(1.5)
	for i: int in range(count - 1):
		var a: Vector2 = point(i, count)
		var b: Vector2 = point(i + 1, count)
		var travelled: bool = i < progress
		var ink: Color = (accent if accent.a > 0.0 else UI.color(&"primary")) if travelled else UI.color(&"outline")
		var curve: Curve2D = Curve2D.new()
		var mid: float = (b.x - a.x) * 0.5
		if is_zero_approx(mid):
			# Turning to the next row: bow out past the end of the row.
			var bow: float = (b.y - a.y) * 0.6 * (1.0 if a.x > size.x * 0.5 else -1.0)
			curve.add_point(a, Vector2.ZERO, Vector2(bow, 0))
			curve.add_point(b, Vector2(bow, 0), Vector2.ZERO)
		else:
			curve.add_point(a, Vector2.ZERO, Vector2(mid, 0))
			curve.add_point(b, Vector2(-mid, 0), Vector2.ZERO)
		curve.bake_interval = UI.px(4.0)
		var pts: PackedVector2Array = curve.get_baked_points()
		var left: PackedVector2Array = []
		var right: PackedVector2Array = []
		for k: int in pts.size():
			var dir: Vector2 = (pts[mini(k + 1, pts.size() - 1)] - pts[maxi(k - 1, 0)]).normalized()
			var side: Vector2 = dir.orthogonal() * gauge
			left.append(pts[k] + side)
			right.append(pts[k] - side)
			if k % 6 == 3:
				draw_line(pts[k] + side * 1.6, pts[k] - side * 1.6, Color(ink, 0.6), w * 1.5)
		draw_polyline(left, ink, w, true)
		draw_polyline(right, ink, w, true)
