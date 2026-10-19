extends Control
class_name HealthUI

const HP_PER_HEART: int = 2

## Спрайтшит с 5 сердцами в ряд (используем 0, 2 и 4 кадры).
@export var heart_sheet: Texture2D

@onready var container: HBoxContainer = $HBoxContainer


func _ready() -> void:
	EventBus.player_health_changed.connect(_on_health_changed)


func _on_health_changed(current: int, max_hp: int) -> void:
	# Очищаем старые сердца
	for child in container.get_children():
		child.queue_free()
		
	var total_hearts: int = ceili(float(max_hp) / float(HP_PER_HEART))
	
	for i in total_hearts:
		var heart_hp: int = current - (i * HP_PER_HEART)
		
		var heart_node := TextureRect.new()
		heart_node.custom_minimum_size = Vector2(40, 40)
		heart_node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		heart_node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		heart_node.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		heart_node.mouse_filter = Control.MOUSE_FILTER_IGNORE
		
		# Вычисляем, какой кадр показывать (только 3 состояния)
		var frame_index: int = 4 # Пустое
		if heart_hp >= HP_PER_HEART:
			frame_index = 0 # Полное
		elif heart_hp > 0:
			frame_index = 2 # Половинка
			
		if heart_sheet != null:
			heart_node.texture = _get_heart_frame(frame_index)
		else:
			heart_node.texture = _make_placeholder(frame_index)
				
		container.add_child(heart_node)


## Вырезает нужный кадр из спрайтшита.
func _get_heart_frame(index: int) -> AtlasTexture:
	var atlas := AtlasTexture.new()
	atlas.atlas = heart_sheet
	var frame_width: float = heart_sheet.get_width() / 5.0
	var frame_height: float = heart_sheet.get_height()
	atlas.region = Rect2(index * frame_width, 0, frame_width, frame_height)
	return atlas


## Заглушка, если текстура не привязана.
func _make_placeholder(index: int) -> Texture2D:
	var img := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	if index == 0: img.fill(Color.RED)
	elif index == 2: img.fill(Color.ORANGE)
	else: img.fill(Color(0.2, 0.2, 0.2))
	return ImageTexture.create_from_image(img)
