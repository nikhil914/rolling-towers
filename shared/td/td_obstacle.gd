class_name TdObstacle
extends RefCounted
## Something straight shots can hit besides enemies: a base, a tower or a wall.

enum Kind { BASE, TOWER, WALL }

var kind: Kind
var position: Vector2
var radius: float
var hp: int = 0
var alive: bool = true
## The tower this obstacle belongs to, if any. Its own shots pass through it.
var tower: TdTower


func _init(obstacle_kind: Kind, at: Vector2, r: float, hit_points: int = 0) -> void:
	kind = obstacle_kind
	position = at
	radius = r
	hp = hit_points
