extends Node2D

## Максимальное расстояние от курсора до двери, при котором drop срабатывает.
const DROP_MAX_DISTANCE: float = 200.0

@onready var map_node: Node2D = $Map
@onready var player: Player = $Player
@onready var camera: Camera2D = $Camera2D

@export var starting_card: RoomCardData
@export var card_all: RoomCardData
@export var card_ns: RoomCardData
@export var card_ew: RoomCardData
@export var card_boss: RoomCardData
@export var card_treasure: RoomCardData
@export var item_pool: Array[ItemData] = []


func _ready() -> void:
	MapManager.setup(map_node)
	EventBus.card_dropped.connect(_on_card_dropped)
	EventBus.room_cleared.connect(_on_room_cleared)
	EventBus.boss_defeated.connect(_on_boss_defeated)
	EventBus.room_entered.connect(_on_room_entered)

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

	# Собираем стартовую колоду: 4× all, 3× ns, 3× ew, 1× boss.
	var pool: Array[RoomCardData] = []
	for i in 4:
		if card_all != null:
			pool.append(card_all)
	for i in 3:
		if card_ns != null:
			pool.append(card_ns)
	for i in 3:
		if card_ew != null:
			pool.append(card_ew)
	if card_boss != null:
		pool.append(card_boss)
	if card_treasure != null:
		pool.append(card_treasure)
	DeckManager.start_run(pool)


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


## Награда за босса — 3 карты.
func _on_boss_defeated() -> void:
	DeckManager.draw(3)
	print("Main: boss defeated, drew 3 cards")
	_drop_boss_item()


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


## Камера следует за текущей комнатой, а не за игроком.
## При переходе — короткий твин на центр новой комнаты.
func _on_room_entered(room: RoomInstance) -> void:
	if room == null:
		return
	var target: Vector2 = room.get_world_center()
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(camera, "global_position", target, 0.35)
