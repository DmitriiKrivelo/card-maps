extends Node2D

@onready var map_node: Node2D = $Map
@onready var player: Player = $Player

@export var starting_card: RoomCardData

## Три тестовые карты для набивки колоды.
@export var card_all: RoomCardData
@export var card_ns: RoomCardData
@export var card_ew: RoomCardData


func _ready() -> void:
	MapManager.setup(map_node)
	if starting_card == null:
		push_error("Main: starting_card not set.")
		return
	var room: RoomInstance = MapManager.start_run(starting_card)
	if room == null:
		push_error("Main: start_run failed.")
		return
	player.global_position = room.get_world_center()

	# Собираем стартовую колоду: 4× all, 3× ns, 3× ew.
	var pool: Array[RoomCardData] = []
	for i in 4:
		pool.append(card_all)
	for i in 3:
		pool.append(card_ns)
	for i in 3:
		pool.append(card_ew)

	print("=== Start run ===")
	DeckManager.start_run(pool)
	_print_state("after start_run")

	print("Playing first card from hand...")
	if DeckManager.hand.size() > 0:
		DeckManager.play_card(DeckManager.hand[0])
	_print_state("after play_card")

	print("Drawing 1...")
	DeckManager.draw(1)
	_print_state("after draw(1)")


func _print_state(label: String) -> void:
	var hand_ids: Array[String] = []
	for c: RoomCardData in DeckManager.hand:
		hand_ids.append(c.id)
	print("[%s] deck=%d hand=%d discard=%d | hand=%s" % [
		label,
		DeckManager.get_deck_size(),
		DeckManager.get_hand_size(),
		DeckManager.get_discard_size(),
		str(hand_ids),
	])
