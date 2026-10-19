extends Resource
class_name ItemData

@export var id: String = ""
@export var display_name: String = ""
@export var icon: Texture2D

@export_group("Stat Bonuses")
@export var bonus_max_hp: int = 0
@export var bonus_damage: int = 0
@export var bonus_speed: float = 0.0
@export var heal_amount: int = 0
