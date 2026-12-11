extends SceneTree
## Draws placeholder launcher icons into res://art/icon/. Replace them with real art later.
## Run: godot --headless --path . -s res://tools/make_icons.gd

const BG: Color = Color("1d2b3a")
const RAIL: Color = Color("90a4ae")
const TOWER: Color = Color("4fc3f7")
const ACCENT: Color = Color("f39c12")


func _init() -> void:
	var size: int = 432
	var bg: Image = Image.create(size, size, false, Image.FORMAT_RGBA8)
	bg.fill(BG)
	bg.save_png("res://art/icon/background.png")
	var fg: Image = Image.create(size, size, false, Image.FORMAT_RGBA8)
	fg.fill(Color(0, 0, 0, 0))
	_draw_mark(fg, size)
	fg.save_png("res://art/icon/foreground.png")
	var main: Image = Image.create(size, size, false, Image.FORMAT_RGBA8)
	main.fill(BG)
	_draw_mark(main, size)
	main.resize(192, 192, Image.INTERPOLATE_LANCZOS)
	main.save_png("res://art/icon/icon_192.png")
	print("icons written")
	quit()


## A tower on a rail, kept inside the adaptive icon safe zone (the middle 66%).
func _draw_mark(img: Image, size: int) -> void:
	var c: float = size * 0.5
	for y: int in size:
		for x: int in size:
			var p: Vector2 = Vector2(x, y)
			if absf(y - c - 70.0) < 10.0 and absf(x - c) < 120.0:
				img.set_pixel(x, y, RAIL)
			var t: Vector2 = p - Vector2(c, c - 10.0)
			if t.y < 60.0 and t.y > -80.0 and absf(t.x) < (t.y + 80.0) * 0.55:
				img.set_pixel(x, y, TOWER)
			if p.distance_to(Vector2(c, c + 70.0)) < 22.0:
				img.set_pixel(x, y, ACCENT)
