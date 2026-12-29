# Lyra: hareket, zıplama, kristal atışı, hasar ve yeniden doğma.
extends CharacterBody2D

const INPUT_LEFT: StringName = &"Left"
const INPUT_RIGHT: StringName = &"Right"
const INPUT_JUMP: StringName = &"Jump"

const PLAYER_VISUAL_SCALE := Vector2(0.52, 0.52)
const PLAYER_VISUAL_POSITION := Vector2(0, -64.5)

@export var move_speed : float = 400
@export var jump_force : float = 650
@export var gravity : float = 30
@export var max_jump_count : int = 2
var jump_count : int = 2

# Zıplama toleransları: kenardan yeni düşen ya da yere değmeden az önce
# tuşa basan oyuncunun zıplaması boşa gitmez.
const COYOTE_TIME := 0.1
const JUMP_BUFFER := 0.12
var coyote_timer := 0.0
var jump_buffer_timer := 0.0

# Kristal atışı 4. bölümde açılır
const BOLT := preload("res://Scenes/Prefabs/CrystalBolt.tscn")
const ATTACK_COOLDOWN := 0.35
@export var attack_enabled := false
var attack_timer := 0.0

# Kalpler yalnızca final dövüşünde verilir; diğer bölümlerde 0'dır.
const HIT_PROTECTION := 1.6
var protection_timer := 0.0

@export_group("Seçenekler")
@export var double_jump : = false

var is_grounded : bool = false
var movement_enabled : bool = true
var is_dead := false
var is_respawning := false
var is_level_completing := false
var was_on_floor := false
var fall_limit_y: float = 832.0

@onready var player_sprite = $AnimatedSprite2D
@onready var spawn_point = %SpawnPoint
@onready var particle_trails = $ParticleTrails
@onready var death_particles = $DeathParticles

func _ready() -> void:
	# Zeminin iki karo altına düşen oyuncu ölür.
	var ground := get_parent().get_node_or_null("Level/Ground") as TileMapLayer
	if ground != null and ground.tile_set != null:
		var used_rect := ground.get_used_rect()
		if used_rect.has_area():
			var bottom_local := Vector2(0, used_rect.end.y * ground.tile_set.tile_size.y)
			fall_limit_y = ground.to_global(bottom_local).y + 128.0

func _physics_process(delta):
	if is_dead or is_respawning or is_level_completing:
		velocity = Vector2.ZERO
		return
	if global_position.y > fall_limit_y:
		die()
		return
	movement(delta)
	handle_attack(delta)
	update_protection(delta)

func _process(_delta):
	player_animations()
	flip_player()
	
func movement(delta):
	if !is_on_floor():
		velocity.y += gravity
		coyote_timer -= delta
	else:
		jump_count = max_jump_count
		coyote_timer = COYOTE_TIME
	jump_buffer_timer -= delta
	
	handle_jumping()
	
	var inputAxis = 0.0
	if movement_enabled:
		inputAxis = Input.get_axis(INPUT_LEFT, INPUT_RIGHT)
	velocity.x = inputAxis * move_speed
	move_and_slide()

# Tek ya da çift zıplama; çift zıplama Inspector'dan açılabilir
func handle_jumping():
	if not movement_enabled:
		return
	if Input.is_action_just_pressed(INPUT_JUMP):
		jump_buffer_timer = JUMP_BUFFER
	if jump_buffer_timer <= 0.0:
		return
	if double_jump:
		if jump_count > 0:
			jump()
			jump_count -= 1
	elif coyote_timer > 0.0:
		jump()

func jump():
	AudioManager.jump_sfx.play()
	velocity.y = -jump_force
	coyote_timer = 0.0
	jump_buffer_timer = 0.0

# Baktığı yöne kristal fırlatır
func handle_attack(delta):
	attack_timer -= delta
	if not attack_enabled or attack_timer > 0.0 or not Input.is_action_just_pressed("Attack"):
		return
	attack_timer = ATTACK_COOLDOWN
	var bolt := BOLT.instantiate()
	bolt.direction = -1.0 if player_sprite.flip_h else 1.0
	get_parent().add_child(bolt)
	bolt.global_position = global_position + Vector2(bolt.direction * 44.0, -44.0)
	AudioManager.shoot_sfx.play()

# Aryl'ın saldırıları bunu çağırır: Lyra ölmez, yalnızca geri sıçrar
func take_hit() -> void:
	if not can_act() or protection_timer > 0.0:
		return
	protection_timer = HIT_PROTECTION
	velocity.y = -jump_force * 0.5
	AudioManager.death_sfx.play()

# Darbe aldıktan sonra kısa süre yanıp söner ve hasar almaz
func update_protection(delta: float) -> void:
	if protection_timer <= 0.0:
		return
	protection_timer -= delta
	var blink := protection_timer > 0.0 and fmod(protection_timer, 0.2) > 0.1
	player_sprite.modulate.a = 0.35 if blink else 1.0

# Düşmanın üstüne basınca sektirir
func bounce():
	velocity.y = -jump_force * 0.75

# Ölüm, yeniden doğma ve bölüm sonu dışında oyuncu kontrol edilebilir
func can_act() -> bool:
	return not (is_dead or is_respawning or is_level_completing)

func player_animations():
	var grounded := is_on_floor()
	var just_landed := grounded and not was_on_floor
	was_on_floor = grounded
	if just_landed and can_act():
		AudioManager.land_sfx.play()
	particle_trails.emitting = false
	if is_dead or is_respawning or is_level_completing:
		return

	if grounded:
		if abs(velocity.x) > 0:
			particle_trails.emitting = true
			player_sprite.play("Walk", 1.5)
		else:
			player_sprite.play("Idle")
	elif velocity.y < 0:
		player_sprite.play("Jump")
	else:
		player_sprite.play("Fall")

func flip_player():
	if velocity.x < 0: 
		player_sprite.flip_h = true
	elif velocity.x > 0:
		player_sprite.flip_h = false

func die() -> void:
	if is_dead or is_respawning or is_level_completing:
		return
	is_dead = true
	movement_enabled = false
	velocity = Vector2.ZERO
	reset_visual()
	particle_trails.emitting = false
	AudioManager.death_sfx.play()
	GameManager.deaths += 1
	death_particles.restart()
	player_sprite.play("Death")
	death_tween()

# Küçülerek kaybolur, doğma noktasında yeniden büyür
func death_tween() -> void:
	var tween := create_tween()
	tween.tween_property(player_sprite, "scale", Vector2.ZERO, 0.15)
	tween.parallel().tween_property(player_sprite, "position", Vector2.ZERO, 0.15)
	await tween.finished
	is_dead = false
	is_respawning = true
	global_position = spawn_point.global_position
	velocity = Vector2.ZERO
	jump_count = max_jump_count
	await get_tree().create_timer(0.3).timeout
	AudioManager.respawn_sfx.play()
	await respawn_tween()
	velocity = Vector2.ZERO
	is_respawning = false
	is_dead = false
	movement_enabled = true

func respawn_tween() -> void:
	player_sprite.play("Idle")
	var tween := create_tween()
	tween.tween_property(player_sprite, "scale", PLAYER_VISUAL_SCALE, 0.15)
	tween.parallel().tween_property(player_sprite, "position", PLAYER_VISUAL_POSITION, 0.15)
	await tween.finished

func begin_level_completion() -> bool:
	if is_dead or is_respawning or is_level_completing:
		return false
	is_level_completing = true
	movement_enabled = false
	velocity = Vector2.ZERO
	reset_visual()
	particle_trails.emitting = false
	player_sprite.play("Idle")
	return true

# Sıradaki sahne yüklenemezse kontrol oyuncuya geri verilir
func cancel_level_completion() -> void:
	if not is_level_completing:
		return
	is_level_completing = false
	velocity = Vector2.ZERO
	movement_enabled = true

func reset_visual() -> void:
	player_sprite.scale = PLAYER_VISUAL_SCALE
	player_sprite.position = PLAYER_VISUAL_POSITION

func _on_collision_body_entered(body):
	if body.is_in_group("Traps"):
		die()
