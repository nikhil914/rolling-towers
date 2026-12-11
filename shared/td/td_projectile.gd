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
var color: Color = Color.WHITE
var alive: bool = false
var owner: TdTower
