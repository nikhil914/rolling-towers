class_name TdProjectile
extends RefCounted

var position: Vector2 = Vector2.ZERO
var target: TdEnemy
var target_point: Vector2 = Vector2.ZERO
var speed: float = 0.0
var damage: float = 0.0
var splash_radius: float = 0.0
var slow_factor: float = 1.0
var slow_seconds: float = 0.0
var homing: bool = true
## Straight shots fly on until they hit something or leave the bounds.
var linear: bool = false
var velocity: Vector2 = Vector2.ZERO
var radius: float = 6.0
var color: Color = Color.WHITE
var alive: bool = false
var owner: TdTower
