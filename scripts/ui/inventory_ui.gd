extends Control
class_name InventoryUI

@onready var container: HBoxContainer = $HBoxContainer


func _ready() -> void:
	EventBus.item_picked_up.connect(_on_item_picked_up)


func _on_item_picked_up(item: ItemData) -> void:
	var tex := TextureRect.new()
	tex.custom_minimum_size = Vector2(40, 40)
	tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	if item.icon != null:
		tex.texture = item.icon
	else:
		# Заглушка, если нет иконки.
		var rect := ColorRect.new()
		rect.color = Color.GOLD
		rect.custom_minimum_size = Vector2(40, 40)
		tex.add_child(rect)
		
	container.add_child(tex)
