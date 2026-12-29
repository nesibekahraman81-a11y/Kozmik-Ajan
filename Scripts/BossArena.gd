# Final arenası: girişi kapatır, dövüşü başlatır, sonunda portalı açar.
# İkizler barışınca Aryl Lyra'ya katılır ve kapıdan birlikte çıkarlar.
extends Node2D

@export var respawn_position := Vector2.ZERO
@export var victory_lines: PackedStringArray

@onready var boss: Area2D = $Aryl
@onready var gate: CollisionShape2D = $Gate/CollisionShape2D
@onready var gate_sprite: CanvasItem = $Gate/Light
@onready var door: Area2D = $LevelFinishDoor


func _ready() -> void:
	gate.disabled = true
	gate_sprite.hide()
	door.hide()
	door.monitoring = false
	$IntroTrigger.finished.connect(_on_intro_finished)
	boss.defeated.connect(_on_boss_defeated)


func _on_intro_finished() -> void:
	gate.set_deferred("disabled", false)
	gate_sprite.show()
	get_tree().get_first_node_in_group("Player").spawn_point.global_position = respawn_position
	boss.start_fight()


func _on_boss_defeated() -> void:
	await get_tree().get_first_node_in_group("Dialogue").play(victory_lines)
	gate.set_deferred("disabled", true)
	gate_sprite.hide()
	boss.join_lyra()
	door.companion = boss
	door.modulate.a = 0.0
	door.show()
	AudioManager.checkpoint_sfx.play()
	var tween := create_tween()
	tween.tween_property(door, "modulate:a", 1.0, 0.8)
	tween.tween_callback(door.set_monitoring.bind(true))
