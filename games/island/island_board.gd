class_name IslandBoard
extends Control
## Draws the island grid and reports taps on cells.

signal cell_tapped(cell: Vector2i)

const WATER: Color = Color("1e6f9f")
const DEEP: Color = Color("17597f")
const LAND: Color = Color("d8c48f")
const LAND_DOOMED: Color = Color("c9a36b")
const GRID: Color = Color(0, 0, 0, 0.15)
const HIGHLIGHT: Color = Color("fff59d")

var game: IslandGame
var cell_size: float = 96.0
var preview_cell: Vector2i = Vector2i(-1, -1)
var preview_kind: int = -1
var preview_neighbours: Array = []
var _font: Font


func _ready() -> void:
	_font = ThemeDB.fallback_font
	mouse_filter = Control.MOUSE_FILTER_STOP


func board_size() -> Vector2:
	return Vector2.ONE * cell_size * (game.rules.size + 1)


func _get_minimum_size() -> Vector2:
	return board_size() if game != null else Vector2.ZERO


func _cell_rect(cell: Vector2i) -> Rect2:
	var origin: Vector2 = Vector2.ONE * cell_size * 0.5
	return Rect2(origin + Vector2(cell) * cell_size, Vector2.ONE * cell_size)


## Centre of a cell in global canvas coordinates.
func cell_center_global(cell: Vector2i) -> Vector2:
	return get_global_transform() * _cell_rect(cell).get_center()


func _gui_input(event: InputEvent) -> void:
	var mb: InputEventMouseButton = event as InputEventMouseButton
	if mb == null or not mb.pressed or mb.button_index != MOUSE_BUTTON_LEFT:
		return
	var local: Vector2 = mb.position - Vector2.ONE * cell_size * 0.5
	var cell: Vector2i = Vector2i(floori(local.x / cell_size), floori(local.y / cell_size))
	if game.in_grid(cell):
		accept_event()
		cell_tapped.emit(cell)


func _draw() -> void:
	if game == null:
		return
	draw_rect(Rect2(Vector2.ZERO, board_size()), DEEP)
	var doomed_ring: int = game.floods_done if game.turns_to_flood() != -1 else -1
	for y: int in game.rules.size:
		for x: int in game.rules.size:
			var cell: Vector2i = Vector2i(x, y)
			var rect: Rect2 = _cell_rect(cell)
			var here: int = game.at(cell)
			if here == IslandGame.WATER:
				draw_rect(rect, WATER)
				continue
			var ground: Color = LAND_DOOMED if game.ring_of(cell) == doomed_ring else LAND
			draw_rect(rect, ground)
			draw_rect(rect, GRID, false, 2.0)
			if here >= 0:
				_draw_building(rect, game.rules.buildings[here], 1.0)
	if preview_kind >= 0 and game.in_grid(preview_cell):
		for n: Variant in preview_neighbours:
			var nr: Rect2 = _cell_rect(n as Vector2i)
			draw_rect(nr.grow(-4.0), HIGHLIGHT, false, 6.0)
		var rect: Rect2 = _cell_rect(preview_cell)
		_draw_building(rect, game.rules.buildings[preview_kind], 0.6)
		draw_rect(rect.grow(-2.0), Color.WHITE, false, 6.0)


func _draw_building(rect: Rect2, def: IslandBuilding, alpha: float) -> void:
	var inner: Rect2 = rect.grow(-10.0)
	draw_rect(inner, Color(def.color, alpha))
	draw_rect(inner, Color(0, 0, 0, 0.3 * alpha), false, 3.0)
	var letter: String = def.display_name.substr(0, 2)
	draw_string(_font, Vector2(inner.position.x, inner.get_center().y + 16.0), letter, HORIZONTAL_ALIGNMENT_CENTER, inner.size.x, 36, Color(0.1, 0.1, 0.1, alpha))
