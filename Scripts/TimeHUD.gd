# Kristal sayısı, zaman enerjisi çubuğu ve güç açıkken görünen ekran tonu.
extends Control

@onready var tint: ColorRect = $Tint
@onready var bar: ProgressBar = %Bar


func _ready() -> void:
	bar.max_value = TimeControl.MAX_ENERGY
	tint.modulate.a = 0.0
	TimeControl.slow_changed.connect(_on_slow_changed)


func _process(_delta: float) -> void:
	bar.value = TimeControl.energy
	%Count.text = "%02d" % GameManager.score


func _on_slow_changed(active: bool) -> void:
	create_tween().tween_property(tint, "modulate:a", 1.0 if active else 0.0, 0.15)
