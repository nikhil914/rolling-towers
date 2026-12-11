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
## Total gold put into this tower, for selling.
var spent: int = 0
## Number of upgrade tiers bought.
var level: int = 0


func _init(tower_def: TdTowerDef) -> void:
	def = tower_def
	spent = tower_def.cost


func _tier() -> TdTowerTier:
	return def.tiers[level - 1] if level > 0 else null


func damage() -> float:
	return _tier().damage if level > 0 else def.damage


func base_fire_rate() -> float:
	return _tier().fire_rate if level > 0 else def.fire_rate


func attack_range() -> float:
	return _tier().attack_range if level > 0 else def.attack_range


func splash_radius() -> float:
	return _tier().splash_radius if level > 0 else def.splash_radius


func slow_factor() -> float:
	return _tier().slow_factor if level > 0 else def.slow_factor


func slow_seconds() -> float:
	return _tier().slow_seconds if level > 0 else def.slow_seconds


func current_fire_rate() -> float:
	var rate: float = base_fire_rate()
	if moving:
		rate *= move_fire_mult
	return rate


func can_upgrade() -> bool:
	return level < def.tiers.size()


## Cost of the next tier, or -1 at max level.
func next_upgrade_cost() -> int:
	return def.tiers[level].cost if can_upgrade() else -1


func apply_upgrade() -> void:
	spent += def.tiers[level].cost
	level += 1


func sell_value(ratio: float) -> int:
	return int(floor(spent * ratio))
