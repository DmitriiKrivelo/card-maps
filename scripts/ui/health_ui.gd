extends Control
class_name HealthUI

@onready var fill: ColorRect = $Background/Fill
@onready var value_label: Label = $Background/ValueLabel

## Ширина полоски внутри фона (без отступов), кешируется при _ready.
var _full_width: float = 0.0


func _ready() -> void:
	# Ждём один кадр, чтобы контейнеры вычислили размеры.
	await get_tree().process_frame
	_full_width = fill.size.x
	EventBus.player_health_changed.connect(_on_health_changed)


func _on_health_changed(current: int, max_hp: int) -> void:
	value_label.text = "%d / %d" % [current, max_hp]
	var ratio: float = float(current) / float(max(1, max_hp))
	fill.size.x = _full_width * ratio
	# Красный при низком HP, зелёный при высоком.
	if ratio > 0.5:
		fill.color = Color(0.27, 0.82, 0.27)
	elif ratio > 0.25:
		fill.color = Color(0.95, 0.75, 0.2)
	else:
		fill.color = Color(0.9, 0.25, 0.25)
