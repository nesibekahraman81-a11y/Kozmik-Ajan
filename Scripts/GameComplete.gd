# Final ekranı: oyunun istatistiklerini gösterir.
extends Control


func _ready() -> void:
	AudioManager.play_music(AudioManager.MENU_MUSIC)
	%Stats.text = "Kristal: %d / %d\nÖlüm: %d\nSüre: %s" % [
		GameManager.score,
		GameManager.total_crystals,
		GameManager.deaths,
		GameManager.get_time_text(),
	]
	%ReplayButton.grab_focus()


func _on_replay_pressed() -> void:
	AudioManager.ui_click_sfx.play()
	GameManager.start_new_game()


func _on_menu_pressed() -> void:
	AudioManager.ui_click_sfx.play()
	GameManager.go_to_main_menu()
