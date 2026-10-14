extends Node2D

## Максимальное расстояние от курсора до двери, при котором drop срабатывает.
const DROP_MAX_DISTANCE: float = 200.0


@onready var map_node: Node2D = $Map
@onready var player: Player = $Player

@export var starting_card: RoomCardData
@export var card_all: RoomCardData
@export var card_ns: RoomCardData
@export var card_ew: RoomCardData


func _ready() -> void:
	MapManager.setup(map_node)
	EventBus.card_dropped.connect(_on_card_dropped)
	if starting_card == null:
		push_error("Main: starting_card not set.")
		return
	var room: RoomInstance = MapManager.start_run(starting_card)
	if room == null:
		push_error("Main: start_run failed.")
		return
	player.global_position = room.get_world_center()
	var pool: Array[RoomCardData] = []
	for i in 4:
		pool.append(card_all)
	for i in 3:
		pool.append(card_ns)
	for i in 3:
		pool.append(card_ew)
	DeckManager.start_run(pool)
	_spawn_test_enemy()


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


## Временный спавн одного Melee-врага справа от стартовой комнаты.
func _spawn_test_enemy() -> void:
	var scene: PackedScene = load("res://scenes/enemies/MeleeEnemy.tscn")
	if scene == null:
		push_error("Main: MeleeEnemy.tscn not found.")
		return
	var enemy: Enemy = scene.instantiate()
	map_node.add_child(enemy)
	var start_room: RoomInstance = MapManager.starting_room
	if start_room == null:
		return
	var spawn_pos: Vector2 = start_room.get_world_center() + Vector2(200, 0)
	enemy.global_position = spawn_pos
