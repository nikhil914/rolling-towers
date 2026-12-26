extends GutTest
## Checks that every piece with artwork points at a picture that suits the
## view: square, see-through at the corners and with mipmaps for small sizes.


func _check(texture: Texture2D, label: String) -> void:
	assert_not_null(texture, "%s has a picture" % label)
	if texture == null:
		return
	assert_eq(texture.get_width(), texture.get_height(), "%s is square" % label)
	var img: Image = texture.get_image()
	assert_true(img.has_mipmaps(), "%s has mipmaps" % label)
	assert_almost_eq(img.get_pixel(0, 0).a, 0.0, 0.01, "%s has a clear corner" % label)


func test_rolling_towers_pictures() -> void:
	var tower_set: RtTowerSet = load("res://games/rolling_towers/data/towers.tres")
	for tower: TdTowerDef in tower_set.towers:
		_check(tower.sprite, tower.id)


func test_friendly_fire_pictures() -> void:
	var config: FfConfig = load("res://games/friendly_fire/data/config.tres")
	for tower: TdTowerDef in config.towers:
		_check(tower.sprite, tower.id)
