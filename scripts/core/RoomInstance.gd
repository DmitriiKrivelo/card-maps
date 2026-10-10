extends Node2D
class_name RoomInstance

## Данные карты, из которой создана эта комната.
var card_data: RoomCardData

## Позиция на сетке карты забега.
var grid_position: Vector2i

## Зачищена ли комната.
var is_cleared: bool = false

## Внутренняя ссылка на инстанс визуальной сцены комнаты.
var _room_visual: Node2D


## Инициализация. Вызывается MapManager-ом.
func setup(card: RoomCardData, grid_pos: Vector2i) -> void:
	card_data = card
	grid_position = grid_pos
	name = "Room_%d_%d" % [grid_pos.x, grid_pos.y]
	position = Vector2(grid_pos) * MapManager.ROOM_SIZE
	_room_visual = card.room_scene.instantiate()
	add_child(_room_visual)


## Помечает комнату зачищенной и эмитит сигнал. Защищено от повторного вызова.
func mark_cleared() -> void:
	if is_cleared:
		return
	is_cleared = true
	EventBus.room_cleared.emit(self)


func get_world_position() -> Vector2:
	return global_position


func get_world_center() -> Vector2:
	return global_position + MapManager.ROOM_SIZE * 0.5
