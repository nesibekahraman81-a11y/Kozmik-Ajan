# Konuşma kutusu. Satır biçimi "Lyra: Merhaba". Konuşma sürerken oyun durur.
extends Control

const LETTER_TIME := 0.028

var playing := false

@onready var name_label: Label = %SpeakerName
@onready var text_label: Label = %Text
@onready var name_tag: PanelContainer = %NameTag
@onready var lyra_frame: Control = %LyraFrame
@onready var aryl_frame: Control = %ArylFrame
@onready var next_icon: TextureRect = %NextIcon

signal advanced


func _ready() -> void:
	hide()


func play(lines: PackedStringArray) -> void:
	playing = true
	get_tree().paused = true
	show()
	for line in lines:
		if not playing:
			break
		_show_line(line)
		await advanced
	hide()
	# Son satırı geçen tuş, oyunda zıplama olarak sayılmasın.
	await get_tree().process_frame
	await get_tree().process_frame
	playing = false
	get_tree().paused = false


func _show_line(line: String) -> void:
	var speaker := line.get_slice(": ", 0)
	var is_aryl := speaker == "Aryl"
	name_label.text = speaker
	# Lyra solda, Aryl sağda konuşur.
	lyra_frame.visible = not is_aryl
	aryl_frame.visible = is_aryl
	name_tag.size_flags_horizontal = Control.SIZE_SHRINK_END if is_aryl else Control.SIZE_SHRINK_BEGIN
	text_label.text = line.trim_prefix(speaker + ": ")
	text_label.visible_characters = 0
	_type(is_aryl)


func _type(is_aryl: bool) -> void:
	var line := text_label.text
	while text_label.visible_characters < line.length():
		await get_tree().create_timer(LETTER_TIME).timeout
		if text_label.text != line or text_label.visible_characters < 0:
			return
		text_label.visible_characters += 1
		if text_label.visible_characters % 3 == 0:
			AudioManager.play_talk(is_aryl)
	text_label.visible_characters = -1


# Yazı bitince kristal yanıp söner: sıradaki satıra geçilebilir.
func _process(_delta: float) -> void:
	if visible:
		var ready_for_next := text_label.visible_characters < 0
		next_icon.modulate.a = 1.0 if ready_for_next and Time.get_ticks_msec() % 800 < 500 else 0.15


func _input(event: InputEvent) -> void:
	if not visible or not playing or event.is_echo():
		return
	if event.is_action_pressed("Pause"):
		playing = false # Kalan satırları atla
		advanced.emit()
	elif event.is_action_pressed("ui_accept") or event.is_action_pressed("Jump") \
			or event.is_action_pressed("Attack") \
			or (event is InputEventMouseButton and event.pressed):
		if text_label.visible_characters >= 0:
			text_label.visible_characters = -1
		else:
			advanced.emit()
	else:
		return
	get_viewport().set_input_as_handled()
