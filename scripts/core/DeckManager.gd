extends Node

## Менеджер колоды, руки и сброса. Работает в рамках одного забега.

## Размер руки.
const HAND_SIZE: int = 3

## Колода: что ещё не вытянуто.
var deck: Array[RoomCardData] = []

## Рука: что у игрока сейчас.
var hand: Array[RoomCardData] = []

## Сброс: что выложено или ушло из руки.
var discard: Array[RoomCardData] = []

## Исходная колода забега — для возможного сброса/перезапуска.
var _starting_pool: Array[RoomCardData] = []


## Начинает новый забег с заданным набором карт.
func start_run(pool: Array[RoomCardData]) -> void:
	_starting_pool = pool.duplicate()
	deck = pool.duplicate()
	hand.clear()
	discard.clear()
	shuffle_deck()
	draw(HAND_SIZE)


## Добирает amount карт из колоды в руку.
func draw(amount: int) -> void:
	for i in amount:
		if deck.is_empty():
			_reshuffle_discard_into_deck()
			if deck.is_empty():
				push_warning("DeckManager: deck and discard are both empty, cannot draw.")
				break
		var card: RoomCardData = deck.pop_back()
		hand.append(card)
		EventBus.card_drawn.emit(card)
	EventBus.hand_changed.emit()


## Убирает карту из руки и кладёт в сброс.
## Возвращает true, если карта была в руке.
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


## Сбрасывает всю руку в сброс.
func discard_hand() -> void:
	for card: RoomCardData in hand:
		discard.append(card)
	hand.clear()
	EventBus.hand_changed.emit()


## Перемешивает колоду.
func shuffle_deck() -> void:
	deck.shuffle()
	EventBus.deck_shuffled.emit()


## Полный сброс (например, при смерти).
func reset() -> void:
	deck.clear()
	hand.clear()
	discard.clear()
	_starting_pool.clear()
	EventBus.hand_changed.emit()


## Количество карт в руке.
func get_hand_size() -> int:
	return hand.size()


## Размер колоды.
func get_deck_size() -> int:
	return deck.size()


## Размер сброса.
func get_discard_size() -> int:
	return discard.size()


## Внутренний: если колода пуста — перемешать сброс обратно.
func _reshuffle_discard_into_deck() -> void:
	if discard.is_empty():
		return
	deck = discard.duplicate()
	discard.clear()
	shuffle_deck()
	EventBus.deck_reshuffled.emit()
