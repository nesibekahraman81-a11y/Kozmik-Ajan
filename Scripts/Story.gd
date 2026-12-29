# Giriş ve kapanış hikâyesi. Sayfa biçimi "L|metin", "A|metin" ya da "LA|metin":
# harfler hangi karakterlerin görüneceğini belirler.
extends Control

@export var pages: PackedStringArray
@export_file("*.tscn") var next_scene: String

var page := -1
var leaving := false
var typing: Tween

@onready var text_label: Label = %Text
@onready var lyra: TextureRect = %Lyra
@onready var aryl: TextureRect = %Aryl


func _ready() -> void:
	AudioManager.play_music(AudioManager.MENU_MUSIC)
	lyra.modulate.a = 0.0
	aryl.modulate.a = 0.0
	_next_page()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_echo() or leaving:
		return
	if event.is_action_pressed("Pause"):
		_leave()
	elif event.is_action_pressed("ui_accept") or event.is_action_pressed("Jump") \
			or (event is InputEventMouseButton and event.pressed):
		if typing.is_running():
			typing.kill()
			text_label.visible_ratio = 1.0
		else:
			AudioManager.ui_click_sfx.play()
			_next_page()


func _next_page() -> void:
	page += 1
	if page >= pages.size():
		_leave()
		return
	var who := pages[page].get_slice("|", 0)
	text_label.text = pages[page].get_slice("|", 1)
	text_label.visible_ratio = 0.0
	typing = create_tween()
	typing.tween_property(text_label, "visible_ratio", 1.0, text_label.text.length() * 0.03)
	var fade := create_tween().set_parallel()
	fade.tween_property(lyra, "modulate:a", 1.0 if "L" in who else 0.0, 0.5)
	fade.tween_property(aryl, "modulate:a", 1.0 if "A" in who else 0.0, 0.5)


func _leave() -> void:
	leaving = true
	GameManager.go_to(next_scene)
