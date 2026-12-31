class_name TdTowerDef
extends Resource

enum Shot { HOMING, GROUND, LINEAR }

@export var id: String = ""
@export var display_name: String = ""
@export var color: Color = Color.WHITE
## Picture of the tower. Without one, the view draws a plain toy shape.
@export var sprite: Texture2D
## Side of the square the picture is drawn in, in canvas px.
@export var sprite_size: float = 100.0
@export var cost: int = 50
@export var damage: float = 10.0
@export var fire_rate: float = 1.0
@export var attack_range: float = 200.0
@export var shot: Shot = Shot.HOMING
@export var projectile_speed: float = 800.0
@export var splash_radius: float = 0.0
@export var slow_factor: float = 1.0
@export var slow_seconds: float = 0.0
## Random aim error either side, in degrees, for LINEAR shots.
@export var spread_degrees: float = 0.0
## Upgrade tiers in order. Each tier replaces the tower's stats.
@export var tiers: Array[TdTowerTier] = []
