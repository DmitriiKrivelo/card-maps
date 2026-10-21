extends Resource
class_name CharacterData

@export var id: String = ""
@export var display_name: String = ""
@export var icon: Texture2D
@export var start_hp: int = 6
@export var start_damage: int = 25
@export var start_speed: float = 300.0

@export var attack_type: String = "melee" # "melee", "knife" или "painter"
@export var knife_throw_damage: int = 10
@export var knife_recall_damage: int = 20
@export var knife_range: float = 500.0

@export_group("Painter")
@export var max_ink: float = 100.0
@export var ink_cost_line: float = 20.0
@export var ink_cost_circle: float = 40.0
@export var line_damage: int = 30
