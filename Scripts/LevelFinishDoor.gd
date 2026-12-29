# Bölüm sonu portalı: varsa geçiş videosunu oynatır, sonra sıradaki bölümü açar.
extends Area2D

@export var next_scene: PackedScene
@export var ending_video: VideoStream
var triggered := false
var companion: Node2D # Final bölümünde kapıdan Lyra ile birlikte geçen Aryl
const VIDEO_SCREEN = preload("res://Scenes/Prefabs/LevelEndVideo.tscn")

func _on_body_entered(body: Node2D) -> void:
	if triggered or SceneTransition.is_transitioning or not body.is_in_group("Player"):
		return
	if next_scene == null or not next_scene.can_instantiate():
		push_warning("Sonraki bölüm atanmadı veya geçersiz.")
		return
	if not body.begin_level_completion():
		return
	triggered = true
	set_deferred("monitoring", false)
	AudioManager.level_complete_sfx.play()
	# Sahne, fizik adımı bittikten sonra değiştirilir.
	_complete_level.call_deferred()

func _complete_level() -> void:
	if companion != null:
		await companion.leave_with(get_tree().get_first_node_in_group("Player"), global_position.x)
	var video_screen = null
	if ending_video != null:
		video_screen = VIDEO_SCREEN.instantiate()
		get_tree().root.add_child(video_screen)
		video_screen.call_deferred("play_video", ending_video)
		await video_screen.playback_completed
	var loaded: bool = await SceneTransition.load_scene(next_scene)
	if not loaded:
		if is_instance_valid(video_screen):
			video_screen.queue_free()
		get_tree().call_group("Player", "cancel_level_completion")
		triggered = false
		set_deferred("monitoring", true)
