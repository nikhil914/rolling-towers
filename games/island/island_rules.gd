class_name IslandRules
extends Resource

@export var size: int = 9
@export var flood_every: int = 5
## How many outer rings can flood. The land inside them is safe.
@export var flood_rings: int = 2
@export var offers_per_turn: int = 3
@export var buildings: Array[IslandBuilding] = []
@export var pairs: Array[IslandPair] = []
## Lowest final score for 1, 2 and 3 stars.
@export var star_scores: PackedInt32Array = [20, 35, 50]
@export var coins_per_star: int = 15


func pair_points(a: int, b: int) -> int:
	var id_a: String = buildings[a].id
	var id_b: String = buildings[b].id
	for pair: IslandPair in pairs:
		if (pair.a == id_a and pair.b == id_b) or (pair.a == id_b and pair.b == id_a):
			return pair.points
	return 0


func stars_for(score: int) -> int:
	var stars: int = 0
	for threshold: int in star_scores:
		if score >= threshold:
			stars += 1
	return stars
