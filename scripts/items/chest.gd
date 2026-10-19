extends Area2D
class_name Chest

@export var item_pool: Array[ItemData] = []

@onready var visual: ColorRect = $Visual
@onready var prompt: Label = $Prompt

var _player_inside: bool = false
var _opened: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	prompt.visible = false


func _process(_delta: float) -> void:
	if not _player_inside or _opened:
		return
	if Input.is_action_just_pressed("interact"):
		_open()


func _on_body_entered(body: Node2D) -> void:
	if body is Player and not _opened:
		_player_inside = true
		prompt.visible = true


func _on_body_exited(body: Node2D) -> void:
	if body is Player:
		_player_inside = false
		prompt.visible = false


func _open() -> void:
	if _opened:
		return
	_opened = true
	prompt.visible = false
	visual.color = Color(0.5, 0.5, 0.5) # Сундук стал серым (открыт)
	
	if item_pool.is_empty():
		print("Chest: item_pool is empty.")
		return
	
	var pickup_scene: PackedScene = load("res://scenes/items/ItemPickup.tscn")
	if pickup_scene == null:
		return
		
	var item: ItemData = item_pool.pick_random()
	var pickup: ItemPickup = pickup_scene.instantiate()
	pickup.item_data = item
	pickup.pickup_delay = 1
	get_parent().add_child(pickup)
	pickup.global_position = global_position
