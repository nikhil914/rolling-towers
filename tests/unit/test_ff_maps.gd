extends GutTest
## Friendly Fire maps must stay clear of the play HUD at 1920x1080: the stats
## chip covers the top left, the shop bar covers the bottom.

const CHIP: Rect2 = Rect2(0, 0, 1372, 192)
const SHOP_TOP: float = 864.0
const SPOT_RADIUS: float = 46.0
const LANE_HALF_WIDTH: float = 37.0

var level_list: TdLevelList = load("res://games/friendly_fire/data/levels.tres")


func test_build_spots_are_not_under_the_hud() -> void:
	for level: TdLevel in level_list.levels:
		for spot: Vector2 in level.map.spots:
			assert_false(CHIP.grow(SPOT_RADIUS).has_point(spot), "%s spot %s is under the stats" % [level.map.id, spot])
			assert_lte(spot.y + SPOT_RADIUS, SHOP_TOP + 2.0, "%s spot %s is under the shop" % [level.map.id, spot])


func test_lanes_are_not_under_the_hud() -> void:
	for level: TdLevel in level_list.levels:
		for path: PackedVector2Array in level.map.paths:
			for point: Vector2 in path:
				assert_gte(point.y - LANE_HALF_WIDTH, CHIP.end.y, "%s lane at %s is under the stats" % [level.map.id, point])
				assert_lte(point.y + LANE_HALF_WIDTH, SHOP_TOP, "%s lane at %s is under the shop" % [level.map.id, point])


func test_build_spots_are_clear_of_lanes_and_each_other() -> void:
	for level: TdLevel in level_list.levels:
		var spots: PackedVector2Array = level.map.spots
		for i: int in spots.size():
			for path: PackedVector2Array in level.map.paths:
				for p: int in path.size() - 1:
					var near: Vector2 = Geometry2D.get_closest_point_to_segment(spots[i], path[p], path[p + 1])
					assert_gte(spots[i].distance_to(near), LANE_HALF_WIDTH + SPOT_RADIUS, "%s spot %s is on a lane" % [level.map.id, spots[i]])
			for j: int in range(i + 1, spots.size()):
				assert_gte(spots[i].distance_to(spots[j]), SPOT_RADIUS * 2.0, "%s spots %d and %d overlap" % [level.map.id, i, j])
