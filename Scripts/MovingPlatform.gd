# Başlangıç noktası ile travel kadar ötesi arasında gidip gelen platform.
extends AnimatableBody2D

@export var travel := Vector2(240, 0)
@export var cycle_time := 5.0 # Gidiş dönüş süresi

var time := 0.0

@onready var start := position


func _physics_process(delta: float) -> void:
	time += delta * TimeControl.world_scale
	# Uçlarda yumuşakça yavaşlayan 0..1 salınımı
	var weight := (1.0 - cos(TAU * time / cycle_time)) * 0.5
	position = start + travel * weight
	$AnimatedSprite2D.speed_scale = TimeControl.world_scale
