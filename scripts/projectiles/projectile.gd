extends Area2D
class_name Projectile

@export var speed: float = 400.0
@export var damage: int = 8
@export var lifetime: float = 3.0

var direction: Vector2 = Vector2.RIGHT
var _time_alive: float = 0.0


func _ready() -> void:
	body_entered.connect(_on_body_entered)


## Устанавливает направление полёта. Вызывается стрелком.
func setup(dir: Vector2) -> void:
	direction = dir.normalized()


func _physics_process(delta: float) -> void:
	position += direction * speed * delta
	_time_alive += delta
	if _time_alive >= lifetime:
		queue_free()


func _on_body_entered(body: Node) -> void:
	if body is Player:
		if body.has_method("take_damage"):
			body.take_damage(damage)
		queue_free()
	elif body is StaticBody2D:
		# Столкнулся со стеной — исчезает.
		queue_free()
