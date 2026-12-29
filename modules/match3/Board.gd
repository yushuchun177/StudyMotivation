class_name Match3Board
extends Control

signal cell_selected(cell: Vector2i)

const GEM_COLORS: Array[Color] = [
	Color("#f17864"), Color("#f2c14e"), Color("#5ec8d8"),
	Color("#7ee08a"), Color("#b892ff"), Color("#ff9ecd")
]

var manager: Match3Manager
var cell_size: Vector2 = Vector2(96, 96)
var first_cell: Vector2i = Vector2i(-1, -1)

func setup(mgr: Match3Manager) -> void:
	manager = mgr

func screen_to_cell(pos: Vector2) -> Vector2i:
	if cell_size.x <= 0.0 or cell_size.y <= 0.0:
		return Vector2i(-1, -1)
	return Vector2i(int(pos.x / cell_size.x), int(pos.y / cell_size.y))

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			cell_selected.emit(screen_to_cell(mb.position))

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, custom_minimum_size), UIStyle.PANEL)
	if manager == null or manager.board.is_empty():
		return
	for y in range(manager.height):
		for x in range(manager.width):
			var r: Rect2 = Rect2(Vector2(float(x) * cell_size.x, float(y) * cell_size.y), cell_size)
			draw_rect(r.grow(-2.0), Color("#22304a") if (x + y) % 2 == 0 else Color("#1b273d"))
			var gem: Gem = manager.board[y][x] as Gem
			if gem == null:
				continue
			var col: Color = GEM_COLORS[gem.gem_type % GEM_COLORS.size()]
			var center: Vector2 = r.position + cell_size * 0.5
			var radius: float = minf(cell_size.x, cell_size.y) * 0.32
			var gtype: int = gem.gem_type % GEM_COLORS.size()
			match gtype:
				0: draw_circle(center, radius, col)
				1: draw_rect(Rect2(center - Vector2(radius, radius), Vector2(radius * 2, radius * 2)), col)
				2: draw_colored_polygon(_triangle(center, radius), col)
				3: draw_colored_polygon(_diamond(center, radius), col)
				4: draw_circle(center, radius, col); draw_circle(center, radius * 0.45, UIStyle.PANEL)
				_: draw_rect(Rect2(center - Vector2(radius, radius), Vector2(radius * 2, radius * 2)).grow(-radius * 0.35), col)
			if first_cell == Vector2i(x, y):
				draw_arc(center, radius + 6.0, 0.0, TAU, 20, UIStyle.ACCENT, 3.0, true)

func _triangle(c: Vector2, r: float) -> PackedVector2Array:
	return PackedVector2Array([c + Vector2(0, -r), c + Vector2(-r, r), c + Vector2(r, r)])

func _diamond(c: Vector2, r: float) -> PackedVector2Array:
	return PackedVector2Array([c + Vector2(0, -r), c + Vector2(r, 0), c + Vector2(0, r), c + Vector2(-r, 0)])
