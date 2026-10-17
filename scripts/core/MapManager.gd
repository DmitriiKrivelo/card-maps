extends Node

## Ядро карты забега. Хранит занятые клетки и создаёт комнаты из карт.

## Размер одной комнаты в пикселях.
const ROOM_SIZE: Vector2 = Vector2(960, 540)

##Зазор между комнатами в пикселях
const ROOM_GAP: float = 100.0

## Битовая маска направлений.
const DIR_N: int = 1
const DIR_E: int = 2
const DIR_S: int = 4
const DIR_W: int = 8

## Смещения по сетке для каждого направления.
const DIRECTIONS: Dictionary = {
	DIR_N: Vector2i(0, -1),
	DIR_E: Vector2i(1, 0),
	DIR_S: Vector2i(0, 1),
	DIR_W: Vector2i(-1, 0),
}

## Противоположные направления (для проверки стыковки дверей).
const OPPOSITE: Dictionary = {
	DIR_N: DIR_S,
	DIR_E: DIR_W,
	DIR_S: DIR_N,
	DIR_W: DIR_E,
}

## Координаты стартовой комнаты.
const START_CELL: Vector2i = Vector2i(0, 0)

## Карта забега: клетка -> RoomInstance.
var occupied: Dictionary = {}

## Ссылка на стартовую комнату.
var starting_room: RoomInstance = null

## Ссылка на комнату, в которой сейчас игрок.
var current_room: RoomInstance = null

## Контейнер, куда добавляются комнаты как дети.
var _container: Node2D = null


## Регистрирует ноду-контейнер для комнат. Вызывается из Main.gd.
func setup(container: Node2D) -> void:
	_container = container


## Начинает новый забег: очищает карту и ставит стартовую комнату в (0, 0).
func start_run(starting_card: RoomCardData) -> RoomInstance:
	if _container == null:
		push_error("MapManager: container not set. Call setup() first.")
		return null
	if starting_card == null or starting_card.room_scene == null:
		push_error("MapManager: starting_card is null or has no room_scene.")
		return null
	clear()
	var room: RoomInstance = _spawn_room(starting_card, START_CELL)
	starting_room = room
	starting_room.is_spawned = true
	starting_room.is_cleared = true
	current_room = room
	return room


## Проверяет, можно ли поставить карту в клетку.
## Условия стыковки: дверь+дверь или стена+стена.
func can_place(card: RoomCardData, cell: Vector2i) -> bool:
	if card == null or card.room_scene == null:
		return false
	if occupied.has(cell):
		return false
		
	var has_neighbor: bool = false
	for bit: int in DIRECTIONS.keys():
		var offset: Vector2i = DIRECTIONS[bit]
		var neighbor_cell: Vector2i = cell + offset
		
		if not occupied.has(neighbor_cell):
			continue
			
		has_neighbor = true
		var neighbor: RoomInstance = occupied[neighbor_cell]
		var opposite_bit: int = OPPOSITE[bit]
		
		var new_has_door: bool = (card.doors & bit) != 0
		var neighbor_has_door: bool = (neighbor.card_data.doors & opposite_bit) != 0
		
		# Если дверь есть только с одной стороны — стыковка невозможна.
		# (дверь+дверь - ок, стена+стена - ок, дверь+стена - нельзя)
		if new_has_door != neighbor_has_door:
			return false
			
	return has_neighbor


## Создаёт комнату из карты в указанной клетке.
## Возвращает RoomInstance или null, если поставить нельзя.
func place_card(card: RoomCardData, cell: Vector2i) -> RoomInstance:
	if not can_place(card, cell):
		push_error("MapManager: cannot place card '%s' at %s" % [card.id if card else "null", str(cell)])
		return null
	var room: RoomInstance = _spawn_room(card, cell)
	EventBus.room_placed.emit(card, cell)
	return room


## Пытается выложить карту за дверью текущей комнаты.
## from_room — комната, из которой выкладываем.
## door_bit — бит двери (DIR_N, DIR_E, DIR_S, DIR_W).
func try_place_at_door(card: RoomCardData, from_room: RoomInstance, door_bit: int) -> RoomInstance:
	if from_room == null:
		push_error("MapManager: from_room is null.")
		return null
	if not DIRECTIONS.has(door_bit):
		push_error("MapManager: invalid door_bit %d" % door_bit)
		return null
	var offset: Vector2i = DIRECTIONS[door_bit]
	var target_cell: Vector2i = from_room.grid_position + offset
	return place_card(card, target_cell)


## Возвращает комнату в клетке или null.
func get_room_at(cell: Vector2i) -> RoomInstance:
	return occupied.get(cell, null)


## Возвращает все клетки, куда можно поставить эту карту. Для отладки и подсветки.
func get_placeable_cells(card: RoomCardData) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	var candidates: Dictionary = {}
	for cell: Vector2i in occupied.keys():
		for bit: int in DIRECTIONS.keys():
			var offset: Vector2i = DIRECTIONS[bit]
			candidates[cell + offset] = true
	for cell: Vector2i in candidates.keys():
		if can_place(card, cell):
			result.append(cell)
	return result


## Мировая позиция левого верхнего угла комнаты с учетом зазора.
func grid_to_world(cell: Vector2i) -> Vector2:
	var step := ROOM_SIZE + Vector2(ROOM_GAP, ROOM_GAP)
	return Vector2(cell) * step


## Клетка по мировой позиции с учетом зазора.
func world_to_grid(world_pos: Vector2) -> Vector2i:
	var step := ROOM_SIZE + Vector2(ROOM_GAP, ROOM_GAP)
	return Vector2i(floori(world_pos.x / step.x), floori(world_pos.y / step.y))


## Количество комнат на карте.
func get_room_count() -> int:
	return occupied.size()


## Очищает карту забега.
func clear() -> void:
	for room in occupied.values():
		if is_instance_valid(room):
			room.queue_free()
	occupied.clear()
	starting_room = null
	current_room = null


## Внутренний: создаёт RoomInstance и добавляет в контейнер.
func _spawn_room(card: RoomCardData, cell: Vector2i) -> RoomInstance:
	var room := RoomInstance.new()
	_container.add_child(room)
	room.setup(card, cell)
	occupied[cell] = room
	return room
	
