extends Node2D
class_name DrawingController

## Контроллер рисования для персонажа «Художник».
## Вешается на игрока (или его ребёнком) и отвечает за ввод, линии и распознавание фигур.

var is_drawing: bool = false
var points: PackedVector2Array = []
var line_2d: Line2D
var player: Player

# Ссылка на сцену щита
var shield_scene: PackedScene = preload("res://scenes/player/Shield.tscn")

func _ready() -> void:
	player = get_parent() as Player
	line_2d = Line2D.new()
	line_2d.width = 4.0
	line_2d.default_color = Color(0.2, 0.8, 1.0, 0.8) # Голубые чернила
	line_2d.z_index = 100
	line_2d.top_level = true # Рисуем в мировых координатах
	add_child(line_2d)

func _process(_delta: float) -> void:
	if player == null or GameState.selected_character == null: return
	if GameState.selected_character.attack_type != "painter": return
	
	# Если игрок сейчас тянет карту или кликает по UI — не начинаем рисовать
	if get_viewport().gui_is_dragging():
		if is_drawing:
			_cancel_drawing()
		return
	
	if Input.is_action_just_pressed("attack") and player.current_ink >= 10.0:
		_start_drawing()
	elif Input.is_action_pressed("attack") and is_drawing:
		_continue_drawing()
	elif Input.is_action_just_released("attack") and is_drawing:
		_finish_drawing()

func _start_drawing() -> void:
	is_drawing = true
	points.clear()
	line_2d.clear_points()
	Engine.time_scale = 0.2 # Замедляем время в 5 раз
	points.append(get_global_mouse_position())
	line_2d.add_point(points[0])

func _continue_drawing() -> void:
	var mouse_pos := get_global_mouse_position()
	if points.size() > 0:
		var dist = points[-1].distance_to(mouse_pos)
		var cost = dist * 0.1 # 1 единица чернил на 10 пикселей
		if player.current_ink >= cost:
			player.current_ink -= cost
			points.append(mouse_pos)
			line_2d.add_point(mouse_pos)
		else:
			_finish_drawing()

func _finish_drawing() -> void:
	is_drawing = false
	Engine.time_scale = 1.0 # Возвращаем время
	if points.size() < 5: 
		_clear_drawing()
		return
		
	_recognize_shape()

func _cancel_drawing() -> void:
	is_drawing = false
	Engine.time_scale = 1.0
	_clear_drawing()

func _recognize_shape() -> void:
	var total_length: float = 0.0
	for i in range(points.size() - 1):
		total_length += points[i].distance_to(points[i+1])
		
	var start_to_end: float = points[0].distance_to(points[-1])
	
	# Проверка на Прямую линию (длина большая, начало и конец далеко)
	if total_length > 150.0 and start_to_end > total_length * 0.8:
		_cast_line()
	# Проверка на Круг (начало и конец близко друг к другу)
	# Снижаем требование к длине (было 200, станет 150)
	# и увеличиваем радиус замыкания (было 100, станет 150).
	elif total_length > 150.0 and start_to_end < 150.0:
		_cast_circle()
	else:
		print("Drawing: unrecognized shape")
		
	_clear_drawing()

func _clear_drawing() -> void:
	line_2d.clear_points()
	points.clear()

func _cast_line() -> void:
	print("Cast: Line!")
	# Создаем временную область урона вдоль линии
	# В упрощенном виде: наносим урон всем врагам, которые близко к линии
	var enemies = get_tree().get_nodes_in_group("enemies")
	for enemy in enemies:
		for i in range(points.size() - 1):
			var dist = _distance_to_segment(enemy.global_position, points[i], points[i+1])
			if dist < 40.0:
				enemy.take_damage(GameState.selected_character.line_damage)
				break # Бьем врага только один раз

func _cast_circle() -> void:
	print("Cast: Circle!")
	# Создаем щит вокруг игрока
	var shield = shield_scene.instantiate()
	get_tree().current_scene.add_child(shield)
	shield.global_position = player.global_position

# Математика: расстояние от точки до отрезка
func _distance_to_segment(p, a, b) -> float:
	var ab = b - a
	if ab.length_squared() < 0.0001:
		return p.distance_to(a)
	var ap = p - a
	var t = ap.dot(ab) / ab.length_squared()
	t = clamp(t, 0.0, 1.0)
	var projection = a + t * ab
	return p.distance_to(projection)
