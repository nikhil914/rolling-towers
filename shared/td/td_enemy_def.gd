class_name TdEnemyDef
extends Resource

@export var id: String = ""
@export var color: Color = Color.WHITE
## Picture of the enemy. Without one, the view draws a plain toy ball.
@export var sprite: Texture2D
## Side of the drawn picture as a multiple of the enemy's diameter.
@export var sprite_scale: float = 1.15
@export var hp: float = 30.0
@export var speed: float = 100.0
@export var reward: int = 5
@export var radius: float = 18.0
## Damage dealt to a base when this enemy reaches the end of its path.
@export var base_damage: int = 1
## Flat damage taken off every hit.
@export var armor: float = 0.0
## Share of a hit that always gets through armor.
@export var min_hit_share: float = 0.25
## Hit points healed per second, up to full health.
@export var regen: float = 0.0
## Enemy spawned where this one dies, and how many of them.
@export var split_into: String = ""
@export var split_count: int = 0
## Path distance between split enemies, so they do not stack.
@export var split_gap: float = 18.0


## Damage a hit of amount does after armor.
func damage_after_armor(amount: float) -> float:
	if armor <= 0.0:
		return amount
	return maxf(amount - armor, amount * min_hit_share)
