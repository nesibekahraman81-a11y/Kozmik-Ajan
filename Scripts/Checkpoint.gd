# Lyra değince bölümün yeniden doğma noktasını buraya taşır.
extends Area2D

var activated := false


func _ready() -> void:
	modulate = Color(0.55, 0.5, 0.65)


func _on_body_entered(body: Node2D) -> void:
	if activated or not body.is_in_group("Player"):
		return
	activated = true
	body.spawn_point.global_position = global_position
	AudioManager.checkpoint_sfx.play()
	var tween := create_tween()
	tween.tween_property(self, "modulate", Color(1.25, 1.15, 1.3), 0.15)
	tween.tween_property(self, "modulate", Color.WHITE, 0.3)
