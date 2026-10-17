extends Resource
class_name RoomCardData

## Уникальный идентификатор карты, например "forest_01"
@export var id: String = ""

## Отображаемое имя для UI
@export var display_name: String = ""

## Сцена комнаты, которая будет инстанситься
@export var room_scene: PackedScene

## Битовая маска дверей: N=1, E=2, S=4, W=8
@export_range(0, 15) var doors: int = 0

## Биом, к которому относится комната
@export var biome: String = ""

## Теги для логики: "boss", "shop", "puzzle" и т.д.
@export var tags: Array[String] = []

## Вес для случайного выбора из колоды
@export_range(1, 100) var weight: int = 1

## Враги, которые спавнятся в комнате при входе игрока.
@export var enemy_scenes: Array[PackedScene] = []

## Тип, из которого сгенерирована эта карта. Нужен для возврата в колоду.
var source_type: RoomTypeData
