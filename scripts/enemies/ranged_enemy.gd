extends Enemy
class_name RangedEnemy

const PROJECTILE_SCENE: PackedScene = preload("res://scenes/projectiles/Projectile.tscn")

@export var min_distance: float = 250.0
@export var max_distance: float = 400.0
@export var shoot_cooldown: float = 2.0
@export var projectile_damage: int = 8

var _shoot_timer: float = 0.0


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	if _shoot_timer > 0.0:
		_shoot_timer -= delta
	var target := get_player()
	if target == null:
		velocity = Vector2.ZERO
		move_and_slide()
		return
	var to_target: Vector2 = target.global_position - global_position
	var dist: float = to_target.length()
	var dir: Vector2 = to_target.normalized() if dist > 0.001 else Vector2.RIGHT
	if dist < min_distance:
		velocity = -dir * speed
	elif dist > max_distance:
		velocity = dir * speed
	else:
		velocity = Vector2.ZERO
	move_and_slide()
	if _shoot_timer <= 0.0:
		_shoot(dir)


func _shoot(dir: Vector2) -> void:
	if PROJECTILE_SCENE == null:
		return
	_shoot_timer = shoot_cooldown
	var proj: Projectile = PROJECTILE_SCENE.instantiate()
	get_parent().add_child(proj)
	proj.global_position = global_position
	proj.setup(dir)
	proj.damage = projectile_damage
