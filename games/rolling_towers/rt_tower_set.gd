class_name RtTowerSet
extends Resource
## Tower stats and rail handling for Rolling Towers.

@export var towers: Array[TdTowerDef] = []
## Pixels per second a tower slides along its rail.
@export var rail_speed: float = 220.0
## Fire rate multiplier while a tower is moving.
@export var move_fire_mult: float = 0.6
## Closest two towers on one rail can be, in pixels along the rail.
@export var min_spacing: float = 90.0
@export var grab_dp: float = 48.0
@export var rail_grab_dp: float = 32.0
## How far above the finger a dragged tower sits.
@export var lift_dp: float = 40.0
@export var slow_motion_scale: float = 0.5
@export var motor_cost: int = 60
@export var motor_speed_mult: float = 1.6
## Share of the gold put into a tower that selling returns.
@export var sell_ratio: float = 0.7


func find(tower_id: String) -> TdTowerDef:
	for tower: TdTowerDef in towers:
		if tower.id == tower_id:
			return tower
	return null
