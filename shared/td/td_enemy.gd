class_name TdEnemy
extends RefCounted

var def: TdEnemyDef
var path_index: int = 0
var offset: float = 0.0
var hp: float = 0.0
var slow_factor: float = 1.0
var slow_left: float = 0.0
var position: Vector2 = Vector2.ZERO
var alive: bool = false
## Seconds left on the hit flash, for views.
var flash: float = 0.0


var max_hp: float = 0.0
var hp_scale: float = 1.0


func reset(enemy_def: TdEnemyDef, path: int, scale_hp: float = 1.0) -> void:
	def = enemy_def
	path_index = path
	offset = 0.0
	hp_scale = scale_hp
	max_hp = enemy_def.hp * scale_hp
	hp = max_hp
	slow_factor = 1.0
	slow_left = 0.0
	alive = true
	flash = 0.0
