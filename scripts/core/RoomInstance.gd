extends Node2D
class_name RoomInstance

const DOOR_SCENE: PackedScene = preload("res://scenes/rooms/Door.tscn")
const WALL_THICKNESS: float = 10.0
const DOOR_GAP: float = 100.0

## Отступ от стен для спавна врагов.
const SPAWN_MARGIN: float = 100.0

var card_data: RoomCardData
var grid_position: Vector2i
var is_cleared: bool = false
var is_spawned: bool = false

var _room_visual: Node2D
var _doors_container: Node2D
var _enemies_container: Node2D
var _door_blockers: Dictionary = {}

## true, если игрок вошёл в комнату, но ещё не вышел из дверной зоны.
var _pending_activation: bool = false


func setup(card: RoomCardData, grid_pos: Vector2i) -> void:
	card_data = card
	grid_position = grid_pos
	name = "Room_%d_%d" % [grid_pos.x, grid_pos.y]
	position = MapManager.grid_to_world(grid_pos)
	_room_visual = card.room_scene.instantiate()
	add_child(_room_visual)
	_enemies_container = Node2D.new()
	_enemies_container.name = "Enemies"
	add_child(_enemies_container)
	_spawn_walls()
	_spawn_doors()
	EventBus.room_placed.connect(_on_any_room_placed)
	EventBus.room_entered.connect(_on_room_entered)
	EventBus.enemy_died.connect(_on_enemy_died)
	EventBus.door_exited.connect(_on_door_exited)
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
	if card_data.doors & MapManager.DIR_N:
		_add_wall(body, 0, 0, half_x - gap_half, t)
		_add_wall(body, half_x + gap_half, 0, half_x - gap_half, t)
	else:
		_add_wall(body, 0, 0, sz.x, t)
	if card_data.doors & MapManager.DIR_S:
		_add_wall(body, 0, sz.y - t, half_x - gap_half, t)
		_add_wall(body, half_x + gap_half, sz.y - t, half_x - gap_half, t)
	else:
		_add_wall(body, 0, sz.y - t, sz.x, t)
	if card_data.doors & MapManager.DIR_W:
		_add_wall(body, 0, 0, t, half_y - gap_half)
		_add_wall(body, 0, half_y + gap_half, t, half_y - gap_half)
	else:
		_add_wall(body, 0, 0, t, sz.y)
	if card_data.doors & MapManager.DIR_E:
		_add_wall(body, sz.x - t, 0, t, half_y - gap_half)
		_add_wall(body, sz.x - t, half_y + gap_half, t, half_y - gap_half)
	else:
		_add_wall(body, sz.x - t, 0, t, sz.y)


func _add_wall(parent: StaticBody2D, x: float, y: float, w: float, h: float) -> void:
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


## Спавнит врагов из card_data.enemy_scenes в случайных точках комнаты.
func _spawn_enemies() -> void:
	if is_spawned:
		return
	is_spawned = true
	_update_door_blockers()
	
	if card_data.enemy_scenes.is_empty():
		mark_cleared()
		return
	var sz: Vector2 = MapManager.ROOM_SIZE
	for scene in card_data.enemy_scenes:
		if scene == null:
			continue
		var enemy: Node2D = scene.instantiate()
		_enemies_container.add_child(enemy)
		var pos := Vector2(
			randf_range(SPAWN_MARGIN, sz.x - SPAWN_MARGIN),
			randf_range(SPAWN_MARGIN, sz.y - SPAWN_MARGIN)
		)
		enemy.position = pos


func _on_room_entered(room) -> void:
	if room != self:
		return
	if is_spawned or _pending_activation:
		return
	# Игрок только что пересёк границу, но ещё может быть в двери.
	# Ждём, пока выйдет из зоны двери — тогда спавним врагов.
	_pending_activation = true


## Ловит выход игрока из двери. Если это была последняя дверь,
## в которой стоял игрок — активирует комнату.
func _on_door_exited(_door) -> void:
	if not _pending_activation or is_spawned:
		return
	# Ждём один физический кадр, чтобы все двери успели эмитнуть body_exited.
	await get_tree().physics_frame
	if not is_instance_valid(self):
		return
	if _is_player_in_any_door():
		return
	_pending_activation = false
	_spawn_enemies()
	_update_door_blockers()


## true, если игрок стоит хотя бы в одной дверной зоне.
func _is_player_in_any_door() -> bool:
	for node in get_tree().get_nodes_in_group("doors"):
		if node is Door and node.is_player_inside:
			return true
	return false


func _on_enemy_died(_enemy) -> void:
	# Если умер враг не из нашей комнаты — не наша забота.
	# Простая проверка: считаем оставшихся в своём контейнере.
	call_deferred("_check_all_dead")


func _check_all_dead() -> void:
	if is_cleared:
		return
	if not is_spawned:
		return
	for child in _enemies_container.get_children():
		if child is Enemy and not child.is_dead:
			return
	mark_cleared()


func mark_cleared() -> void:
	if is_cleared:
		return
	is_cleared = true
	EventBus.room_cleared.emit(self)
	_update_door_blockers()
	print("RoomInstance %s cleared" % name)


## Пересчитывает блокировки дверей.
## Дверь блокируется, если:
##   - за ней нет соседней комнаты;
##   - комната уже активирована (is_spawned) и не зачищена.
func _update_door_blockers() -> void:
	for bit: int in [MapManager.DIR_N, MapManager.DIR_E, MapManager.DIR_S, MapManager.DIR_W]:
		if (card_data.doors & bit) == 0:
			continue
		var offset: Vector2i = MapManager.DIRECTIONS[bit]
		var neighbor_cell: Vector2i = grid_position + offset
		var has_neighbor: bool = MapManager.get_room_at(neighbor_cell) != null
		var locked_by_combat: bool = is_spawned and not is_cleared
		var should_block: bool = (not has_neighbor) or locked_by_combat
		if should_block and not _door_blockers.has(bit):
			_door_blockers[bit] = _create_door_blocker(bit)
		elif not should_block and _door_blockers.has(bit):
			_door_blockers[bit].queue_free()
			_door_blockers.erase(bit)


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


func _on_any_room_placed(_card: RoomCardData, _cell: Vector2i) -> void:
	_update_door_blockers()


func get_world_position() -> Vector2:
	return global_position


func get_world_center() -> Vector2:
	return global_position + MapManager.ROOM_SIZE * 0.5
