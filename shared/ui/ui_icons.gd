class_name UiIcons
extends RefCounted
## Simple vector icons drawn with canvas primitives, so no image files are needed.
## Each icon fits a square of the given size centred on c.

const NAMES: PackedStringArray = [
	"back", "settings", "pause", "play", "retry", "speed", "next", "levels",
	"home", "star", "star_empty", "lock", "coin", "hint", "close", "check",
]


static func draw(ci: CanvasItem, icon: StringName, c: Vector2, size: float, color: Color) -> void:
	var s: float = size * 0.5
	var w: float = maxf(size * 0.11, 2.0)
	match icon:
		&"back":
			ci.draw_polyline(PackedVector2Array([c + Vector2(s * 0.3, -s * 0.6), c + Vector2(-s * 0.3, 0), c + Vector2(s * 0.3, s * 0.6)]), color, w, true)
		&"next":
			ci.draw_polyline(PackedVector2Array([c + Vector2(-s * 0.3, -s * 0.6), c + Vector2(s * 0.3, 0), c + Vector2(-s * 0.3, s * 0.6)]), color, w, true)
		&"settings":
			for i: int in 8:
				var a: float = TAU * i / 8.0
				var dir: Vector2 = Vector2(cos(a), sin(a))
				ci.draw_line(c + dir * s * 0.45, c + dir * s * 0.85, color, w * 1.4)
			ci.draw_arc(c, s * 0.52, 0.0, TAU, 32, color, w * 1.2, true)
			ci.draw_circle(c, s * 0.2, color)
		&"pause":
			ci.draw_rect(Rect2(c + Vector2(-s * 0.5, -s * 0.6), Vector2(s * 0.32, s * 1.2)), color)
			ci.draw_rect(Rect2(c + Vector2(s * 0.18, -s * 0.6), Vector2(s * 0.32, s * 1.2)), color)
		&"play":
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-s * 0.4, -s * 0.65), c + Vector2(s * 0.65, 0), c + Vector2(-s * 0.4, s * 0.65)]), color)
		&"speed":
			for dx: float in [-s * 0.6, 0.0]:
				ci.draw_colored_polygon(PackedVector2Array([c + Vector2(dx, -s * 0.5), c + Vector2(dx + s * 0.6, 0), c + Vector2(dx, s * 0.5)]), color)
		&"retry":
			ci.draw_arc(c, s * 0.55, -PI * 0.35, PI * 1.35, 32, color, w, true)
			var tip: Vector2 = c + Vector2(cos(-PI * 0.35), sin(-PI * 0.35)) * s * 0.55
			ci.draw_colored_polygon(PackedVector2Array([tip + Vector2(-s * 0.05, -s * 0.35), tip + Vector2(s * 0.32, s * 0.08), tip + Vector2(-s * 0.3, s * 0.15)]), color)
		&"levels":
			var g: float = s * 0.12
			var q: float = s * 0.5
			for v: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
				var corner: Vector2 = c + Vector2(minf(v.x, 0.0) * q - (g if v.x < 0 else -g) * 0.5, minf(v.y, 0.0) * q - (g if v.y < 0 else -g) * 0.5)
				ci.draw_rect(Rect2(corner, Vector2(q - g * 0.5, q - g * 0.5)), color)
		&"home":
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -s * 0.75), c + Vector2(s * 0.75, -s * 0.05), c + Vector2(-s * 0.75, -s * 0.05)]), color)
			ci.draw_rect(Rect2(c + Vector2(-s * 0.5, -s * 0.1), Vector2(s, s * 0.75)), color)
		&"star", &"star_empty":
			var pts: PackedVector2Array = star_points(c, s * 0.85)
			if icon == &"star":
				ci.draw_colored_polygon(pts, color)
			else:
				pts.append(pts[0])
				ci.draw_polyline(pts, color, w * 0.8, true)
		&"lock":
			ci.draw_arc(c + Vector2(0, -s * 0.15), s * 0.35, PI, TAU, 16, color, w, true)
			ci.draw_line(c + Vector2(-s * 0.35, -s * 0.15), c + Vector2(-s * 0.35, s * 0.05), color, w)
			ci.draw_line(c + Vector2(s * 0.35, -s * 0.15), c + Vector2(s * 0.35, s * 0.05), color, w)
			ci.draw_rect(Rect2(c + Vector2(-s * 0.55, 0), Vector2(s * 1.1, s * 0.75)), color)
		&"coin":
			ci.draw_circle(c, s * 0.75, color)
			ci.draw_arc(c, s * 0.5, 0.0, TAU, 24, color.darkened(0.3), w * 0.8, true)
		&"hint":
			ci.draw_circle(c + Vector2(0, -s * 0.2), s * 0.45, color)
			ci.draw_rect(Rect2(c + Vector2(-s * 0.22, s * 0.2), Vector2(s * 0.44, s * 0.3)), color)
			ci.draw_line(c + Vector2(-s * 0.2, s * 0.65), c + Vector2(s * 0.2, s * 0.65), color, w)
		&"close":
			ci.draw_line(c + Vector2(-s * 0.5, -s * 0.5), c + Vector2(s * 0.5, s * 0.5), color, w, true)
			ci.draw_line(c + Vector2(s * 0.5, -s * 0.5), c + Vector2(-s * 0.5, s * 0.5), color, w, true)
		&"check":
			ci.draw_polyline(PackedVector2Array([c + Vector2(-s * 0.55, 0), c + Vector2(-s * 0.15, s * 0.45), c + Vector2(s * 0.6, -s * 0.45)]), color, w, true)


static func star_points(c: Vector2, r: float) -> PackedVector2Array:
	var pts: PackedVector2Array = []
	for i: int in 10:
		var a: float = -PI / 2.0 + TAU * i / 10.0
		var radius: float = r if i % 2 == 0 else r * 0.45
		pts.append(c + Vector2(cos(a), sin(a)) * radius)
	return pts
