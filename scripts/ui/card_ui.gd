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


## Заполняет UI данными карты. Работает даже до добавления в дерево.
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
	if doors & MapManager.DIR_N: parts.append("N")
	if doors & MapManager.DIR_E: parts.append("E")
	if doors & MapManager.DIR_S: parts.append("S")
	if doors & MapManager.DIR_W: parts.append("W")
	return " ".join(parts)
