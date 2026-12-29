# Autoload: Lyra'nın zamanı yavaşlatma gücü.
# Engine.time_scale kullanılmaz; yalnızca düşman, platform ve lazerler
# world_scale değerini okur. Böylece dünya yavaşlarken Lyra normal hızda kalır.
extends Node

signal slow_changed(active: bool)

const SLOW_SCALE := 0.3
const MAX_ENERGY := 2.5 # Saniye cinsinden kesintisiz kullanım süresi
const RECHARGE_RATE := 0.5 # Saniyede geri gelen enerji
const CRYSTAL_BONUS := 1.0

var world_scale := 1.0
var energy := MAX_ENERGY
var is_slow := false


func _physics_process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group("Player")
	if player == null:
		reset()
		return
	GameManager.play_time += delta

	if is_slow:
		energy = maxf(energy - delta, 0.0)
		if energy == 0.0 or not Input.is_action_pressed("TimeSlow") or not player.can_act():
			_set_slow(false)
	else:
		energy = minf(energy + RECHARGE_RATE * delta, MAX_ENERGY)
		if Input.is_action_just_pressed("TimeSlow") and energy > 0.3 and player.can_act():
			_set_slow(true)


func add_energy(amount: float = CRYSTAL_BONUS) -> void:
	energy = minf(energy + amount, MAX_ENERGY)


func reset() -> void:
	energy = MAX_ENERGY
	if is_slow:
		_set_slow(false)


func _set_slow(active: bool) -> void:
	is_slow = active
	world_scale = SLOW_SCALE if active else 1.0
	AudioManager.set_time_slow(active)
	slow_changed.emit(active)
