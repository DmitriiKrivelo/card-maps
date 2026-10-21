extends Control

@onready var ink_bar: ProgressBar = $InkBar

func _ready() -> void:
	visible = false
	EventBus.ink_changed.connect(_on_ink_changed)

func _on_ink_changed(current: float, max_ink: float) -> void:
	if not visible:
		visible = true # Показываем полоску при первом обновлении
		
	ink_bar.max_value = max_ink
	ink_bar.value = current
