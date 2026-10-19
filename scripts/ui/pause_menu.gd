extends CanvasLayer

@onready var resume_btn: Button = find_child("ResumeButton", true, false)
@onready var restart_btn: Button = find_child("RestartButton", true, false)
@onready var menu_btn: Button = find_child("MenuButton", true, false)


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	# Безопасное подключение сигналов
	if resume_btn != null:
		resume_btn.pressed.connect(_on_resume)
	if restart_btn != null:
		restart_btn.pressed.connect(_on_restart)
	if menu_btn != null:
		menu_btn.pressed.connect(_on_menu)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if get_tree().paused and not visible:
			return
		_toggle_pause()


func _toggle_pause() -> void:
	visible = not visible
	get_tree().paused = visible
	if visible and resume_btn != null:
		resume_btn.grab_focus()


func _on_resume() -> void:
	_toggle_pause()


func _on_restart() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func _on_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/ui/MainMenu.tscn")
