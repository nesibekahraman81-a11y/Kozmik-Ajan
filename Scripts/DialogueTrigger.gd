# Lyra girince konuşmayı bir kez başlatır. İstenirse Aryl'ın görüntüsü de kaybolur.
extends Area2D

signal finished

@export var lines: PackedStringArray
@export var vision: NodePath

var triggered := false


func _physics_process(_delta: float) -> void:
	if triggered:
		return
	for body in get_overlapping_bodies():
		# Havadayken başlamasın diye yere basmasını bekler.
		if body.is_in_group("Player") and body.can_act() and body.is_on_floor():
			triggered = true
			_start()
			return


func _start() -> void:
	await get_tree().get_first_node_in_group("Dialogue").play(lines)
	var node := get_node_or_null(vision)
	if node != null:
		node.vanish()
	finished.emit()
