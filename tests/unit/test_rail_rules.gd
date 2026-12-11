extends GutTest

var curve: Curve2D


func before_each() -> void:
	curve = TdMapDef.make_curve(PackedVector2Array([Vector2(0, 0), Vector2(400, 0)]))


func test_closest_offset_projects_onto_rail() -> void:
	assert_almost_eq(RailRules.closest_offset(curve, Vector2(150, 80)), 150.0, 1.0)


func test_closest_offset_clamps_to_ends() -> void:
	assert_almost_eq(RailRules.closest_offset(curve, Vector2(-300, 10)), 0.0, 0.01)
	assert_almost_eq(RailRules.closest_offset(curve, Vector2(900, -50)), 400.0, 1.0)


func test_movement_is_capped_per_tick() -> void:
	var next: float = RailRules.step_offset(0.0, 300.0, 220.0, 0.1, 0.0, 400.0)
	assert_almost_eq(next, 22.0, 0.001)
	var back: float = RailRules.step_offset(100.0, 0.0, 220.0, 0.1, 0.0, 400.0)
	assert_almost_eq(back, 78.0, 0.001)


func test_movement_never_overshoots() -> void:
	assert_almost_eq(RailRules.step_offset(95.0, 100.0, 220.0, 0.1, 0.0, 400.0), 100.0, 0.001)


func test_free_range_respects_neighbours() -> void:
	var r: Vector2 = RailRules.free_range(200.0, PackedFloat32Array([50.0, 350.0]), 90.0, 400.0)
	assert_almost_eq(r.x, 140.0, 0.001)
	assert_almost_eq(r.y, 260.0, 0.001)


func test_has_room() -> void:
	assert_true(RailRules.has_room(200.0, PackedFloat32Array([100.0]), 90.0))
	assert_false(RailRules.has_room(150.0, PackedFloat32Array([100.0]), 90.0))
