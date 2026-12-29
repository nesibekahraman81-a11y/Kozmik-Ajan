# Yankı: Lyra'nın attığı her adımı DELAY saniye geriden tekrarlar.
# start_x ile end_x arasında çalışır, değerse öldürür.
extends Area2D

const DELAY := 1.5

@export var start_x := 0.0
@export var end_x := 0.0

var history: Array[Dictionary] = []
var cursor := 0.0
var elapsed := 0.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	hide()


func _physics_process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group("Player") as CharacterBody2D
	if player == null or not player.can_act() \
			or player.global_position.x < start_x or player.global_position.x > end_x:
		_reset()
		return

	history.append({
		"position": player.global_position,
		"animation": player.player_sprite.animation,
		"flip": player.player_sprite.flip_h,
	})
	elapsed += delta
	if elapsed < DELAY:
		return

	if not visible:
		show()
		AudioManager.aryl_appear_sfx.play()
	# Zaman yavaşken yankı geride kalır, böylece güç bir kaçış aracına dönüşür.
	cursor = minf(cursor + TimeControl.world_scale, history.size() - 1)
	var step: Dictionary = history[int(cursor)]
	global_position = step.position
	sprite.play(step.animation)
	sprite.flip_h = step.flip
	if player.global_position.distance_to(global_position) < 42.0:
		player.die()


func _reset() -> void:
	hide()
	history.clear()
	cursor = 0.0
	elapsed = 0.0
