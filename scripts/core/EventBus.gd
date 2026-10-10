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
