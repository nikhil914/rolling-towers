class_name IslandBuilding
extends Resource

@export var id: String = ""
@export var display_name: String = ""
@export var color: Color = Color.WHITE
## Picture of the building. Without one, the board draws a simple glyph.
@export var sprite: Texture2D
## How much paler the tile under a picture is than the building's colour.
@export var sprite_tile_lighten: float = 0.6
## Points the building scores on its own.
@export var base_points: int = 1
## Points per side that touches water.
@export var water_bonus: int = 0
## Relative chance of being offered.
@export var weight: float = 1.0


## Draws the building's shape cue: a house roof, farm rows, mill sails, a park
## tree, a market awning or dock planks. s is half the glyph size.
static func draw_glyph(ci: CanvasItem, kind: String, c: Vector2, s: float, ink: Color) -> void:
	var w: float = maxf(s * 0.14, 1.5)
	match kind:
		"house":
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-s, -s * 0.05), c + Vector2(0, -s * 0.85), c + Vector2(s, -s * 0.05)]), ink)
			ci.draw_rect(Rect2(c + Vector2(-s * 0.65, -s * 0.05), Vector2(s * 1.3, s * 0.85)), ink, false, w)
		"farm":
			for i: int in 4:
				var y: float = -s * 0.7 + i * s * 0.47
				ci.draw_line(c + Vector2(-s * 0.85, y), c + Vector2(s * 0.85, y), ink, w)
		"mill":
			for a: float in [PI * 0.25, PI * 0.75]:
				var d: Vector2 = Vector2(cos(a), sin(a)) * s * 0.9
				ci.draw_line(c - d, c + d, ink, w * 1.4)
			ci.draw_circle(c, s * 0.18, ink)
		"park":
			ci.draw_circle(c + Vector2(0, -s * 0.2), s * 0.6, ink)
			ci.draw_line(c + Vector2(0, s * 0.3), c + Vector2(0, s * 0.9), ink, w * 1.5)
		"market":
			for i: int in 4:
				var x: float = -s + i * s * 0.5
				ci.draw_colored_polygon(PackedVector2Array([c + Vector2(x, -s * 0.6), c + Vector2(x + s * 0.5, -s * 0.6), c + Vector2(x + s * 0.25, -s * 0.1)]), ink)
			ci.draw_rect(Rect2(c + Vector2(-s * 0.8, s * 0.1), Vector2(s * 1.6, s * 0.7)), ink, false, w)
		"dock":
			for i: int in 3:
				var x2: float = -s * 0.6 + i * s * 0.6
				ci.draw_line(c + Vector2(x2, -s * 0.85), c + Vector2(x2, s * 0.4), ink, w * 1.3)
			var wave: PackedVector2Array = []
			for k: int in 9:
				var t: float = float(k) / 8.0
				wave.append(c + Vector2(-s + t * s * 2.0, s * 0.75 + sin(t * TAU * 1.5) * s * 0.12))
			ci.draw_polyline(wave, ink, w, true)
		_:
			ci.draw_circle(c, s * 0.4, ink)
