extends Node2D
class_name RoomInstance

const DOOR_SCENE: PackedScene = preload("res://scenes/rooms/Door.tscn")

## Толщина стен комнаты.
const WALL_THICKNESS: float = 10.0

## Ширина проёма в стене под дверь.
const DOOR_GAP: float = 60.0

## Блокировки проёмов: bit → StaticBody2D. Есть только там, где нет соседа.
var _door_blockers: Dictionary = {}

var card_data: RoomCardData
var grid_position: Vector2i
var is_cleared: bool = false
var _room_visual: Node2D
var _doors_container: Node2D


func setup(card: RoomCardData, grid_pos: Vector2i) -> void:
	card_data = card
	grid_position = grid_pos
	name = "Room_%d_%d" % [grid_pos.x, grid_pos.y]
	position = Vector2(grid_pos) * MapManager.ROOM_SIZE
	_room_visual = card.room_scene.instantiate()
	add_child(_room_visual)
	_spawn_walls()
	_spawn_doors()
	EventBus.room_placed.connect(_on_any_room_placed)
	_update_door_blockers()


func _spawn_walls() -> void:
	var body := StaticBody2D.new()
	body.name = "Walls"
	add_child(body)
	var sz: Vector2 = MapManager.ROOM_SIZE
	var t: float = WALL_THICKNESS
	var gap_half: float = DOOR_GAP * 0.5
	var half_x: float = sz.x * 0.5
	var half_y: float = sz.y * 0.5

	# Север (верх)
	if card_data.doors & MapManager.DIR_N:
		_add_wall_h(body, 0, 0, half_x - gap_half, t)
		_add_wall_h(body, half_x + gap_half, 0, half_x - gap_half, t)
	else:
		_add_wall_h(body, 0, 0, sz.x, t)

	# Юг (низ)
	if card_data.doors & MapManager.DIR_S:
		_add_wall_h(body, 0, sz.y - t, half_x - gap_half, t)
		_add_wall_h(body, half_x + gap_half, sz.y - t, half_x - gap_half, t)
	else:
		_add_wall_h(body, 0, sz.y - t, sz.x, t)

	# Запад (лево)
	if card_data.doors & MapManager.DIR_W:
		_add_wall_h(body, 0, 0, t, half_y - gap_half)
		_add_wall_h(body, 0, half_y + gap_half, t, half_y - gap_half)
	else:
		_add_wall_h(body, 0, 0, t, sz.y)

	# Восток (право)
	if card_data.doors & MapManager.DIR_E:
		_add_wall_h(body, sz.x - t, 0, t, half_y - gap_half)
		_add_wall_h(body, sz.x - t, half_y + gap_half, t, half_y - gap_half)
	else:
		_add_wall_h(body, sz.x - t, 0, t, sz.y)


## Добавляет прямоугольный сегмент стены. x,y — левый верхний угол, w,h — размеры.
func _add_wall_h(parent: StaticBody2D, x: float, y: float, w: float, h: float) -> void:
	if w <= 0.0 or h <= 0.0:
		return
	var shape := RectangleShape2D.new()
	shape.size = Vector2(w, h)
	var cs := CollisionShape2D.new()
	cs.shape = shape
	cs.position = Vector2(x + w * 0.5, y + h * 0.5)
	parent.add_child(cs)


func _spawn_doors() -> void:
	_doors_container = Node2D.new()
	_doors_container.name = "Doors"
	add_child(_doors_container)
	var half: Vector2 = MapManager.ROOM_SIZE * 0.5
	var sz: Vector2 = MapManager.ROOM_SIZE
	if card_data.doors & MapManager.DIR_N:
		_add_door(MapManager.DIR_N, Vector2(half.x, 0))
	if card_data.doors & MapManager.DIR_E:
		_add_door(MapManager.DIR_E, Vector2(sz.x, half.y))
	if card_data.doors & MapManager.DIR_S:
		_add_door(MapManager.DIR_S, Vector2(half.x, sz.y))
	if card_data.doors & MapManager.DIR_W:
		_add_door(MapManager.DIR_W, Vector2(0, half.y))


func _add_door(bit: int, pos: Vector2) -> void:
	var door: Door = DOOR_SCENE.instantiate()
	door.direction_bit = bit
	door.owner_room = self
	door.position = pos
	_doors_container.add_child(door)


func mark_cleared() -> void:
	if is_cleared:
		return
	is_cleared = true
	EventBus.room_cleared.emit(self)


func get_world_position() -> Vector2:
	return global_position


func get_world_center() -> Vector2:
	return global_position + MapManager.ROOM_SIZE * 0.5
	
	
	## Пересоздаёт блокировки для дверей, за которыми нет комнат.
func _update_door_blockers() -> void:
	for bit: int in [MapManager.DIR_N, MapManager.DIR_E, MapManager.DIR_S, MapManager.DIR_W]:
		if (card_data.doors & bit) == 0:
			continue
		var offset: Vector2i = MapManager.DIRECTIONS[bit]
		var neighbor_cell: Vector2i = grid_position + offset
		var has_neighbor: bool = MapManager.get_room_at(neighbor_cell) != null
		if has_neighbor and _door_blockers.has(bit):
			_door_blockers[bit].queue_free()
			_door_blockers.erase(bit)
		elif not has_neighbor and not _door_blockers.has(bit):
			_door_blockers[bit] = _create_door_blocker(bit)


## Создаёт невидимую стену в проёме двери.
func _create_door_blocker(bit: int) -> StaticBody2D:
	var sz: Vector2 = MapManager.ROOM_SIZE
	var t: float = WALL_THICKNESS
	var gap: float = DOOR_GAP
	var half_x: float = sz.x * 0.5
	var half_y: float = sz.y * 0.5
	var body := StaticBody2D.new()
	body.name = "DoorBlocker_%d" % bit
	add_child(body)
	var shape := RectangleShape2D.new()
	var cs := CollisionShape2D.new()
	match bit:
		MapManager.DIR_N:
			shape.size = Vector2(gap, t)
			cs.position = Vector2(half_x, t * 0.5)
		MapManager.DIR_S:
			shape.size = Vector2(gap, t)
			cs.position = Vector2(half_x, sz.y - t * 0.5)
		MapManager.DIR_W:
			shape.size = Vector2(t, gap)
			cs.position = Vector2(t * 0.5, half_y)
		MapManager.DIR_E:
			shape.size = Vector2(t, gap)
			cs.position = Vector2(sz.x - t * 0.5, half_y)
	cs.shape = shape
	body.add_child(cs)
	return body


## Слушаем появление новых комнат — пересматриваем блокировки.
func _on_any_room_placed(_card: RoomCardData, _cell: Vector2i) -> void:
	_update_door_blockers()
