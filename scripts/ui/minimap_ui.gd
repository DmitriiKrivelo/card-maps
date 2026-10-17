extends Control
class_name MinimapUI

const MAX_CELL: float = 40.0
const GAP: float = 6.0
const PADDING: float = 10.0

func _ready() -> void:
	EventBus.room_placed.connect(_on_any_change)
	EventBus.room_entered.connect(_on_any_change)
	EventBus.run_started.connect(_on_any_change)
	queue_redraw()

func _on_any_change(_a = null, _b = null) -> void:
	queue_redraw()

func _draw() -> void:
	if MapManager.occupied.is_empty(): return
	var min_x: int = 0
	var max_x: int = 0
	var min_y: int = 0
	var max_y: int = 0
	for cell in MapManager.occupied.keys():
		var c: Vector2i = cell
		min_x = min(min_x, c.x)
		max_x = max(max_x, c.x)
		min_y = min(min_y, c.y)
		max_y = max(max_y, c.y)

	var cols: int = max_x - min_x + 1
	var rows: int = max_y - min_y + 1

	var avail_w: float = size.x - PADDING * 2.0
	var avail_h: float = size.y - PADDING * 2.0
	var cell_size: float = min(avail_w / float(cols), avail_h / float(rows))
	cell_size = min(cell_size, MAX_CELL)
	var total_w: float = cols * cell_size + (cols - 1) * GAP
	var total_h: float = rows * cell_size + (rows - 1) * GAP
	var offset := Vector2((size.x - total_w) * 0.5, (size.y - total_h) * 0.5)

	for cell in MapManager.occupied.keys():
		var room: RoomInstance = MapManager.occupied[cell]
		var c: Vector2i = cell
		var col: int = c.x - min_x
		var row: int = c.y - min_y
		var pos: Vector2 = offset + Vector2(col * (cell_size + GAP), row * (cell_size + GAP))
		var rect := Rect2(pos, Vector2(cell_size, cell_size))

		var is_current: bool = MapManager.current_room == room
		var is_cleared: bool = room.is_cleared
		var fill: Color
		if is_current: fill = Color(1.0, 0.85, 0.2)
		elif is_cleared: fill = Color(0.5, 0.5, 0.5)
		else: fill = Color(0.8, 0.4, 0.4)
		draw_rect(rect, fill)
		draw_rect(rect, Color(0.1, 0.1, 0.1), false, 1.5)

		var d: int = room.card_data.doors if room.card_data != null else 0
		var t: float = max(2.0, cell_size * 0.18)
		var door_col: Color = Color.GOLD
		if d & MapManager.DIR_N: draw_rect(Rect2(pos.x + cell_size * 0.35, pos.y - t, cell_size * 0.3, t), door_col)
		if d & MapManager.DIR_S: draw_rect(Rect2(pos.x + cell_size * 0.35, pos.y + cell_size, cell_size * 0.3, t), door_col)
		if d & MapManager.DIR_W: draw_rect(Rect2(pos.x - t, pos.y + cell_size * 0.35, t, cell_size * 0.3), door_col)
		if d & MapManager.DIR_E: draw_rect(Rect2(pos.x + cell_size, pos.y + cell_size * 0.35, t, cell_size * 0.3), door_col)
