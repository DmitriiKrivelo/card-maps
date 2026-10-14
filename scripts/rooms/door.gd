extends Area2D
class_name Door

## Бит двери: MapManager.DIR_N / DIR_E / DIR_S / DIR_W.
@export var direction_bit: int = 0

## Комната, которой принадлежит дверь. Устанавливается RoomInstance.
var owner_room: Node = null

@onready var visual: ColorRect = $Visual


func _ready() -> void:
	add_to_group("doors")
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	set_highlighted(false)


func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		set_highlighted(true)
		EventBus.door_entered.emit(self)


func _on_body_exited(body: Node2D) -> void:
	if body is Player:
		set_highlighted(false)
		EventBus.door_exited.emit(self)


## Подсветка при приближении игрока.
func set_highlighted(on: bool) -> void:
	if visual == null:
		return
	visual.color = Color(1, 1, 0.4, 0.9) if on else Color(0.5, 0.5, 0.5, 0.6)
