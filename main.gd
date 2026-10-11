extends Node2D

@onready var map_node: Node2D = $Map
@onready var player: Player = $Player

@export var starting_card: RoomCardData


func _ready() -> void:
	MapManager.setup(map_node)
	if starting_card == null:
		push_error("Main: starting_card not set in inspector.")
		return
	var room: RoomInstance = MapManager.start_run(starting_card)
	if room == null:
		push_error("Main: start_run failed.")
		return
	# Ставим игрока в центр стартовой комнаты.
	player.global_position = room.get_world_center()
	EventBus.room_entered.connect(func(room: RoomInstance) -> void:
		print("Entered room at %s" % room.grid_position)
	)
