extends Node2D
class_name RoomInstance

## Размер одной комнаты в пикселях (квадрат).
const SIZE: int = 512

## Данные карты, из которой создана эта комната.
var card_data: RoomCardData

## Позиция на сетке карты забега.
var grid_position: Vector2i

## Зачищена ли комната.
var is_cleared: bool = false

## Внутренняя ссылка на инстанс визуальной сцены комнаты.
var _room_visual: Node2D


## Инициализация. Вызывается MapManager-ом сразу после создания ноды.
## card должен быть валидным (room_scene != null) — проверка лежит на MapManager.
func setup(card: RoomCardData, grid_pos: Vector2i) -> void:
	card_data = card
	grid_position = grid_pos
	name = "Room_%d_%d" % [grid_pos.x, grid_pos.y]
	position = Vector2(grid_pos) * SIZE
	_room_visual = card.room_scene.instantiate()
	add_child(_room_visual)


## Помечает комнату как зачищенную и эмитит сигнал.
## Защищено от повторного вызова.
func mark_cleared() -> void:
	if is_cleared:
		return
	is_cleared = true
	EventBus.room_cleared.emit(self)


## Мировая позиция левого верхнего угла комнаты.
func get_world_position() -> Vector2:
	return global_position


## Мировая позиция центра комнаты. Пригодится для камеры, спавна игрока.
func get_world_center() -> Vector2:
	return global_position + Vector2(SIZE, SIZE) * 0.5
	
