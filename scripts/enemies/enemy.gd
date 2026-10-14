extends CharacterBody2D
class_name Enemy

@export var max_hp: int = 50
@export var speed: float = 180.0

## Радиус для расчёта попадания атаки игрока.
@export var hit_radius: float = 16.0

var current_hp: int = 0
var is_dead: bool = false


func _ready() -> void:
	add_to_group("enemies")
	current_hp = max_hp


## Наносит урон. Вызывается из Player, снарядов и т.д.
func take_damage(amount: int) -> void:
	if is_dead:
		return
	current_hp -= amount
	_flash_hit()
	if current_hp <= 0:
		die()


## Смерть. Наследники могут переопределить для доп. логики.
func die() -> void:
	if is_dead:
		return
	is_dead = true
	EventBus.enemy_died.emit(self)
	queue_free()


## Короткая вспышка при получении урона.
func _flash_hit() -> void:
	var rect: ColorRect = $ColorRect
	if rect == null:
		return
	var original: Color = rect.color
	rect.color = Color.WHITE
	var tween := create_tween()
	tween.tween_property(rect, "color", original, 0.15)


## Ищет игрока в группе. Возвращает null, если игрока нет.
func get_player() -> Node2D:
	var p = get_tree().get_first_node_in_group("player")
	return p as Node2D
