extends Control

@onready var help_panel: Control = %HelpPanel


func _ready() -> void:
	AudioManager.play_music(AudioManager.MENU_MUSIC)
	# Tarayıcıda oyundan çıkılamaz.
	%QuitButton.visible = not OS.has_feature("web")
	help_panel.hide()
	%StartButton.grab_focus()


func _on_start_pressed() -> void:
	AudioManager.ui_click_sfx.play()
	GameManager.start_new_game()


func _on_help_pressed() -> void:
	AudioManager.ui_click_sfx.play()
	help_panel.show()
	%BackButton.grab_focus()


func _on_back_pressed() -> void:
	AudioManager.ui_click_sfx.play()
	help_panel.hide()
	%HelpButton.grab_focus()


func _on_quit_pressed() -> void:
	get_tree().quit()
