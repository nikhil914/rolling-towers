class_name IslandBuilding
extends Resource

@export var id: String = ""
@export var display_name: String = ""
@export var color: Color = Color.WHITE
## Points the building scores on its own.
@export var base_points: int = 1
## Points per side that touches water.
@export var water_bonus: int = 0
## Relative chance of being offered.
@export var weight: float = 1.0
