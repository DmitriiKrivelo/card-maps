extends Control
class_name DropOverlay


## Проверяет, можно ли принять drop. Всегда true — реальная проверка
## идёт в _drop_data (есть ли рядом дверь).
func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	return data is Dictionary and data.has("card")


## Обрабатывает отпускание карты.
func _drop_data(_at_position: Vector2, data: Variant) -> void:
	var card: RoomCardData = data.get("card")
	if card == null:
		return
	# Конвертируем экранную позицию курсора в мировую.
	var screen_pos: Vector2 = get_viewport().get_mouse_position()
	var canvas_xform: Transform2D = get_viewport().get_canvas_transform()
	var world_pos: Vector2 = canvas_xform.affine_inverse() * screen_pos
	EventBus.card_dropped.emit(card, world_pos)
