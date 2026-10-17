extends Node

const HAND_SIZE: int = 3

## Колода — теперь содержит типы, а не карты.
var deck: Array[RoomTypeData] = []

## Рука — содержит сгенерированные карты с конкретными дверями.
var hand: Array[RoomCardData] = []

## Сброс — карты, которые уже выложены.
var discard: Array[RoomCardData] = []

var _starting_pool: Array[RoomTypeData] = []


func start_run(pool: Array[RoomTypeData]) -> void:
	_starting_pool = pool.duplicate()
	deck = pool.duplicate()
	hand.clear()
	discard.clear()
	shuffle_deck()
	draw(HAND_SIZE)


func draw(amount: int) -> void:
	for i in amount:
		if deck.is_empty():
			_reshuffle_discard_into_deck()
			if deck.is_empty():
				push_warning("DeckManager: deck and discard are both empty.")
				break
		var type: RoomTypeData = deck.pop_back()
		var card: RoomCardData = type.roll_card()
		hand.append(card)
		EventBus.card_drawn.emit(card)
	EventBus.hand_changed.emit()


func play_card(card: RoomCardData) -> bool:
	var idx: int = hand.find(card)
	if idx == -1:
		push_warning("DeckManager: tried to play card not in hand: %s" % card.id)
		return false
	hand.remove_at(idx)
	discard.append(card)
	EventBus.card_played.emit(card)
	EventBus.hand_changed.emit()
	return true


func discard_hand() -> void:
	for card: RoomCardData in hand:
		discard.append(card)
	hand.clear()
	EventBus.hand_changed.emit()


func shuffle_deck() -> void:
	deck.shuffle()
	EventBus.deck_shuffled.emit()


func reset() -> void:
	deck.clear()
	hand.clear()
	discard.clear()
	_starting_pool.clear()
	EventBus.hand_changed.emit()


func get_hand_size() -> int:
	return hand.size()


func get_deck_size() -> int:
	return deck.size()


func get_discard_size() -> int:
	return discard.size()


## Возвращает типы из сброса обратно в колоду.
func _reshuffle_discard_into_deck() -> void:
	if discard.is_empty():
		return
	for card: RoomCardData in discard:
		if card.source_type != null:
			deck.append(card.source_type)
	discard.clear()
	shuffle_deck()
	EventBus.deck_reshuffled.emit()
