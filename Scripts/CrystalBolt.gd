# Lyra'nın kristal atışı. hit() yöntemi olan hedeflere hasar verir.
extends Area2D

const SPEED := 820.0
const LIFETIME := 0.75

var direction := 1.0
var age := 0.0


func _physics_process(delta: float) -> void:
	position.x += direction * SPEED * delta
	age += delta
	for area in get_overlapping_areas():
		if area.has_method("hit"):
			area.hit(1)
			queue_free()
			return
	if age > LIFETIME or not get_overlapping_bodies().filter(_is_wall).is_empty():
		queue_free()


func _is_wall(body: Node2D) -> bool:
	return not body.is_in_group("Player")
