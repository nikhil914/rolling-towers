class_name IslandBoard
extends Control
## Draws the island as a board-game tile set and turns touches into cells.
## A tap picks the cell under the finger. A drag aims a lifted cursor above
## the finger, so small cells stay easy to hit, and only previews.

signal cell_tapped(cell: Vector2i)
signal cell_aimed(cell: Vector2i)

## Fraction of a cell the aim cursor sits above the finger while dragging.
const AIM_LIFT_CELLS: float = 1.0
const POP_SECONDS: float = 0.3
const FLOOD_SECONDS: float = 0.45

var game: IslandGame
var cell_size: float = 96.0
var preview_cell: Vector2i = Vector2i(-1, -1)
var preview_kind: int = -1
var preview_neighbours: Array = []
var _press_at: Vector2 = Vector2.INF
var _dragging: bool = false
var _aim: Vector2i = Vector2i(-1, -1)
## cell -> seconds since its pop or flood started.
var _pops: Dictionary = {}
var _floods: Dictionary = {}
## One invisible focusable button per cell, so keyboards and screen readers
## can move over the board. Touch still goes to the board itself.
var _cell_buttons: Dictionary = {}


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	refresh_cells()


## Spoken text for a cell: "Row 2, column 3, Farm, floods soon".
static func describe(island: IslandGame, cell: Vector2i) -> String:
	var here: int = island.at(cell)
	var state: String = Strings.CELL_EMPTY
	if here == IslandGame.WATER:
		state = Strings.CELL_WATER
	elif here >= 0:
		state = island.rules.buildings[here].display_name
	if here != IslandGame.WATER and island.turns_to_flood() != -1 and island.ring_of(cell) == island.floods_done:
		state += Strings.CELL_DOOMED
	return Strings.CELL_A11Y % [cell.y + 1, cell.x + 1, state]


## Builds the cell buttons on first use and updates what they say.
func refresh_cells() -> void:
	if game == null:
		return
	var empty: StyleBoxEmpty = StyleBoxEmpty.new()
	for y: int in game.rules.size:
		for x: int in game.rules.size:
			var cell: Vector2i = Vector2i(x, y)
			var b: Button = _cell_buttons.get(cell) as Button
			if b == null:
				b = Button.new()
				b.flat = true
				b.mouse_filter = Control.MOUSE_FILTER_IGNORE
				b.focus_mode = Control.FOCUS_ALL
				for state: StringName in [&"normal", &"hover", &"pressed", &"disabled", &"hover_pressed"]:
					b.add_theme_stylebox_override(state, empty)
				var rect: Rect2 = _cell_rect(cell)
				b.position = rect.position
				b.size = rect.size
				b.focus_entered.connect(func() -> void: cell_aimed.emit(cell))
				b.pressed.connect(func() -> void: cell_tapped.emit(cell))
				add_child(b)
				_cell_buttons[cell] = b
			b.accessibility_name = describe(game, cell)


func board_size() -> Vector2:
	return Vector2.ONE * cell_size * (game.rules.size + 1)


func _get_minimum_size() -> Vector2:
	return board_size() if game != null else Vector2.ZERO


func _cell_rect(cell: Vector2i) -> Rect2:
	var origin: Vector2 = Vector2.ONE * cell_size * 0.5
	return Rect2(origin + Vector2(cell) * cell_size, Vector2.ONE * cell_size)


func cell_at(local: Vector2) -> Vector2i:
	var p: Vector2 = local - Vector2.ONE * cell_size * 0.5
	return Vector2i(floori(p.x / cell_size), floori(p.y / cell_size))


## Centre of a cell in global canvas coordinates.
func cell_center_global(cell: Vector2i) -> Vector2:
	return get_global_transform() * _cell_rect(cell).get_center()


func animate_place(cell: Vector2i) -> void:
	_pops[cell] = 0.0


## Pops every building in a wave from the centre, for the end of a game.
func celebrate() -> void:
	var mid: Vector2 = Vector2.ONE * (game.rules.size - 1) * 0.5
	for y: int in game.rules.size:
		for x: int in game.rules.size:
			var cell: Vector2i = Vector2i(x, y)
			if game.at(cell) >= 0:
				_pops[cell] = -Vector2(cell).distance_to(mid) * UI.motion(0.06)


func animate_flood(flooded: Array[Vector2i]) -> void:
	for cell: Vector2i in flooded:
		_floods[cell] = 0.0


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and (event as InputEventScreenTouch).index == 0:
		var touch: InputEventScreenTouch = event
		accept_event()
		if touch.pressed:
			_press_at = touch.position
			_dragging = false
		elif _press_at != Vector2.INF:
			if _dragging:
				if game.in_grid(_aim):
					cell_aimed.emit(_aim)
			else:
				var cell: Vector2i = cell_at(touch.position)
				if game.in_grid(cell):
					cell_tapped.emit(cell)
			_press_at = Vector2.INF
			_dragging = false
			_aim = Vector2i(-1, -1)
			queue_redraw()
	elif event is InputEventScreenDrag and (event as InputEventScreenDrag).index == 0 and _press_at != Vector2.INF:
		var drag: InputEventScreenDrag = event
		accept_event()
		if drag.position.distance_to(_press_at) > cell_size * 0.4:
			_dragging = true
		if _dragging:
			var aim: Vector2i = cell_at(drag.position - Vector2(0, cell_size * AIM_LIFT_CELLS))
			if aim != _aim and game.in_grid(aim):
				_aim = aim
				cell_aimed.emit(aim)
			queue_redraw()


func _process(delta: float) -> void:
	if _pops.is_empty() and _floods.is_empty():
		return
	for d: Dictionary in [_pops, _floods]:
		var limit: float = POP_SECONDS if d == _pops else FLOOD_SECONDS
		for cell: Variant in d.keys():
			d[cell] = float(d[cell]) + delta
			if float(d[cell]) >= UI.motion(limit):
				d.erase(cell)
	queue_redraw()


func _draw() -> void:
	if game == null:
		return
	var b: UiBoardPalette = UI.board()
	draw_rect(Rect2(Vector2.ZERO, board_size()), b.deep)
	var doomed_ring: int = game.floods_done if game.turns_to_flood() != -1 else -1
	var bevel: float = maxf(cell_size * 0.06, 2.0)
	for y: int in game.rules.size:
		for x: int in game.rules.size:
			var cell: Vector2i = Vector2i(x, y)
			var rect: Rect2 = _cell_rect(cell)
			var here: int = game.at(cell)
			if here == IslandGame.WATER:
				draw_rect(rect, b.water)
				if _floods.has(cell):
					var t: float = clampf(float(_floods[cell]) / UI.motion(FLOOD_SECONDS), 0.0, 1.0)
					draw_rect(rect.grow(-rect.size.x * 0.5 * t), Color(b.land_doomed, 1.0 - t))
				continue
			var ground: Color = b.land_doomed if game.ring_of(cell) == doomed_ring else b.land
			var tile: Rect2 = rect.grow(-1.0)
			draw_rect(tile, ground.darkened(0.12))
			draw_rect(Rect2(tile.position, tile.size - Vector2(0, bevel)), ground)
			draw_rect(tile, b.grid, false, 1.5)
			if game.ring_of(cell) == doomed_ring:
				var stripe: float = cell_size * 0.25
				draw_line(tile.position + Vector2(0, stripe), tile.position + Vector2(stripe, 0), b.grid, 2.0)
			if here >= 0:
				var grow: float = 1.0
				if _pops.has(cell):
					var p: float = clampf(maxf(float(_pops[cell]), 0.0) / UI.motion(POP_SECONDS), 0.0, 1.0)
					grow = 1.0 + sin(p * PI) * (0.0 if UI.reduce_motion() else 0.18)
				_draw_building(rect, game.rules.buildings[here], 1.0, grow)
	if preview_kind >= 0 and game.in_grid(preview_cell):
		for n: Variant in preview_neighbours:
			var nr: Rect2 = _cell_rect(n as Vector2i)
			draw_rect(nr.grow(-4.0), b.highlight, false, maxf(cell_size * 0.07, 3.0))
		var rect2: Rect2 = _cell_rect(preview_cell)
		_draw_building(rect2, game.rules.buildings[preview_kind], 0.65, 1.0)
		draw_rect(rect2.grow(-2.0), b.cursor, false, maxf(cell_size * 0.07, 3.0))
	if _dragging and game.in_grid(_aim):
		var r: Rect2 = _cell_rect(_aim)
		draw_arc(r.get_center(), cell_size * 0.62, 0.0, TAU, 32, b.cursor, 3.0, true)


## Draws a building as a tile with a simple shape, so each kind can be told
## apart without colour.
func _draw_building(rect: Rect2, def: IslandBuilding, alpha: float, grow: float) -> void:
	var b: UiBoardPalette = UI.board()
	var c: Vector2 = rect.get_center()
	var s: float = rect.size.x * 0.4 * grow
	var inner: Rect2 = Rect2(c - Vector2.ONE * s, Vector2.ONE * s * 2.0)
	draw_rect(Rect2(inner.position + Vector2(0, s * 0.12), inner.size), Color(b.shadow, b.shadow.a * alpha))
	var tile_color: Color = def.color.lightened(def.sprite_tile_lighten) if def.sprite != null else def.color
	draw_rect(inner, Color(tile_color, alpha))
	draw_rect(inner, Color(b.piece_edge, b.piece_edge.a * alpha), false, 2.0)
	if def.sprite != null:
		draw_texture_rect(def.sprite, inner, false, Color(Color.WHITE, alpha))
		return
	IslandBuilding.draw_glyph(self, def.id, c, s * 0.75, Color(b.building_ink, b.building_ink.a * alpha))
