extends HBoxContainer
class_name HandUI

const CARD_UI_SCENE: PackedScene = preload("res://scenes/ui/CardUI.tscn")

@export var separation: int = 12


func _ready() -> void:
	add_theme_constant_override("separation", separation)
	EventBus.hand_changed.connect(_on_hand_changed)
	_rebuild()


func _rebuild() -> void:
	for child in get_children():
		child.free()
	for card: RoomCardData in DeckManager.hand:
		var ui: CardUI = CARD_UI_SCENE.instantiate()
		add_child(ui)
		ui.setup(card)


func _on_hand_changed() -> void:
	_rebuild()
