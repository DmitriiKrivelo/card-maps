extends Resource
class_name CharacterData

@export var id: String = ""
@export var display_name: String = ""
@export var icon: Texture2D
@export var start_hp: int = 6
@export var start_damage: int = 25
@export var start_speed: float = 300.0

@export var attack_type: String = "melee" # "melee" или "knife"
@export var knife_throw_damage: int = 10
@export var knife_recall_damage: int = 20
@export var knife_range: float = 500.0
