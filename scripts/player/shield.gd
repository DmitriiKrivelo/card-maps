extends Area2D

var _is_broken: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)
	
	# Щит исчезает через 3 секунды
	await get_tree().create_timer(3.0).timeout
	if is_instance_valid(self):
		queue_free()

func _on_body_entered(body: Node) -> void:
	if _is_broken: return
	
	# Если враг врезается в щит
	if body is Enemy:
		if body.has_method("take_damage"):
			body.take_damage(15)
		_break_shield()
	# Если щит врезается в стену
	elif body is StaticBody2D:
		_break_shield()

func _on_area_entered(area: Area2D) -> void:
	if _is_broken: return
	
	# Если в щит попал снаряд (Projectile)
	if area is Projectile:
		area.queue_free() # Уничтожаем снаряд
		_break_shield()

func _break_shield() -> void:
	_is_broken = true
	print("Shield broken!")
	queue_free()

func _draw() -> void:
	draw_circle(Vector2.ZERO, 60.0, Color(0.2, 0.8, 1.0, 0.4))
	draw_arc(Vector2.ZERO, 60.0, 0, TAU, 32, Color(0.2, 0.8, 1.0, 0.9), 2.0)
