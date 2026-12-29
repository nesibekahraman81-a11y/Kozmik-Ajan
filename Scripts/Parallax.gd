# Arka plan katmanlarını kameranın gerisinden kaydırır: uzak katman yavaş, yakın katman hızlı.
extends CanvasLayer

# Katmanların kameraya göre hızı, sahnedeki sıraya göre
@export var speeds := PackedFloat32Array([0.02, 0.08, 0.2])

var layers: Array[TextureRect] = []


func _ready() -> void:
	for child in get_children():
		if child is TextureRect:
			layers.append(child)


func _process(_delta: float) -> void:
	var camera := get_viewport().get_camera_2d()
	if camera == null:
		return
	var view := get_viewport().get_visible_rect().size
	var travelled := camera.get_screen_center_position().x - view.x * 0.5
	for i in mini(layers.size(), speeds.size()):
		layers[i].material.set_shader_parameter("scroll", travelled * speeds[i] / layers[i].size.x)
