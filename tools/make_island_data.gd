extends SceneTree
## Rebuilds res://games/island/data/rules.tres.
## Run: godot --headless --path . -s res://tools/make_island_data.gd

const BUILDINGS: Array = [
	# id, name, colour, base points, water bonus, offer weight
	["house", "House", "ef9a9a", 1, 0, 3.0],
	["farm", "Farm", "c5e1a5", 1, 0, 2.5],
	["mill", "Mill", "bcaaa4", 2, 0, 1.5],
	["park", "Park", "81c784", 0, 0, 1.5],
	["market", "Market", "ffe082", 1, 0, 1.2],
	["dock", "Dock", "81d4fa", 0, 2, 1.2],
]

const PAIRS: Array = [
	["house", "house", 1], ["house", "farm", 2], ["house", "park", 2], ["house", "market", 2],
	["house", "mill", -1], ["house", "dock", 1],
	["farm", "farm", 1], ["farm", "mill", 3], ["farm", "market", 1],
	["mill", "mill", -2], ["mill", "park", -1], ["mill", "market", 2], ["mill", "dock", 2],
	["park", "park", 1], ["park", "market", 1],
	["market", "market", -2], ["market", "dock", 2],
	["dock", "dock", 1],
]


func _init() -> void:
	var rules: IslandRules = IslandRules.new()
	rules.star_scores = PackedInt32Array([80, 110, 135])
	for row: Array in BUILDINGS:
		var b: IslandBuilding = IslandBuilding.new()
		b.id = row[0]
		b.display_name = row[1]
		b.color = Color(row[2])
		b.base_points = row[3]
		b.water_bonus = row[4]
		b.weight = row[5]
		rules.buildings.append(b)
	for row: Array in PAIRS:
		var p: IslandPair = IslandPair.new()
		p.a = row[0]
		p.b = row[1]
		p.points = row[2]
		rules.pairs.append(p)
	print("rules.tres: ", error_string(ResourceSaver.save(rules, "res://games/island/data/rules.tres")))
	quit()
