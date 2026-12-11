class_name TdMatView
extends Node2D
## The play mat under a TD map: felt ground with stitched edges, enemy paths
## with a raised edge, and optional toy tracks along rails.

var rect: Rect2 = Rect2()
var paths: Array[PackedVector2Array] = []
var tracks: Array[Curve2D] = []
var path_width: float = 64.0


func _draw() -> void:
	var b: UiBoardPalette = UI.board()
	draw_rect(rect.grow(rect.size.x), b.ground)
	var stitch: float = UI.px(8.0)
	var inner: Rect2 = rect.grow(-stitch)
	var x: float = inner.position.x
	while x < inner.end.x:
		draw_line(Vector2(x, inner.position.y), Vector2(x + stitch * 0.5, inner.position.y), b.ground_stitch, 3.0)
		draw_line(Vector2(x, inner.end.y), Vector2(x + stitch * 0.5, inner.end.y), b.ground_stitch, 3.0)
		x += stitch
	for points: PackedVector2Array in paths:
		draw_polyline(points, b.path_edge, path_width + 10.0, true)
		for p: Vector2 in points:
			draw_circle(p, (path_width + 10.0) * 0.5, b.path_edge)
	for points: PackedVector2Array in paths:
		draw_polyline(points, b.path, path_width, true)
		for p: Vector2 in points:
			draw_circle(p, path_width * 0.5, b.path)
	for curve: Curve2D in tracks:
		_draw_track(curve, b)


func _draw_track(curve: Curve2D, b: UiBoardPalette) -> void:
	var length: float = curve.get_baked_length()
	var gauge: float = UI.px(4.0)
	var tie_every: float = UI.px(9.0)
	var d: float = 0.0
	while d <= length:
		var at: Vector2 = curve.sample_baked(d)
		var ahead: Vector2 = curve.sample_baked(minf(d + 2.0, length))
		var behind: Vector2 = curve.sample_baked(maxf(d - 2.0, 0.0))
		var side: Vector2 = (ahead - behind).normalized().orthogonal() * gauge * 1.7
		draw_line(at + side, at - side, b.rail_tie, UI.px(2.5), true)
		d += tie_every
	var left: PackedVector2Array = []
	var right: PackedVector2Array = []
	var pts: PackedVector2Array = curve.get_baked_points()
	for k: int in pts.size():
		var dir: Vector2 = (pts[mini(k + 1, pts.size() - 1)] - pts[maxi(k - 1, 0)]).normalized()
		var side2: Vector2 = dir.orthogonal() * gauge
		left.append(pts[k] + side2)
		right.append(pts[k] - side2)
	draw_polyline(left, b.rail, UI.px(1.3), true)
	draw_polyline(right, b.rail, UI.px(1.3), true)
	for end: Vector2 in [pts[0], pts[pts.size() - 1]]:
		draw_circle(end, gauge * 1.6, b.rail)
