extends Control
class_name CardUI

const CARD_UI_SCENE: PackedScene = preload("res://scenes/ui/CardUI.tscn")

var card_data: RoomCardData


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	var bg: Panel = $Background
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	($Background/NameLabel as Label).mouse_filter = Control.MOUSE_FILTER_IGNORE
	($Background/DoorsLabel as Label).mouse_filter = Control.MOUSE_FILTER_IGNORE


func setup(card: RoomCardData) -> void:
	card_data = card
	var nl: Label = $Background/NameLabel
	var dl: Label = $Background/DoorsLabel
	if card == null:
		nl.text = "?"
		dl.text = ""
		return
	nl.text = card.display_name if card.display_name != "" else card.id
	dl.text = _doors_to_string(card.doors)
	queue_redraw()


func _get_drag_data(_at_position: Vector2) -> Variant:
	if card_data == null:
		return null
	var preview: CardUI = CARD_UI_SCENE.instantiate()
	preview.setup(card_data)
	preview.modulate = Color(1, 1, 1, 0.75)
	preview.scale = Vector2(0.85, 0.85)
	set_drag_preview(preview)
	return {"card": card_data}


func _doors_to_string(doors: int) -> String:
	var parts: Array[String] = []
	if doors & MapManager.DIR_N: parts.append("↑")
	if doors & MapManager.DIR_E: parts.append("→")
	if doors & MapManager.DIR_S: parts.append("↓")
	if doors & MapManager.DIR_W: parts.append("←")
	return " ".join(parts)


func _draw() -> void:
	if card_data == null:
		return
	var center := Vector2(size.x * 0.5, size.y * 0.65)
	var room_size := Vector2(60, 60)
	var rect := Rect2(center - room_size * 0.5, room_size)
	
	draw_rect(rect, Color(0.15, 0.15, 0.15))
	draw_rect(rect, Color(0.5, 0.5, 0.5), false, 2.0)
	
	var door_w := 16.0
	var door_color := Color.GOLD
	var t := 4.0
	
	if card_data.doors & MapManager.DIR_N:
		draw_rect(Rect2(center.x - door_w * 0.5, rect.position.y - t, door_w, t), door_color)
	if card_data.doors & MapManager.DIR_S:
		draw_rect(Rect2(center.x - door_w * 0.5, rect.end.y, door_w, t), door_color)
	if card_data.doors & MapManager.DIR_W:
		draw_rect(Rect2(rect.position.x - t, center.y - door_w * 0.5, t, door_w), door_color)
	if card_data.doors & MapManager.DIR_E:
		draw_rect(Rect2(rect.end.x, center.y - door_w * 0.5, t, door_w), door_color)
