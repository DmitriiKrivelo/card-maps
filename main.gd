extends Node2D

## Корневой скрипт главной сцены.
## Регистрирует контейнер карты в MapManager и запускает забег.

@onready var map_node: Node2D = $Map
@onready var camera: Camera2D = $Camera2D

## Карта стартовой комнаты. Привязывается в инспекторе Main.tscn.
@export var starting_card: RoomCardData


func _ready() -> void:
	MapManager.setup(map_node)
	if starting_card == null:
		push_error("Main: starting_card is not set in the inspector.")
		return
	var room: RoomInstance = MapManager.start_run(starting_card)
	if room != null:
		camera.position = room.get_world_center()
