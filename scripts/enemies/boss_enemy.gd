extends Enemy
class_name BossEnemy

const PROJECTILE_SCENE: PackedScene = preload("res://scenes/projectiles/Projectile.tscn")

enum State { IDLE, WINDUP, DASH, SHOOTING }

## Длительность фаз (сек).
const IDLE_DURATION: float = 1.8
const WINDUP_DURATION: float = 0.5
const DASH_DURATION: float = 0.4
const DASH_SPEED: float = 700.0

## Дистанция, при которой босс выбирает рывок вместо стрельбы.
const DASH_RANGE: float = 250.0

## Урон касания.
@export var contact_damage: int = 15

## Скорость снаряда босса.
@export var projectile_damage: int = 12

## Количество снарядов в веере.
@export var spread_count: int = 5

## Угол веера в градусах.
@export var spread_arc_degrees: float = 60.0

var _state: int = State.IDLE
var _timer: float = 0.0
var _dash_dir: Vector2 = Vector2.RIGHT
var _attack_damage_cooldown: float = 0.0
var _original_color: Color = Color.WHITE

@onready var _rect: ColorRect = $ColorRect


func _ready() -> void:
	super._ready()
	if _rect != null:
		_original_color = _rect.color
	# Босс уведомляет UI о своём появлении.
	call_deferred("_announce")


func _announce() -> void:
	EventBus.boss_spawned.emit(self)


func die() -> void:
	if is_dead:
		return
	is_dead = true
	EventBus.boss_defeated.emit()
	EventBus.enemy_died.emit(self)
	queue_free()


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	if _attack_damage_cooldown > 0.0:
		_attack_damage_cooldown -= delta
	var target := get_player()
	if target == null:
		velocity = Vector2.ZERO
		move_and_slide()
		return
	_timer -= delta
	match _state:
		State.IDLE:
			_process_idle(target, delta)
		State.WINDUP:
			_process_windup()
		State.DASH:
			_process_dash()
		State.SHOOTING:
			_process_shooting(target)
	move_and_slide()
	_check_contact_damage(target)


func _process_idle(target: Node2D, _delta: float) -> void:
	var to_target: Vector2 = target.global_position - global_position
	if to_target.length() > 1.0:
		velocity = to_target.normalized() * speed
	else:
		velocity = Vector2.ZERO
	if _timer <= 0.0:
		_begin_windup(to_target.length())


func _begin_windup(dist_to_player: float) -> void:
	_state = State.WINDUP
	_timer = WINDUP_DURATION
	velocity = Vector2.ZERO
	# Запоминаем, какая атака будет после windup.
	_dash_dir = Vector2.ZERO  # если 0 — значит стрельба
	if dist_to_player < DASH_RANGE:
		var target := get_player()
		if target != null:
			_dash_dir = (target.global_position - global_position).normalized()
	if _rect != null:
		_rect.color = Color(1.0, 0.2, 0.2, 1.0)


func _process_windup() -> void:
	if _timer > 0.0:
		return
	if _rect != null:
		_rect.color = _original_color
	if _dash_dir != Vector2.ZERO:
		_state = State.DASH
		_timer = DASH_DURATION
	else:
		_state = State.SHOOTING
		_fire_spread()
		_state = State.IDLE
		_timer = IDLE_DURATION


func _process_dash() -> void:
	velocity = _dash_dir * DASH_SPEED
	if _timer <= 0.0:
		_state = State.IDLE
		_timer = IDLE_DURATION


func _process_shooting(_target: Node2D) -> void:
	# Метод не используется как отдельная фаза — стрельба мгновенная.
	pass


func _fire_spread() -> void:
	if PROJECTILE_SCENE == null:
		return
	var target := get_player()
	if target == null:
		return
	var to_target: Vector2 = (target.global_position - global_position).normalized()
	var base_angle: float = to_target.angle()
	var half_arc: float = deg_to_rad(spread_arc_degrees * 0.5)
	for i in spread_count:
		var t: float = float(i) / float(spread_count - 1) if spread_count > 1 else 0.5
		var a: float = base_angle - half_arc + 2.0 * half_arc * t
		var dir: Vector2 = Vector2(cos(a), sin(a))
		var proj: Projectile = PROJECTILE_SCENE.instantiate()
		get_parent().add_child(proj)
		proj.global_position = global_position
		proj.setup(dir)
		proj.damage = projectile_damage


func _check_contact_damage(target: Node) -> void:
	if _attack_damage_cooldown > 0.0:
		return
	if global_position.distance_to(target.global_position) > 70.0:
		return
	if target.has_method("take_damage"):
		target.take_damage(contact_damage)
		_attack_damage_cooldown = 1.0
