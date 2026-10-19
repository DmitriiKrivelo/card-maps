extends Node2D

## Максимальное расстояние от курсора до двери, при котором drop срабатывает.
const DROP_MAX_DISTANCE: float = 200.0

@onready var map_node: Node2D = $Map
@onready var player: Player = $Player
@onready var camera: Camera2D = $Camera2D

@export var starting_card: RoomCardData
@export var type_combat: RoomTypeData
@export var type_treasure: RoomTypeData
@export var type_boss: RoomTypeData
@export var item_pool: Array[ItemData] = []
@export var small_heart_item: ItemData # Лечение на 2
@export var big_heart_item: ItemData   # Лечение на 4

var _teleport_cooldown: float = 0.0


func _ready() -> void:
	MapManager.setup(map_node)
	EventBus.card_dropped.connect(_on_card_dropped)
	EventBus.room_cleared.connect(_on_room_cleared)
	EventBus.boss_defeated.connect(_on_boss_defeated)
	EventBus.room_entered.connect(_on_room_entered_camera)
	EventBus.door_entered.connect(_on_door_entered)

	if starting_card == null:
		push_error("Main: starting_card not set.")
		return
	var room: RoomInstance = MapManager.start_run(starting_card)
	if room == null:
		push_error("Main: start_run failed.")
		return
	player.global_position = room.get_world_center()
	# Камера сразу в центр стартовой комнаты.
	camera.global_position = room.get_world_center()

	#Сборка колоды по типам комнат
	var pool: Array[RoomTypeData] = []
	for i in 5:
		if type_combat != null: pool.append(type_combat)
	for i in 2:
		if type_treasure != null: pool.append(type_treasure)
	if type_boss != null: pool.append(type_boss)
	DeckManager.start_run(pool)


func _process(delta: float) -> void:
	if _teleport_cooldown > 0.0:
		_teleport_cooldown -= delta


## Обработка drag&drop карты на дверь.
func _on_card_dropped(card: RoomCardData, world_pos: Vector2) -> void:
	var door: Door = _find_nearest_door(world_pos, DROP_MAX_DISTANCE)
	if door == null:
		print("Main: dropped %s but no door nearby" % card.id)
		return
	var room: RoomInstance = door.owner_room as RoomInstance
	if room == null:
		push_error("Main: door has no owner_room.")
		return
	var placed: RoomInstance = MapManager.try_place_at_door(card, room, door.direction_bit)
	if placed == null:
		print("Main: cannot place %s at door bit %d" % [card.id, door.direction_bit])
		return
	print("Main: placed %s at %s" % [card.id, str(placed.grid_position)])
	DeckManager.play_card(card)


## Награда за зачистку комнаты: одна карта в руку.
## Не срабатывает для комнат без врагов.
func _on_room_cleared(room: RoomInstance) -> void:
	if room.card_data.enemy_scenes.is_empty():
		return
	DeckManager.draw(1)
	print("Main: room %s cleared, drew 1 card" % room.name)
	# Спавним малое сердечко (2 HP)
	_spawn_heal_pickup(small_heart_item, room.get_world_center())


## Награда за босса — 3 карты.
func _on_boss_defeated() -> void:
	DeckManager.draw(3)
	print("Main: boss defeated, drew 3 cards")
	_drop_boss_item()
	# Спавним большое сердечко (4 HP)
	var current_room := MapManager.current_room
	if current_room != null:
		_spawn_heal_pickup(big_heart_item, current_room.get_world_center() + Vector2(50, 0))


func _spawn_heal_pickup(item: ItemData, pos: Vector2) -> void:
	if item == null:
		return
	var pickup_scene: PackedScene = load("res://scenes/items/ItemPickup.tscn")
	if pickup_scene != null:
		var pickup: ItemPickup = pickup_scene.instantiate()
		pickup.item_data = item
		map_node.add_child(pickup)
		pickup.global_position = pos


func _drop_boss_item() -> void:
	if item_pool.is_empty():
		return
	var room := MapManager.current_room
	if room == null:
		return
	var pickup_scene: PackedScene = load("res://scenes/items/ItemPickup.tscn")
	var item: ItemData = item_pool.pick_random()
	var pickup: ItemPickup = pickup_scene.instantiate()
	pickup.item_data = item
	room.add_child(pickup)
	pickup.global_position = room.get_world_center()


## Ищет ближайшую дверь к мировой позиции в пределах max_dist.
func _find_nearest_door(world_pos: Vector2, max_dist: float) -> Door:
	var nearest: Door = null
	var min_d: float = max_dist
	for node in get_tree().get_nodes_in_group("doors"):
		if not node is Door:
			continue
		var d: float = node.global_position.distance_to(world_pos)
		if d < min_d:
			min_d = d
			nearest = node
	return nearest


## Камера плавно переезжает в центр новой комнаты.
func _on_room_entered_camera(room: RoomInstance) -> void:
	if room == null:
		return
	var target: Vector2 = room.get_world_center()
	var tween := create_tween()
	tween.tween_property(camera, "global_position", target, 0.25).set_trans(Tween.TRANS_SINE)


## Телепортирует игрока в соседнюю комнату при входе в дверь.
func _on_door_entered(door: Door) -> void:
	if _teleport_cooldown > 0.0:
		return
	var from_room: RoomInstance = door.owner_room as RoomInstance
	if from_room == null:
		return
		
	# Если комната активирована (бой начался) и ещё не зачищена — двери заперты.
	if from_room.is_spawned and not from_room.is_cleared:
		return
	
	var offset: Vector2i = MapManager.DIRECTIONS[door.direction_bit]
	var neighbor_cell: Vector2i = from_room.grid_position + offset
	var neighbor: RoomInstance = MapManager.get_room_at(neighbor_cell)
	if neighbor == null:
		return # Нет комнаты — проход заблокирован
	
	# Ищем противоположную дверь в соседней комнате
	var opposite_bit = MapManager.OPPOSITE[door.direction_bit]
	var target_door: Door = null
	for child in neighbor.get_node("Doors").get_children():
		if child is Door and child.direction_bit == opposite_bit:
			target_door = child
			break
			
	if target_door == null:
		push_error("Main: couldn't find opposite door in neighbor.")
		return
		
	# Выталкиваем игрока на 100 пикселей внутрь новой комнаты,
	# чтобы он не застрял в триггере противоположной двери.
	var inward_dir: Vector2 = Vector2(offset)
	var target_pos: Vector2 = target_door.global_position + inward_dir * 50.0
	
	player.global_position = target_pos
	_teleport_cooldown = 0.5
