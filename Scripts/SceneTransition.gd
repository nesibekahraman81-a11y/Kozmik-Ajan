# Autoload: sahneler arası geçiş animasyonu.
extends CanvasLayer

@onready var scene_transition_anim: AnimationPlayer = $SceneTransitionAnim
@onready var dissolve_rect: ColorRect = $DissolveRect

enum state {FADE, SCALE}
@export var transition_type: state
var is_transitioning := false

func _ready() -> void:
	dissolve_rect.hide()

# Geçiş tamamlanana kadar ikinci bir geçiş başlatılamaz.
func load_scene(target_scene: PackedScene) -> bool:
	if is_transitioning or target_scene == null:
		return false
	is_transitioning = true
	var animation_name := "fade" if transition_type == state.FADE else "scale"
	return await transition_animation(animation_name, target_scene)

func transition_animation(animation_name: String, scene: PackedScene) -> bool:
	scene_transition_anim.play(animation_name)
	await scene_transition_anim.animation_finished
	var error := get_tree().change_scene_to_packed(scene)
	if error == OK:
		await get_tree().scene_changed
	else:
		push_error("Sahne yüklenemedi: %s" % error_string(error))
	scene_transition_anim.play_backwards(animation_name)
	await scene_transition_anim.animation_finished
	dissolve_rect.hide()
	is_transitioning = false
	return error == OK
