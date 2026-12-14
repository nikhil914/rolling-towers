class_name IslandGame
extends RefCounted
## Turn-based island rules: place one offered building per turn, score by neighbours,
## and lose the outer rings to the sea every few turns.

const EMPTY: int = -1
const WATER: int = -2
const SIDES: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]

var rules: IslandRules
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var cells: PackedInt32Array = []
var turn: int = 0
var floods_done: int = 0
var offers: PackedInt32Array = []
var over: bool = false
var _pair_table: Array[PackedInt32Array] = []


func _init(island_rules: IslandRules, seed_value: int) -> void:
	rules = island_rules
	rng.seed = seed_value
	cells.resize(rules.size * rules.size)
	cells.fill(EMPTY)
	for a: int in rules.buildings.size():
		var row: PackedInt32Array = []
		for b: int in rules.buildings.size():
			row.append(rules.pair_points(a, b))
		_pair_table.append(row)
	_roll_offers()


## Daily seed: the same for everyone on the same calendar date.
static func daily_seed(date: Dictionary) -> int:
	return int(date["year"]) * 10000 + int(date["month"]) * 100 + int(date["day"])


## The whole run state, for saving a run in progress. The random state is a
## string because JSON numbers cannot hold every 64-bit value.
func to_dict() -> Dictionary:
	return {
		"size": rules.size,
		"cells": Array(cells),
		"turn": turn,
		"floods_done": floods_done,
		"offers": Array(offers),
		"over": over,
		"rng_seed": str(rng.seed),
		"rng_state": str(rng.state),
	}


## A game restored from to_dict(), or null if the data does not fit these rules.
static func from_dict(island_rules: IslandRules, data: Dictionary) -> IslandGame:
	if int(data.get("size", -1)) != island_rules.size:
		return null
	var raw_cells: Array = data.get("cells", []) as Array
	if raw_cells.size() != island_rules.size * island_rules.size:
		return null
	var kinds: int = island_rules.buildings.size()
	var game: IslandGame = IslandGame.new(island_rules, 0)
	for i: int in raw_cells.size():
		var v: int = int(raw_cells[i])
		if v < WATER or v >= kinds:
			return null
		game.cells[i] = v
	game.offers.clear()
	for v: Variant in data.get("offers", []) as Array:
		if int(v) < 0 or int(v) >= kinds:
			return null
		game.offers.append(int(v))
	game.turn = int(data.get("turn", 0))
	game.floods_done = int(data.get("floods_done", 0))
	game.over = bool(data.get("over", false))
	game.rng.seed = String(data.get("rng_seed", "0")).to_int()
	game.rng.state = String(data.get("rng_state", "0")).to_int()
	return game


func ring_of(cell: Vector2i) -> int:
	var n: int = rules.size - 1
	return mini(mini(cell.x, cell.y), mini(n - cell.x, n - cell.y))


func in_grid(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < rules.size and cell.y < rules.size


func at(cell: Vector2i) -> int:
	if not in_grid(cell):
		return WATER
	return cells[cell.y * rules.size + cell.x]


func turns_to_flood() -> int:
	if floods_done >= rules.flood_rings:
		return -1
	return rules.flood_every - (turn % rules.flood_every)


func empty_land() -> int:
	return cells.count(EMPTY)


func score() -> int:
	var total: int = 0
	for y: int in rules.size:
		for x: int in rules.size:
			var here: int = at(Vector2i(x, y))
			if here < 0:
				continue
			total += _cell_points(Vector2i(x, y), here, true)
	@warning_ignore("integer_division")
	return total / 2


## Points a building of type kind would add at cell, and the neighbour cells that count.
func preview(kind: int, cell: Vector2i) -> Dictionary:
	var out: Dictionary = {"points": 0, "neighbours": [] as Array[Vector2i], "valid": false}
	if over or at(cell) != EMPTY:
		return out
	out["valid"] = true
	out["points"] = _cell_points(cell, kind, false)
	var counted: Array[Vector2i] = []
	for side: Vector2i in SIDES:
		var other: Vector2i = cell + side
		var there: int = at(other)
		if there >= 0 and _pair_table[kind][there] != 0:
			counted.append(other)
		elif there == WATER and rules.buildings[kind].water_bonus != 0:
			counted.append(other)
	out["neighbours"] = counted
	return out


## Places offer number offer_index at cell. Returns false if the move is not allowed.
func place(offer_index: int, cell: Vector2i) -> bool:
	if over or offer_index < 0 or offer_index >= offers.size() or at(cell) != EMPTY:
		return false
	cells[cell.y * rules.size + cell.x] = offers[offer_index]
	turn += 1
	if turns_to_flood() == rules.flood_every and floods_done < rules.flood_rings:
		flood_ring(floods_done)
		floods_done += 1
	if empty_land() == 0:
		over = true
		offers.clear()
	else:
		_roll_offers()
	return true


## Turns every tile of the ring into water, destroying what stands there.
func flood_ring(ring: int) -> void:
	for y: int in rules.size:
		for x: int in rules.size:
			if ring_of(Vector2i(x, y)) == ring:
				cells[y * rules.size + x] = WATER


## Own points plus water sides plus pairs. With half_pairs each pair is split so a
## board total counts every touching pair once.
func _cell_points(cell: Vector2i, kind: int, half_pairs: bool) -> int:
	var def: IslandBuilding = rules.buildings[kind]
	var points: int = def.base_points
	var pair_sum: int = 0
	for side: Vector2i in SIDES:
		var there: int = at(cell + side)
		if there == WATER:
			points += def.water_bonus
		elif there >= 0:
			pair_sum += _pair_table[kind][there]
	if half_pairs:
		return points * 2 + pair_sum
	return points + pair_sum


func _roll_offers() -> void:
	offers.clear()
	var total: float = 0.0
	for b: IslandBuilding in rules.buildings:
		total += b.weight
	for i: int in rules.offers_per_turn:
		var pick: float = rng.randf() * total
		var chosen: int = rules.buildings.size() - 1
		for k: int in rules.buildings.size():
			pick -= rules.buildings[k].weight
			if pick < 0.0:
				chosen = k
				break
		offers.append(chosen)
