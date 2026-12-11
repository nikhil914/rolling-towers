class_name TdMapDef
extends Resource

@export var id: String = ""
@export var display_name: String = ""
## Enemy paths in world space, entry first.
@export var paths: Array[PackedVector2Array] = []
## Tower rails in world space. Unused by games without rails.
@export var rails: Array[PackedVector2Array] = []
## Build spots for games that place towers on fixed spots.
@export var spots: PackedVector2Array = []
@export var stars_to_unlock: int = 0


static func make_curve(points: PackedVector2Array) -> Curve2D:
	var curve: Curve2D = Curve2D.new()
	curve.bake_interval = 4.0
	for p: Vector2 in points:
		curve.add_point(p)
	return curve
