# Bölüm içi arayüz: göstergeler, konuşma kutusu ve duraklatma menüsü.
extends Control

const TIME_HUD := preload("res://Scenes/UI/TimeHUD.tscn")
const DIALOGUE_BOX := preload("res://Scenes/UI/DialogueBox.tscn")
const PAUSE_MENU := preload("res://Scenes/UI/PauseMenu.tscn")


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(TIME_HUD.instantiate())
	add_child(DIALOGUE_BOX.instantiate())
	add_child(PAUSE_MENU.instantiate())
	GameManager.register_level(get_tree().get_nodes_in_group("Crystals").size())
	AudioManager.play_music(AudioManager.GAME_MUSIC)

