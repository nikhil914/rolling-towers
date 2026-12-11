class_name UiBackdrop
extends Control
## Screen background: the theme's bg colour plus a faint motif in a game's accent.
## Motifs: rails, targets, waves, beams, trails, dots.

var motif: StringName = &"dots"
var accent: Color = Color(0, 0, 0, 0)


func _init(motif_name: StringName = &"dots", accent_color: Color = Color(0, 0, 0, 0)) -> void:
	motif = motif_name
	accent = accent_color
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)


func _notification(what: int) -> void:
	if what == NOTIFICATION_THEME_CHANGED or what == NOTIFICATION_RESIZED:
		queue_redraw()


func _draw() -> void:
	var p: UiPalette = UI.pal()
	draw_rect(Rect2(Vector2.ZERO, size), p.bg)
	var ink: Color = accent if accent.a > 0.0 else p.text
	ink.a = p.motif_alpha
	var step: float = UI.px(48.0)
	var w: float = UI.px(2.0)
	match motif:
		&"rails":
			var y: float = step
			while y < size.y + step:
				draw_line(Vector2(0, y), Vector2(size.x, y - size.x * 0.25), ink, w, true)
				draw_line(Vector2(0, y + step * 0.3), Vector2(size.x, y + step * 0.3 - size.x * 0.25), ink, w, true)
				y += step * 2.5
		&"targets":
			for gy: int in int(size.y / (step * 3.0)) + 2:
				for gx: int in int(size.x / (step * 3.0)) + 2:
					var c: Vector2 = Vector2(gx * step * 3.0 + (step * 1.5 if gy % 2 == 1 else 0.0), gy * step * 3.0)
					draw_arc(c, step * 0.6, 0.0, TAU, 32, ink, w, true)
					draw_arc(c, step * 0.25, 0.0, TAU, 24, ink, w, true)
		&"waves":
			var y2: float = step
			while y2 < size.y:
				var pts: PackedVector2Array = []
				var x: float = 0.0
				while x <= size.x:
					pts.append(Vector2(x, y2 + sin(x / step * 1.2) * step * 0.2))
					x += step * 0.25
				draw_polyline(pts, ink, w, true)
				y2 += step * 1.6
		&"beams":
			var x2: float = 0.0
			while x2 < size.x:
				draw_line(Vector2(x2, size.y), Vector2(x2 + step, size.y - step * 1.5), ink, w, true)
				draw_line(Vector2(x2 + step, size.y - step * 1.5), Vector2(x2 + step * 2.0, size.y), ink, w, true)
				x2 += step * 2.0
		_:
			for gy2: int in int(size.y / step) + 1:
				for gx2: int in int(size.x / step) + 1:
					draw_circle(Vector2(gx2, gy2) * step + Vector2.ONE * step * 0.5, UI.px(2.0), ink)
