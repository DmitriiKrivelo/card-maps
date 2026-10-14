extends Enemy
class_name MeleeEnemy

@export var attack_damage: int = 10
@export var attack_cooldown: float = 1.0
@export var contact_range: float = 48.0

var _attack_timer: float = 0.0


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	if _attack_timer > 0.0:
		_attack_timer -= delta
	var target := get_player()
	if target == null:
		velocity = Vector2.ZERO
		move_and_slide()
		return
	var to_target: Vector2 = target.global_position - global_position
	var dist: float = to_target.length()
	if dist > contact_range:
		velocity = to_target.normalized() * speed
	else:
		velocity = Vector2.ZERO
		_try_attack(target)
	move_and_slide()


func _try_attack(target: Node) -> void:
	if _attack_timer > 0.0:
		return
	if not target.has_method("take_damage"):
		return
	_attack_timer = attack_cooldown
	target.take_damage(attack_damage)
