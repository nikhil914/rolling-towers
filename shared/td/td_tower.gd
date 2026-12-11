class_name TdTower
extends RefCounted

var def: TdTowerDef
var position: Vector2 = Vector2.ZERO
var moving: bool = false
var cooldown: float = 0.0
## Fire rate multiplier while moving.
var move_fire_mult: float = 1.0
## Seconds the tower cannot fire, for stun effects.
var stunned_left: float = 0.0
var spent: int = 0


func _init(tower_def: TdTowerDef) -> void:
	def = tower_def
	spent = tower_def.cost


func current_fire_rate() -> float:
	var rate: float = def.fire_rate
	if moving:
		rate *= move_fire_mult
	return rate
