extends CharacterBody2D
class_name Player

@export var speed: float = 300.0
@export var max_hp: int = 10
@export var attack_damage: int = 25
@export var attack_range: float = 90.0
@export var attack_arc_degrees: float = 120.0
@export var attack_cooldown: float = 0.4

var current_hp: int = 100
var inventory: Array[ItemData] = []
var current_cell: Vector2i = Vector2i.ZERO

var _attack_timer: float = 0.0
var _facing: Vector2 = Vector2.RIGHT

## Направление текущего удара — фиксируется при нажатии Space.
var _attack_facing: Vector2 = Vector2.RIGHT

## Брошенные ножи разбойника (до 5 на полу одновременно).
var active_knives: Array[Knife] = []
var _knife_cooldown_timer: float = 0.0

## Чернила художника: тратятся на рисование, регенерируются со временем.
var current_ink: float = 100.0

## Таймер отправки сигнала об изменении чернил (10 раз в секунду).
var _ink_emit_timer: float = 0.0

## Контроллер рисования для персонажа «Художник».
@onready var drawing_controller = preload("res://scripts/actors/drawing_controller.gd").new()


func _ready() -> void:
	add_to_group("player")
	EventBus.room_exited.connect(_on_room_exited)
	
	# Применяем статы выбранного персонажа
	if GameState.selected_character != null:
		max_hp = GameState.selected_character.start_hp
		attack_damage = GameState.selected_character.start_damage
		speed = GameState.selected_character.start_speed
		
	current_hp = max_hp
	current_cell = MapManager.world_to_grid(global_position)
	# Дать HP примениться до первого отображения в UI.
	call_deferred("_emit_health")
	
	# Художник: подключаем контроллер рисования и выдаём запас чернил.
	if GameState.selected_character != null and GameState.selected_character.attack_type == "painter":
		add_child(drawing_controller)
		current_ink = GameState.selected_character.max_ink


func _physics_process(delta: float) -> void:
	if _attack_timer > 0.0:
		_attack_timer -= delta
	if _knife_cooldown_timer > 0.0:
		_knife_cooldown_timer -= delta

	var input_dir := Vector2(
		Input.get_axis("ui_left", "ui_right"),
		Input.get_axis("ui_up", "ui_down")
	)
	if input_dir.length() > 1.0:
		input_dir = input_dir.normalized()
	velocity = input_dir * speed
	move_and_slide()
	_check_cell_change()
	queue_redraw()

	# Направление на курсор — для атаки.
	var mouse_world: Vector2 = get_global_mouse_position()
	var to_mouse: Vector2 = mouse_world - global_position
	if to_mouse.length() > 1.0:
		_facing = to_mouse.normalized()

	if Input.is_action_just_pressed("attack"):
		_try_attack()
	
	# Художник: пассивная регенерация чернил.
	if GameState.selected_character != null and GameState.selected_character.attack_type == "painter":
		current_ink = min(GameState.selected_character.max_ink, current_ink + 15.0 * delta)
		
		_ink_emit_timer -= delta
		if _ink_emit_timer <= 0.0:
			_ink_emit_timer = 0.1
			EventBus.ink_changed.emit(current_ink, GameState.selected_character.max_ink)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("recall"):
		_recall_knives()


func _try_attack() -> void:
	if _attack_timer > 0.0:
		return
	_attack_timer = attack_cooldown
	_attack_facing = _facing
	
	var char_data = GameState.selected_character
	if char_data != null:
		if char_data.attack_type == "painter":
			return # Художник управляется через DrawingController
		elif char_data.attack_type == "knife":
			_throw_knife(char_data)
			return
	_do_attack() # Старая логика ближнего боя
	
	EventBus.player_attacked.emit(global_position, _attack_facing)


func _throw_knife(char_data: CharacterData) -> void:
	if _knife_cooldown_timer > 0.0:
		return
	_knife_cooldown_timer = 0.3
	
	var knife_scene: PackedScene = load("res://scenes/projectiles/Knife.tscn")
	var knife: Knife = knife_scene.instantiate()
	get_parent().add_child(knife)
	knife.global_position = global_position
	knife.setup(_facing, char_data.knife_throw_damage, char_data.knife_recall_damage, char_data.knife_range)
	
	# Добавляем в список и проверяем лимит (макс 5)
	active_knives.append(knife)
	knife.tree_exiting.connect(func(): active_knives.erase(knife))
	
	if active_knives.size() > 5:
		var oldest = active_knives[0]
		active_knives.remove_at(0)
		oldest.queue_free()


func _recall_knives() -> void:
	for knife in active_knives:
		if is_instance_valid(knife):
			knife.recall()


func _on_room_exited(_room) -> void:
	# Удаляем все ножи со старой комнаты, чтобы они не притягивались
	for knife in active_knives:
		if is_instance_valid(knife):
			knife.queue_free()
	active_knives.clear()


## Наносит урон всем врагам в секторе перед игроком.
func _do_attack() -> void:
	var half_arc: float = deg_to_rad(attack_arc_degrees * 0.5)
	for node in get_tree().get_nodes_in_group("enemies"):
		if not node is Node2D:
			continue
		var to_enemy: Vector2 = node.global_position - global_position
		var dist: float = to_enemy.length()
		var enemy_radius: float = 16.0
		if "hit_radius" in node:
			enemy_radius = node.hit_radius
		# Проверяем расстояние до края врага, а не до центра.
		if dist - enemy_radius > attack_range:
			continue
		if dist < 0.001:
			_damage_enemy(node)
			continue
		var angle: float = _attack_facing.angle_to(to_enemy.normalized())
		if abs(angle) <= half_arc:
			_damage_enemy(node)


func _damage_enemy(enemy: Node) -> void:
	if enemy.has_method("take_damage"):
		enemy.take_damage(attack_damage)


## Наносит урон игроку. Вызывают враги и снаряды.
func take_damage(amount: int) -> void:
	if current_hp <= 0:
		return
	current_hp = max(0, current_hp - amount)
	EventBus.player_damaged.emit(amount)
	_emit_health()
	if current_hp == 0:
		EventBus.player_died.emit()


func _emit_health() -> void:
	EventBus.player_health_changed.emit(current_hp, max_hp)


func _check_cell_change() -> void:
	var new_cell := MapManager.world_to_grid(global_position)
	if new_cell == current_cell:
		return
	# Сначала "вышли" из старой комнаты.
	var old_room := MapManager.get_room_at(current_cell)
	if old_room != null:
		EventBus.room_exited.emit(old_room)
	current_cell = new_cell
	# Потом "вошли" в новую.
	var new_room := MapManager.get_room_at(new_cell)
	if new_room != null:
		MapManager.current_room = new_room
		EventBus.room_entered.emit(new_room)


func _draw() -> void:
	# Рисуем дугу только если у выбранного персонажа тип атаки "melee"
	if GameState.selected_character == null or GameState.selected_character.attack_type != "melee":
		return
		
	if _attack_timer > attack_cooldown - 0.12:
		var half_arc: float = deg_to_rad(attack_arc_degrees * 0.5)
		var base_angle: float = _attack_facing.angle()
		var points := PackedVector2Array()
		points.append(Vector2.ZERO)
		var steps: int = 12
		for i in range(steps + 1):
			var a: float = base_angle - half_arc + (2.0 * half_arc) * (float(i) / float(steps))
			points.append(Vector2(cos(a), sin(a)) * attack_range)
		draw_colored_polygon(points, Color(1, 1, 0.4, 0.35))
		queue_redraw()
	elif _attack_timer > 0.0:
		queue_redraw()


## Применяет предмет и добавляет его в инвентарь.
func apply_item(item: ItemData) -> void:
	if item == null:
		return
		
	# Лечебные предметы
	if item.heal_amount > 0:
		heal(item.heal_amount)
		return
		
	# Добавляем предмет в инвентарь (даже если такой уже есть)
	inventory.append(item)
	
	if item.bonus_max_hp != 0:
		max_hp += item.bonus_max_hp
		current_hp += item.bonus_max_hp
		_emit_health()
	if item.bonus_damage != 0:
		attack_damage += item.bonus_damage
	if item.bonus_speed != 0.0:
		speed += item.bonus_speed
		
	EventBus.item_picked_up.emit(item)
	print("Player picked up: %s" % item.display_name)


func heal(amount: int) -> void:
	if current_hp <= 0:
		return
	current_hp = min(max_hp, current_hp + amount)
	_emit_health()
	print("Player healed by %d. HP: %d/%d" % [amount, current_hp, max_hp])
