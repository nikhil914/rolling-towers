class_name RailTower
extends TdTower

var rail: int = 0
var offset: float = 0.0
var target_offset: float = 0.0
var rail_speed: float = 0.0
var dragged: bool = false
var motor: bool = false


func _init(tower_def: TdTowerDef, rail_index: int, at: float, speed: float, fire_mult: float) -> void:
	super(tower_def)
	rail = rail_index
	offset = at
	target_offset = at
	rail_speed = speed
	move_fire_mult = fire_mult
