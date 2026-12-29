# Aryl'ın dövüşmeyen görüntüsü: konuşur ve kaybolur.
extends Node2D


func vanish() -> void:
	AudioManager.aryl_appear_sfx.play()
	var tween := create_tween()
	tween.tween_property(self, "modulate", Color(2.4, 2.2, 1.7, 0.8), 0.15)
	tween.tween_property(self, "scale", Vector2(0.05, 1.6), 0.18)
	tween.tween_callback(queue_free)
