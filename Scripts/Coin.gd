# Toplanan kristal: havada salınır, skoru ve zaman gücünü artırır.
extends Area2D

@export var amplitude := 4
@export var frequency := 5

var collected := false
var time_passed := 0.0
var initial_position := Vector2.ZERO

func _ready():
	initial_position = position

func _process(delta):
	coin_hover(delta)

func coin_hover(delta):
	time_passed += delta
	
	var new_y = initial_position.y + amplitude * sin(frequency * time_passed)
	position.y = new_y

func _on_body_entered(body):
	if collected or not body.is_in_group("Player"):
		return
	if body.is_dead or body.is_respawning or body.is_level_completing:
		return
	collected = true
	set_deferred("monitoring", false)
	AudioManager.coin_pickup_sfx.play()
	GameManager.add_score()
	TimeControl.add_energy()
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector2.ZERO, 0.1)
	await tween.finished
	queue_free()
