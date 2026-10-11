extends CharacterBody2D
class_name Player

## Скорость движения игрока в пикселях в секунду.
@export var speed: float = 300.0

## Текущая клетка, в которой находится игрок.
var current_cell: Vector2i = Vector2i.ZERO


func _ready() -> void:
	# Инициализируем current_cell по стартовой позиции.
	current_cell = MapManager.world_to_grid(global_position)


func _physics_process(_delta: float) -> void:
	var input_dir := Vector2(
		Input.get_axis("ui_left", "ui_right"),
		Input.get_axis("ui_up", "ui_down")
	)
	if input_dir.length() > 1.0:
		input_dir = input_dir.normalized()
	velocity = input_dir * speed
	move_and_slide()
	_check_cell_change()


## Проверяет, не сменил ли игрок клетку. Если сменил — обновляет MapManager и эмитит сигнал.
func _check_cell_change() -> void:
	var new_cell := MapManager.world_to_grid(global_position)
	if new_cell == current_cell:
		return
	current_cell = new_cell
	var room := MapManager.get_room_at(new_cell)
	if room != null:
		MapManager.current_room = room
		EventBus.room_entered.emit(room)
		
