extends Area2D
class_name ItemPickup

@export var item_data: ItemData

var _collected: bool = false
var _visual: Node2D


func _ready() -> void:
	_setup_visual()
	body_entered.connect(_on_body_entered)


func _setup_visual() -> void:
	_visual = Node2D.new()
	add_child(_visual)
	
	if item_data != null and item_data.icon != null:
		var sprite := Sprite2D.new()
		sprite.texture = item_data.icon
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite.scale = Vector2(1.2, 1.2)
		_visual.add_child(sprite)
	else:
		# Если иконки нет — рисуем жёлтый квадрат.
		var rect := ColorRect.new()
		rect.size = Vector2(24, 24)
		rect.position = Vector2(-12, -12)
		rect.color = Color.GOLD
		_visual.add_child(rect)
	
	# Парение применяем к _visual, а не к самому Area2D.
	var base_y: float = _visual.position.y
	var tween := create_tween().set_loops()
	tween.tween_property(_visual, "position:y", base_y - 6, 0.8).set_trans(Tween.TRANS_SINE)
	tween.tween_property(_visual, "position:y", base_y, 0.8).set_trans(Tween.TRANS_SINE)


func _on_body_entered(body: Node2D) -> void:
	if _collected:
		return
	if body is Player:
		_collected = true
		body.apply_item(item_data)
		queue_free()
