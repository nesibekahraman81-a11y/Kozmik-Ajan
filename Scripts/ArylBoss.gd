# Final dövüşü. Aryl sırayla üç saldırı kullanır: hücum, zaman kırıkları, sıçrayış.
# Her saldırıdan önce parlar, saldırıdan sonra dinlenir. Canı yarıya inince hızlanır.
# Zorluğu değiştirmek için aşağıdaki sabitlerle oyna.
extends Area2D

signal defeated

enum State { WAITING, IDLE, CHARGE, DASH, SHOOT, LEAP, HURT, DEFEATED, FOLLOWING, LEAVING }

const SHARD := preload("res://Scenes/Prefabs/TimeShard.tscn")
const MAX_HEALTH := 16
const DASH_SPEED := 540.0
const LEAP_SPEED := 340.0
const SHARD_SPEED := 230.0
const WARNING_TIME := 0.95 # Saldırıdan önceki uyarı
const ANGRY_WARNING_TIME := 0.75
const REST_TIME := 1.5 # Saldırıdan sonraki açık
const ANGRY_REST_TIME := 1.15
const GRAVITY := 1800.0

@export var arena_left := 0.0
@export var arena_right := 0.0

var health := MAX_HEALTH
var state := State.WAITING
var timer := 0.0
var velocity := Vector2.ZERO
var facing := -1.0
var next_attack := State.DASH
var pending_attack := State.DASH
var invulnerable := 0.0

@onready var floor_y := position.y
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var bar: ProgressBar = %BossBar
@onready var bar_layer: CanvasLayer = $BarLayer


func _ready() -> void:
	bar.max_value = MAX_HEALTH
	bar.value = MAX_HEALTH
	bar_layer.hide()
	sprite.flip_h = true


func start_fight() -> void:
	bar_layer.show()
	AudioManager.play_music(AudioManager.BOSS_MUSIC)
	_enter(State.IDLE, 1.5)


func _physics_process(delta: float) -> void:
	if state == State.FOLLOWING:
		_follow_lyra(delta)
		return
	if state == State.LEAVING or state == State.WAITING or state == State.DEFEATED:
		return
	invulnerable = maxf(invulnerable - delta, 0.0)
	delta *= TimeControl.world_scale
	sprite.speed_scale = TimeControl.world_scale
	timer -= delta

	var player := get_tree().get_first_node_in_group("Player") as CharacterBody2D
	if not player.can_act():
		return

	match state:
		State.IDLE:
			_face(player)
			sprite.play("Idle")
			if timer <= 0.0:
				_charge()
		State.CHARGE:
			_face(player)
			# Saldırı uyarısı: altın beyaz yanıp sönme
			sprite.modulate = Color(2.2, 1.9, 1.3) if fmod(timer, 0.14) > 0.07 else Color.WHITE
			if timer <= 0.0:
				sprite.modulate = Color.WHITE
				_begin_attack(player)
		State.DASH:
			sprite.play("Run")
			position.x += facing * DASH_SPEED * delta
			if position.x <= arena_left + 50.0 or position.x >= arena_right - 50.0:
				_rest()
		State.SHOOT:
			if timer <= 0.0:
				_rest()
		State.LEAP:
			velocity.y += GRAVITY * delta
			position += velocity * delta
			sprite.play("Jump" if velocity.y < 0.0 else "Fall")
			if position.y >= floor_y and velocity.y > 0.0:
				position.y = floor_y
				AudioManager.stomp_sfx.play()
				_rest()
		State.HURT:
			sprite.play("Hurt")
			if timer <= 0.0:
				_rest()
	position.x = clampf(position.x, arena_left + 45.0, arena_right - 45.0)
	_check_player(player)


func hit(damage: int) -> void:
	if invulnerable > 0.0 or state == State.WAITING or state >= State.DEFEATED:
		return
	health -= damage
	bar.value = health
	invulnerable = 0.6
	AudioManager.hit_sfx.play()
	var tween := create_tween()
	tween.tween_property(sprite, "self_modulate", Color(3, 3, 3), 0.05)
	tween.tween_property(sprite, "self_modulate", Color.WHITE, 0.15)
	if health <= 0:
		_be_defeated()


func _check_player(player: CharacterBody2D) -> void:
	if not overlaps_body(player) or state == State.HURT:
		return
	var feet_above := player.global_position.y < global_position.y - 42.0
	if feet_above and player.velocity.y > 0.0:
		player.bounce()
		invulnerable = 0.0
		hit(3)
		if state != State.DEFEATED:
			position.y = floor_y
			_enter(State.HURT, 0.6)
	elif not feet_above:
		player.take_hit()


func _charge() -> void:
	pending_attack = next_attack
	next_attack = {State.DASH: State.SHOOT, State.SHOOT: State.LEAP, State.LEAP: State.DASH}[next_attack]
	AudioManager.aryl_charge_sfx.play()
	_enter(State.CHARGE, ANGRY_WARNING_TIME if _is_angry() else WARNING_TIME)


func _begin_attack(player: CharacterBody2D) -> void:
	match pending_attack:
		State.DASH:
			AudioManager.aryl_dash_sfx.play()
			_enter(State.DASH, 0.0)
		State.SHOOT:
			_shoot(player)
			_enter(State.SHOOT, 0.4)
		State.LEAP:
			AudioManager.aryl_dash_sfx.play()
			velocity.y = -900.0
			# Uçuş süresi 1 saniye: Lyra'nın o an durduğu yere iner.
			velocity.x = clampf(player.global_position.x - global_position.x, -LEAP_SPEED, LEAP_SPEED)
			_enter(State.LEAP, 0.0)


func _shoot(player: CharacterBody2D) -> void:
	AudioManager.aryl_shards_sfx.play()
	var origin := global_position + Vector2(facing * 38.0, -62.0)
	var aim := (player.global_position + Vector2(0, -44) - origin).angle()
	var angles := [-0.32, 0.0, 0.32] if _is_angry() else [-0.2, 0.2]
	for angle in angles:
		var shard := SHARD.instantiate()
		get_parent().add_child(shard)
		shard.global_position = origin
		shard.velocity = Vector2.from_angle(aim + angle) * SHARD_SPEED


func _be_defeated() -> void:
	state = State.DEFEATED
	get_tree().call_group("Shards", "queue_free")
	AudioManager.aryl_defeat_sfx.play()
	AudioManager.play_music(AudioManager.MENU_MUSIC)
	bar_layer.hide()
	sprite.speed_scale = 1.0
	sprite.modulate = Color.WHITE
	sprite.play("Hurt")
	var tween := create_tween()
	tween.tween_property(self, "position:y", floor_y, 0.35)
	tween.tween_callback(sprite.play.bind("Crouch"))
	tween.tween_interval(0.6)
	tween.tween_callback(defeated.emit)


# Barıştıktan sonra Lyra'nın yanında yürür.
func join_lyra() -> void:
	state = State.FOLLOWING


func _follow_lyra(delta: float) -> void:
	var player := get_tree().get_first_node_in_group("Player") as CharacterBody2D
	var distance := player.global_position.x - global_position.x
	sprite.flip_h = distance < 0.0
	if absf(distance) > 84.0:
		position.x += signf(distance) * minf(380.0 * delta, absf(distance) - 82.0)
		sprite.play("Walk", 1.4)
	else:
		sprite.play("Idle")


# İkizler portala birlikte yürür ve içinde kaybolur.
func leave_with(player: CharacterBody2D, portal_x: float) -> void:
	state = State.LEAVING
	# Portalın önünde görünsünler
	z_index = 3
	player.z_index = 3
	var side := -1.0 if global_position.x < player.global_position.x else 1.0
	var target_x := portal_x + side * 42.0
	var lyra_x := portal_x - side * 42.0
	var time := clampf(absf(target_x - global_position.x) / 260.0, 0.25, 1.2)
	sprite.flip_h = target_x < global_position.x
	sprite.play("Walk", 1.2)
	var walk := create_tween().set_parallel()
	walk.tween_property(self, "global_position:x", target_x, time)
	walk.tween_property(player, "global_position:x", lyra_x, time)
	await walk.finished
	# Son bir kez birbirlerine bakarlar.
	sprite.play("Idle")
	sprite.flip_h = lyra_x < target_x
	player.player_sprite.flip_h = target_x < lyra_x
	await get_tree().create_timer(0.6).timeout
	AudioManager.aryl_appear_sfx.play()
	var fade := create_tween().set_parallel()
	for node in [self, player]:
		fade.tween_property(node, "modulate", Color(2.0, 1.8, 2.4, 0.0), 0.7)
		fade.tween_property(node, "global_position", Vector2(portal_x, floor_y - 14.0), 0.7)
	await fade.finished


func _rest() -> void:
	_enter(State.IDLE, ANGRY_REST_TIME if _is_angry() else REST_TIME)


func _enter(new_state: State, duration: float) -> void:
	state = new_state
	timer = duration


func _face(player: CharacterBody2D) -> void:
	facing = signf(player.global_position.x - global_position.x)
	if facing == 0.0:
		facing = -1.0
	sprite.flip_h = facing < 0.0


func _is_angry() -> bool:
	return health <= MAX_HEALTH / 2.0

