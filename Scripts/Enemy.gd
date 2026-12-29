# Boşluk Gölgesi: iki nokta arasında devriye gezer.
# Üstüne zıplanırsa yok olur, yandan değerse Lyra'yı öldürür.
extends Area2D

@export var patrol_distance := 150.0 # Başlangıç noktasının iki yanına
@export var speed := 90.0

var direction := -1.0
var defeated := false

@onready var start_x := position.x
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D


func _physics_process(delta: float) -> void:
	if defeated:
		return
	position.x += direction * speed * TimeControl.world_scale * delta
	if position.x <= start_x - patrol_distance:
		direction = 1.0
	elif position.x >= start_x + patrol_distance:
		direction = -1.0
	sprite.flip_h = direction < 0.0
	sprite.speed_scale = TimeControl.world_scale

	for body in get_overlapping_bodies():
		if body.is_in_group("Player") and body.can_act():
			_touch_player(body)
			return


func _touch_player(player: CharacterBody2D) -> void:
	# Düşerken değmek ezme sayılır; kenardan basmak da yeterlidir.
	var feet_above := player.global_position.y < global_position.y - 6.0
	if feet_above and not player.is_on_floor() and player.velocity.y > 0.0:
		player.bounce()
		hit(1)
	elif player.global_position.y > global_position.y - 24.0:
		player.die()


# Ezilme ve kristal atışı ikisi de buraya gelir.
func hit(_damage: int) -> void:
	if defeated:
		return
	defeated = true
	set_deferred("monitoring", false)
	AudioManager.stomp_sfx.play()
	sprite.speed_scale = 1.0
	sprite.play("Squash")
	var tween := create_tween()
	tween.tween_interval(0.25)
	tween.tween_property(self, "modulate:a", 0.0, 0.2)
	tween.tween_callback(queue_free)
