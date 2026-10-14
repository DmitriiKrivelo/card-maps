extends Control
class_name BossHealthUI

var fill: Control = null
var name_label: Label = null

var _boss: Enemy = null
var _full_width: float = 0.0


func _ready() -> void:
	visible = false
	fill = _find_node_by_name("Fill") as Control
	name_label = _find_node_by_name("NameLabel") as Label
	if fill == null:
		push_error("BossHealthUI: node 'Fill' not found under this Control.")
		return
	if name_label == null:
		push_warning("BossHealthUI: node 'NameLabel' not found.")
	await get_tree().process_frame
	if fill == null:
		return
	_full_width = fill.size.x
	EventBus.boss_spawned.connect(_on_boss_spawned)
	EventBus.boss_defeated.connect(_on_boss_defeated)


func _process(_delta: float) -> void:
	if _boss == null or not is_instance_valid(_boss):
		return
	if fill == null:
		return
	var hp: int = max(0, _boss.current_hp)
	var max_hp: int = _boss.max_hp
	var ratio: float = float(hp) / float(max(1, max_hp))
	fill.size.x = _full_width * ratio


func _on_boss_spawned(boss) -> void:
	_boss = boss
	if name_label != null:
		name_label.text = "АДСКИЙ ДРОЧИЛА"
	visible = true


func _on_boss_defeated() -> void:
	_boss = null
	visible = false


## Ищет ноду по имени на любой глубине поддерева.
func _find_node_by_name(n: String) -> Node:
	if name == n:
		return self
	for child in get_children():
		var found: Node = _recursive_find(child, n)
		if found != null:
			return found
	return null


func _recursive_find(node: Node, n: String) -> Node:
	if node.name == n:
		return node
	for child in node.get_children():
		var found: Node = _recursive_find(child, n)
		if found != null:
			return found
	return null
