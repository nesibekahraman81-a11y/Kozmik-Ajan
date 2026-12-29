# Esc veya P ile açılan duraklatma menüsü.
extends Control

@onready var music_button: Button = %MusicButton


func _ready() -> void:
	hide()
	_update_music_text()


func _unhandled_input(event: InputEvent) -> void:
	# Oyun zaten konuşma yüzünden durmuşsa menü açılmaz.
	if event.is_action_pressed("Pause") and (visible or not get_tree().paused):
		get_viewport().set_input_as_handled()
		set_paused(not visible)


func set_paused(paused: bool) -> void:
	# Geçiş, ölüm ve bölüm sonu videosu sırasında duraklatma açılmaz.
	if paused:
		var player := get_tree().get_first_node_in_group("Player")
		if SceneTransition.is_transitioning or player == null or not player.can_act():
			return
	visible = paused
	get_tree().paused = paused
	AudioManager.ui_click_sfx.play()
	if paused:
		%ResumeButton.grab_focus()


func _on_resume_pressed() -> void:
	set_paused(false)


func _on_restart_pressed() -> void:
	set_paused(false)
	GameManager.restart_level()


func _on_music_pressed() -> void:
	AudioManager.ui_click_sfx.play()
	AudioManager.toggle_music()
	_update_music_text()


func _on_menu_pressed() -> void:
	set_paused(false)
	GameManager.go_to_main_menu()


func _update_music_text() -> void:
	music_button.text = "Müzik: Açık" if AudioManager.music_enabled else "Müzik: Kapalı"
