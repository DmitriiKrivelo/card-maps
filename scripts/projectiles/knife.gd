extends Area2D
class_name Knife

enum State { FLYING, STUCK, RETURNING }
var state: int = State.FLYING
var direction: Vector2 = Vector2.RIGHT
var throw_damage: int = 10
var recall_damage: int = 20
var max_distance: float = 500.0
var speed: float = 800.0
var start_pos: Vector2
var hit_enemies: Array = []

func setup(dir: Vector2, t_dmg: int, r_dmg: int, max_dist: float) -> void:
	direction = dir.normalized()
	throw_damage = t_dmg
	recall_damage = r_dmg
	max_distance = max_dist
	start_pos = global_position
	rotation = direction.angle()
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	if state == State.FLYING:
		position += direction * speed * delta
		if global_position.distance_to(start_pos) >= max_distance:
			state = State.STUCK
			# Останавливаем вращение, чтобы нож лежал ровно
			rotation = 0 
	elif state == State.RETURNING:
		var player = get_tree().get_first_node_in_group("player")
		if player:
			direction = (player.global_position - global_position).normalized()
			rotation = direction.angle()
			position += direction * (speed * 1.5) * delta
			if global_position.distance_to(player.global_position) < 30.0:
				queue_free()

func _on_body_entered(body: Node) -> void:
	if body is Enemy:
		if body in hit_enemies:
			return
		if state == State.FLYING:
			body.take_damage(throw_damage)
			hit_enemies.append(body)
		elif state == State.RETURNING:
			body.take_damage(recall_damage)
			hit_enemies.append(body)
	elif body is StaticBody2D:
		# Если нож летит и врезается в стену — он застревает
		if state == State.FLYING:
			state = State.STUCK
			rotation = 0

func recall() -> void:
	if state == State.STUCK:
		state = State.RETURNING
		hit_enemies.clear()
		collision_mask = 4 # Оставляем только слой врагов (4), игнорируем стены (1)
