extends Control

## Сюда в инспекторе добавь тестовых персонажей
@export var characters: Array[CharacterData] = []

func _ready() -> void:
	$BackButton.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/ui/MainMenu.tscn"))
	
	for char in characters:
		var btn := Button.new()
		btn.text = char.display_name
		btn.custom_minimum_size = Vector2(200, 300)
		# Если есть иконка
		if char.icon != null:
			btn.icon = char.icon
			btn.expand_icon = true
		btn.pressed.connect(_on_char_selected.bind(char))
		$CharContainer.add_child(btn)

func _on_char_selected(char: CharacterData) -> void:
	GameState.selected_character = char
	get_tree().change_scene_to_file("res://Main.tscn")
