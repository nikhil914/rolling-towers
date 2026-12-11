class_name FfTower
extends TdTower

var spot: int = -1
var obstacle: TdObstacle


func _init(tower_def: TdTowerDef, spot_index: int, at: Vector2, radius: float) -> void:
	super(tower_def)
	spot = spot_index
	position = at
	obstacle = TdObstacle.new(TdObstacle.Kind.TOWER, at, radius)
	obstacle.tower = self
