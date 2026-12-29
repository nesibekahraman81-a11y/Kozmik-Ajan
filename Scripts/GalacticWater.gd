# Galaktik su: yüzeyi ve dolgusu dahil her yeri ölüm alanıdır.
extends Area2D

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player") and body.has_method("die"):
		body.call("die")
