# Açılıp kapanan lazer. Kapalıyken kesik çizgi, kapanmadan önceki uyarıyı da gösterir.
extends Area2D

@export var on_time := 1.4
@export var off_time := 1.4
@export var start_offset := 0.0 # Yan yana lazerleri farklı ritme sokar

var time := 0.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	time = start_offset


func _physics_process(delta: float) -> void:
	time = fposmod(time + delta * TimeControl.world_scale, on_time + off_time)
	var active := time >= off_time
	sprite.play("On" if active else "Off")
	sprite.speed_scale = TimeControl.world_scale
	if not active:
		return
	for body in get_overlapping_bodies():
		if body.is_in_group("Player"):
			body.die()
