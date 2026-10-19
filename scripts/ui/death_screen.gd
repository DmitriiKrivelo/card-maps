extends CanvasLayer
class_name DeathScreen

@onready var button: Button = $ColorRect/CenterContainer/MenuContainer/Button


func _ready() -> void:
	visible = false
	button.pressed.connect(_on_restart_pressed)
	EventBus.player_died.connect(_on_player_died)


func _on_player_died() -> void:
	visible = true
	# Небольшая задержка, чтобы игрок увидел момент смерти.
	await get_tree().create_timer(0.6).timeout
	# Пауза игры.
	get_tree().paused = true
	# Чтобы пауза не влияла на кнопку.
	process_mode = Node.PROCESS_MODE_ALWAYS


func _on_restart_pressed() -> void:
	get_tree().paused = false
	# Очищаем забег.
	DeckManager.reset()
	# Перезагружаем сцену — Autoload'ы сохранятся, но MapManager.clear() внутри start_run.
	get_tree().reload_current_scene()
