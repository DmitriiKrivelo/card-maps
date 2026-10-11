extends Control
class_name CardUI

## Отображает одну карту комнаты.

@onready var name_label: Label = $Background/NameLabel
@onready var doors_label: Label = $Background/DoorsLabel

## Данные карты, которую отображает этот UI.
var card_data: RoomCardData


## Заполняет UI данными карты.
func setup(card: RoomCardData) -> void:
	card_data = card
	if card == null:
		name_label.text = "?"
		doors_label.text = ""
		return
	name_label.text = card.display_name if card.display_name != "" else card.id
	doors_label.text = _doors_to_string(card.doors)


## Преобразует битовую маску дверей в строку вида "N E S W".
func _doors_to_string(doors: int) -> String:
	var parts: Array[String] = []
	if doors & MapManager.DIR_N: parts.append("N")
	if doors & MapManager.DIR_E: parts.append("E")
	if doors & MapManager.DIR_S: parts.append("S")
	if doors & MapManager.DIR_W: parts.append("W")
	return " ".join(parts)
