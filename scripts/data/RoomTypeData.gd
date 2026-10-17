extends Resource
class_name RoomTypeData

@export var id: String = ""
@export var display_name: String = ""

## Категория: "combat", "treasure", "boss".
@export var category: String = "combat"

## Пул визуальных сцен комнаты. Выбирается случайно при доборе.
@export var room_scenes: Array[PackedScene] = []

## Враги, которые спавнятся в комнате.
@export var enemy_scenes: Array[PackedScene] = []

@export var biome: String = ""
@export_range(1, 100) var weight: int = 1

## -1 = случайные двери при доборе, 0-15 = фиксированные.
@export var forced_doors: int = -1

## Тип, из которого сгенерирована эта карта (для возврата в колоду).
var source_type: RoomTypeData


## Создаёт экземпляр карты с случайными дверями и случайной сценой.
func roll_card() -> RoomCardData:
	var card := RoomCardData.new()
	card.source_type = self
	card.id = id
	card.display_name = display_name
	card.biome = biome
	card.tags = []
	card.weight = weight
	if room_scenes.size() > 0:
		card.room_scene = room_scenes.pick_random()
	card.enemy_scenes = enemy_scenes.duplicate()
	if forced_doors >= 0:
		card.doors = forced_doors
	else:
		card.doors = randi_range(1, 15)
	return card
