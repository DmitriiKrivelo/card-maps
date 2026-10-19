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


func _ready() -> void:
	add_to_group("player")
	current_hp = max_hp
	current_cell = MapManager.world_to_grid(global_position)
	# Дать HP примениться до первого отображения в UI.
	call_deferred("_emit_health")


func _physics_process(delta: float) -> void:
	if _attack_timer > 0.0:
		_attack_timer -= delta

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


func _try_attack() -> void:
	if _attack_timer > 0.0:
		return
	_attack_timer = attack_cooldown
	_attack_facing = _facing
	_do_attack()
	EventBus.player_attacked.emit(global_position, _attack_facing)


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
	#Простой визуал атаки - дуга в направлении курсора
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
		
	# Если это лечебный предмет (сердечко)
	if item.heal_amount > 0:
		heal(item.heal_amount)
		return # Не добавляем в постоянный инвентарь
		
	# Обычные предметы (бонусы)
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
	
	# Применяем бонусы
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
