extends HBoxContainer
class_name HandUI

## Отображает руку карт игрока. Обновляется по EventBus.hand_changed.

const CARD_UI_SCENE: PackedScene = preload("res://scenes/ui/CardUI.tscn")

## Отступ между картами.
@export var separation: int = 12


func _ready() -> void:
	print("HandUI: _ready, DeckManager.hand=%d" % DeckManager.hand.size())
	add_theme_constant_override("separation", separation)
	EventBus.hand_changed.connect(_on_hand_changed)
	_rebuild()


## Пересобирает UI по текущей руке DeckManager.
func _rebuild() -> void:
	print("HandUI: _rebuild, cards=%d" % DeckManager.hand.size())
	for child in get_children():
		child.free()
	for card: RoomCardData in DeckManager.hand:
		var ui: CardUI = CARD_UI_SCENE.instantiate()
		add_child(ui)
		ui.setup(card)


func _on_hand_changed() -> void:
	_rebuild()
