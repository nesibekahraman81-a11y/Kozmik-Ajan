# Aryl'ın fırlattığı zaman kırığı. Zaman yavaşlayınca o da yavaşlar.
extends Area2D

var velocity := Vector2.ZERO
var age := 0.0


func _physics_process(delta: float) -> void:
	delta *= TimeControl.world_scale
	position += velocity * delta
	rotation += 9.0 * delta
	age += delta
	for body in get_overlapping_bodies():
		if body.is_in_group("Player"):
			body.take_hit()
			queue_free()
			return
	if age > 3.0:
		queue_free()
