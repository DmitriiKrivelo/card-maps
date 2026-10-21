extends Node

## Глобальная шина событий. Комнаты, карты, менеджеры общаются через неё,
## не зная друг о друге напрямую.

## Игрок вошёл в комнату
signal room_entered(room)

## Комната зачищена (враги убиты, головоломка решена, сундук открыт)
signal room_cleared(room)

## Карта выложена на карту забега
signal room_placed(card, position: Vector2i)

## Игрок умер
signal player_died()

## Забег начался
signal run_started()

## Рука изменилась: добор, выкладывание или сброс.
signal hand_changed()

## Колода перемешана.
signal deck_shuffled()

## Колода опустела и была восстановлена из сброса.
signal deck_reshuffled()

## Карта добрана в руку.
signal card_drawn(card)

## Карта выложена из руки.
signal card_played(card)

## Игрок вошёл в зону двери.
signal door_entered(door)

## Игрок вышел из зоны двери.
signal door_exited(door)

## Игрок выбрал карту в руке.
signal card_selected(card)

## Игрок снял выделение с карты.
signal card_deselected()

## Карта перетащена и отпущена в мире. world_pos — мировая позиция курсора при отпускании.
signal card_dropped(card, world_pos: Vector2)

## У игрока изменилось HP.
signal player_health_changed(current: int, max_hp: int)

## У Художника изменилось количество чернил.
signal ink_changed(current: float, max_ink: float)

## Игрок получил урон.
signal player_damaged(amount: int)

## Игрок атаковал (для визуала, звука).
signal player_attacked(origin: Vector2, direction: Vector2)

## Враг погиб.
signal enemy_died(enemy)

## Игрок вышел из комнаты (перешёл в соседнюю).
signal room_exited(room)

## Босс появился в комнате.
signal boss_spawned(boss)

## Босс побеждён.
signal boss_defeated()

## Игрок подобрал предмет.
signal item_picked_up(item)
