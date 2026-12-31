class_name FfConfig
extends Resource
## Towers, walls and base rules for Friendly Fire Defense.

@export var towers: Array[TdTowerDef] = []
## Pictures of the base and a wall. Without them, the view draws plain blocks.
@export var base_sprite: Texture2D
@export var wall_sprite: Texture2D
## Side of the base picture as a multiple of the base's width.
@export var base_sprite_scale: float = 1.3
## Where the hit points sit on the base picture, from the centre, in canvas px.
@export var base_label_offset: Vector2 = Vector2(26.0, 24.0)
@export var base_hp: int = 20
@export var base_radius: float = 60.0
@export var tower_radius: float = 34.0
@export var wall_cost: int = 15
@export var wall_hp: int = 4
@export var wall_radius: float = 30.0
## Seconds a tower cannot fire after a stray shot hits it.
@export var stun_seconds: float = 2.0
## Base damage from one stray shot.
@export var stray_base_damage: int = 1
@export var sell_ratio: float = 0.7
## Walls must keep this far from path centre lines.
@export var path_clearance: float = 64.0
@export var spot_snap_dp: float = 48.0
## Spacing between sampled aim points for the line of fire preview.
@export var preview_step: float = 60.0


func find(tower_id: String) -> TdTowerDef:
	for tower: TdTowerDef in towers:
		if tower.id == tower_id:
			return tower
	return null
